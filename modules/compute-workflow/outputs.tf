output "api_lambda_function_name" {
  description = "Name of the API handler Lambda function"
  value       = aws_lambda_function.api_handler.function_name
}

output "api_lambda_invoke_arn" {
  description = "Invoke ARN of the API handler Lambda function for API Gateway integration"
  value       = aws_lambda_function.api_handler.invoke_arn
}

output "worker_lambda_function_name" {
  description = "Name of the workflow worker Lambda function"
  value       = aws_lambda_function.workflow_worker.function_name
}

output "workflow_queue_url" {
  description = "URL of the main SQS workflow queue"
  value       = aws_sqs_queue.workflow.url
}

output "workflow_queue_arn" {
  description = "ARN of the main SQS workflow queue"
  value       = aws_sqs_queue.workflow.arn
}

output "workflow_dlq_name" {
  description = "Name of the SQS Dead Letter Queue for CloudWatch alarms"
  value       = aws_sqs_queue.workflow_dlq.name
}

output "workflow_dlq_arn" {
  description = "ARN of the SQS Dead Letter Queue"
  value       = aws_sqs_queue.workflow_dlq.arn
}

output "state_machine_arn" {
  description = "ARN of the Step Functions state machine"
  value       = aws_sfn_state_machine.workflow.arn
}
