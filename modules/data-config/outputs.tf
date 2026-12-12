output "dynamodb_table_name" {
  description = "Name of the DynamoDB table"
  value       = aws_dynamodb_table.main.name
}

output "dynamodb_table_arn" {
  description = "ARN of the DynamoDB table"
  value       = aws_dynamodb_table.main.arn
}

output "docs_bucket_name" {
  description = "Name of the S3 documents bucket"
  value       = aws_s3_bucket.docs.bucket
}

output "docs_bucket_arn" {
  description = "ARN of the S3 documents bucket"
  value       = aws_s3_bucket.docs.arn
}

output "ssm_parameter_arns" {
  description = "Map of SSM parameter names to their ARNs for least-privilege IAM"
  value       = { for k, p in aws_ssm_parameter.config : k => p.arn }
}
