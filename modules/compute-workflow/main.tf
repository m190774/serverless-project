locals {
  name_prefix = "${var.project_name}-${var.environment}"
  dlq_name    = "${local.name_prefix}-workflow-dlq"
  queue_name  = "${local.name_prefix}-workflow-queue"
  sfn_name    = "${local.name_prefix}-workflow-sm"
}

# --- SQS DLQ & Main Queue ---
resource "aws_sqs_queue" "workflow_dlq" {
  name                      = local.dlq_name
  message_retention_seconds = 1209600 # 14 days
}

resource "aws_sqs_queue" "workflow" {
  name                       = local.queue_name
  visibility_timeout_seconds = var.lambda_timeout * 6

  redrive_policy = jsonencode({
    deadLetterTargetArn = aws_sqs_queue.workflow_dlq.arn
    maxReceiveCount     = 3
  })
}

# --- Step Functions State Machine ---
data "aws_iam_policy_document" "sfn_assume_role" {
  statement {
    effect = "Allow"
    principals {
      type        = "Service"
      identifiers = ["states.amazonaws.com"]
    }
    actions = ["sts:AssumeRole"]
  }
}

resource "aws_iam_role" "sfn_role" {
  name               = "${local.name_prefix}-sfn-role"
  assume_role_policy = data.aws_iam_policy_document.sfn_assume_role.json
}

resource "aws_sfn_state_machine" "workflow" {
  name     = local.sfn_name
  role_arn = aws_iam_role.sfn_role.arn

  definition = jsonencode({
    Comment = "Serverless workflow state machine"
    StartAt = "ValidatePayload"
    States = {
      ValidatePayload = {
        Type = "Pass"
        Next = "CompleteWorkflow"
      }
      CompleteWorkflow = {
        Type = "Succeed"
      }
    }
  })
}

# --- Lambda Packaging ---
data "archive_file" "api_handler_zip" {
  type        = "zip"
  source_file = "${path.root}/src/lambdas/api_handler/handler.py"
  output_path = "${path.module}/.build/api_handler.zip"
}

data "archive_file" "workflow_worker_zip" {
  type        = "zip"
  source_file = "${path.root}/src/lambdas/workflow_worker/handler.py"
  output_path = "${path.module}/.build/workflow_worker.zip"
}

# --- IAM Role & Policies for API Handler Lambda ---
data "aws_iam_policy_document" "lambda_assume_role" {
  statement {
    effect = "Allow"
    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }
    actions = ["sts:AssumeRole"]
  }
}

resource "aws_iam_role" "api_lambda_role" {
  name               = "${local.name_prefix}-api-lambda-role"
  assume_role_policy = data.aws_iam_policy_document.lambda_assume_role.json
}

data "aws_iam_policy_document" "api_lambda_policy" {
  statement {
    effect = "Allow"
    actions = [
      "logs:CreateLogGroup",
      "logs:CreateLogStream",
      "logs:PutLogEvents"
    ]
    resources = ["arn:aws:logs:*:*:*"]
  }

  statement {
    effect = "Allow"
    actions = [
      "dynamodb:GetItem",
      "dynamodb:PutItem",
      "dynamodb:UpdateItem"
    ]
    resources = [var.dynamodb_table_arn]
  }

  statement {
    effect = "Allow"
    actions = [
      "sqs:SendMessage",
      "sqs:GetQueueAttributes"
    ]
    resources = [aws_sqs_queue.workflow.arn]
  }
}

resource "aws_iam_role_policy" "api_lambda_inline" {
  name   = "${local.name_prefix}-api-lambda-policy"
  role   = aws_iam_role.api_lambda_role.id
  policy = data.aws_iam_policy_document.api_lambda_policy.json
}

resource "aws_lambda_function" "api_handler" {
  function_name    = "${local.name_prefix}-api-handler"
  role             = aws_iam_role.api_lambda_role.arn
  handler          = "handler.lambda_handler"
  runtime          = var.lambda_runtime
  timeout          = var.lambda_timeout
  memory_size      = var.lambda_memory_size
  filename         = data.archive_file.api_handler_zip.output_path
  source_code_hash = data.archive_file.api_handler_zip.output_base64sha256

  tracing_config {
    mode = "Active"
  }

  environment {
    variables = {
      DYNAMODB_TABLE_NAME = var.dynamodb_table_name
      WORKFLOW_QUEUE_URL  = aws_sqs_queue.workflow.url
    }
  }

  depends_on = [aws_iam_role_policy.api_lambda_inline]
}

# --- IAM Role & Policies for Workflow Worker Lambda ---
resource "aws_iam_role" "worker_lambda_role" {
  name               = "${local.name_prefix}-worker-lambda-role"
  assume_role_policy = data.aws_iam_policy_document.lambda_assume_role.json
}

data "aws_iam_policy_document" "worker_lambda_policy" {
  statement {
    effect = "Allow"
    actions = [
      "logs:CreateLogGroup",
      "logs:CreateLogStream",
      "logs:PutLogEvents"
    ]
    resources = ["arn:aws:logs:*:*:*"]
  }

  statement {
    effect = "Allow"
    actions = [
      "sqs:ReceiveMessage",
      "sqs:DeleteMessage",
      "sqs:GetQueueAttributes"
    ]
    resources = [aws_sqs_queue.workflow.arn]
  }

  statement {
    effect = "Allow"
    actions = [
      "dynamodb:GetItem",
      "dynamodb:UpdateItem",
      "dynamodb:PutItem"
    ]
    resources = [var.dynamodb_table_arn]
  }

  statement {
    effect = "Allow"
    actions = [
      "states:StartExecution"
    ]
    resources = [aws_sfn_state_machine.workflow.arn]
  }
}

resource "aws_iam_role_policy" "worker_lambda_inline" {
  name   = "${local.name_prefix}-worker-lambda-policy"
  role   = aws_iam_role.worker_lambda_role.id
  policy = data.aws_iam_policy_document.worker_lambda_policy.json
}

resource "aws_lambda_function" "workflow_worker" {
  function_name    = "${local.name_prefix}-workflow-worker"
  role             = aws_iam_role.worker_lambda_role.arn
  handler          = "handler.lambda_handler"
  runtime          = var.lambda_runtime
  timeout          = var.lambda_timeout
  memory_size      = var.lambda_memory_size
  filename         = data.archive_file.workflow_worker_zip.output_path
  source_code_hash = data.archive_file.workflow_worker_zip.output_base64sha256

  tracing_config {
    mode = "Active"
  }

  environment {
    variables = {
      DYNAMODB_TABLE_NAME = var.dynamodb_table_name
      STATE_MACHINE_ARN   = aws_sfn_state_machine.workflow.arn
    }
  }

  depends_on = [aws_iam_role_policy.worker_lambda_inline]
}

# --- SQS Event Source Mapping to Worker Lambda ---
resource "aws_lambda_event_source_mapping" "sqs_to_worker" {
  event_source_arn = aws_sqs_queue.workflow.arn
  function_name    = aws_lambda_function.workflow_worker.arn
  batch_size       = 5
}
