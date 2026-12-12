variable "project_name" {
  description = "Short project identifier used in resource names"
  type        = string
}

variable "environment" {
  description = "Deployment environment name (e.g., dev)"
  type        = string
}

variable "alert_email" {
  description = "Email address to subscribe to SNS operational alerts"
  type        = string
}

variable "api_lambda_function_name" {
  description = "API handler Lambda function name to monitor for errors and throttles"
  type        = string
}

variable "worker_lambda_function_name" {
  description = "Workflow worker Lambda function name to monitor for errors"
  type        = string
}

variable "dlq_name" {
  description = "SQS Dead Letter Queue name to monitor for messages"
  type        = string
}

variable "api_rest_id" {
  description = "Optional API Gateway REST API ID for dashboard/metrics reference"
  type        = string
  default     = ""
}
