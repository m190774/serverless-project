variable "project_name" {
  description = "Short project identifier used in resource names"
  type        = string
}

variable "environment" {
  description = "Deployment environment name (e.g., dev)"
  type        = string
}

variable "api_lambda_invoke_arn" {
  description = "Invoke ARN of the API handler Lambda function from compute-workflow"
  type        = string
}

variable "api_lambda_function_name" {
  description = "Function name of the API handler Lambda function for permission grant"
  type        = string
}

variable "api_stage_name" {
  description = "Deployment stage name for API Gateway"
  type        = string
  default     = "v1"
}

variable "allowed_cors_origins" {
  description = "List of allowed origins for API Gateway CORS"
  type        = list(string)
  default     = ["*"]
}
