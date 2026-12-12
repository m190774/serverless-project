variable "project_name" {
  description = "Short project identifier used in resource names"
  type        = string
}

variable "environment" {
  description = "Deployment environment name (e.g., dev)"
  type        = string
}

variable "dynamodb_table_name" {
  description = "Target DynamoDB table name from data-config module"
  type        = string
}

variable "dynamodb_table_arn" {
  description = "Target DynamoDB table ARN from data-config module"
  type        = string
}

variable "docs_bucket_name" {
  description = "Target S3 documents bucket name from data-config module"
  type        = string
}

variable "docs_bucket_arn" {
  description = "Target S3 documents bucket ARN from data-config module"
  type        = string
}

variable "ssm_parameter_arns" {
  description = "Map of SSM parameter names to ARNs from data-config module"
  type        = map(string)
  default     = {}
}

variable "lambda_runtime" {
  description = "Runtime for Lambda functions"
  type        = string
  default     = "python3.12"
}

variable "lambda_timeout" {
  description = "Timeout in seconds for Lambda functions"
  type        = number
  default     = 30
}

variable "lambda_memory_size" {
  description = "Memory size in MB for Lambda functions"
  type        = number
  default     = 256
}
