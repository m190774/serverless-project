locals {
  name_prefix = "${var.project_name}-${var.environment}"
  table_name  = var.table_name != "" ? var.table_name : "${local.name_prefix}-items"
  docs_bucket = "${local.name_prefix}-${var.docs_bucket_prefix}"
  ssm_base    = trimsuffix(var.ssm_prefix, "/")
}

resource "aws_dynamodb_table" "main" {
  name         = local.table_name
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "pk"
  range_key    = "sk"

  attribute {
    name = "pk"
    type = "S"
  }

  attribute {
    name = "sk"
    type = "S"
  }

  point_in_time_recovery {
    enabled = true
  }

  server_side_encryption {
    enabled = true
  }

  tags = {
    Name = local.table_name
  }
}

resource "aws_s3_bucket" "docs" {
  bucket        = local.docs_bucket
  force_destroy = true

  tags = {
    Name = local.docs_bucket
  }
}

resource "aws_s3_bucket_versioning" "docs" {
  bucket = aws_s3_bucket.docs.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "docs" {
  bucket = aws_s3_bucket.docs.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "docs" {
  bucket = aws_s3_bucket.docs.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_lifecycle_configuration" "docs" {
  count  = var.doc_expiration_days > 0 ? 1 : 0
  bucket = aws_s3_bucket.docs.id

  rule {
    id     = "expire-old-documents"
    status = "Enabled"

    filter {}

    expiration {
      days = var.doc_expiration_days
    }
  }
}

resource "aws_ssm_parameter" "config" {
  for_each = {
    dynamodb_table_name = aws_dynamodb_table.main.name
    docs_bucket_name    = aws_s3_bucket.docs.bucket
  }

  name  = "${local.ssm_base}/${each.key}"
  type  = "String"
  value = each.value

  tags = {
    Name = "${local.ssm_base}/${each.key}"
  }
}
