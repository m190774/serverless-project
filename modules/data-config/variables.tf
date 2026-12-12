variable "project_name" {
  description = "Short project identifier used in resource names"
  type        = string
}

variable "environment" {
  description = "Deployment environment name (e.g., dev)"
  type        = string
}

variable "table_name" {
  description = "Name of the primary DynamoDB table"
  type        = string
  default     = ""
}

variable "docs_bucket_prefix" {
  description = "Prefix for the S3 bucket storing documents/artifacts"
  type        = string
  default     = "docs"
}

variable "doc_expiration_days" {
  description = "Number of days after which objects in the documents bucket expire (0 disables)"
  type        = number
  default     = 90
}

variable "ssm_prefix" {
  description = "Base SSM Parameter Store path prefix (e.g., /p1-serverless/dev)"
  type        = string
}
