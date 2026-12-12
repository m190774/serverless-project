variable "project_name" {
  description = "Short project identifier used in resource names"
  type        = string
}

variable "environment" {
  description = "Deployment environment name (e.g., dev)"
  type        = string
}

variable "bucket_prefix" {
  description = "Prefix for the S3 bucket hosting frontend static assets"
  type        = string
  default     = "frontend"
}

variable "default_root_object" {
  description = "Default object served by CloudFront"
  type        = string
  default     = "index.html"
}

variable "api_endpoint_url" {
  description = "Backend API invoke URL from auth-api module"
  type        = string
  default     = ""
}

variable "cognito_user_pool_id" {
  description = "Cognito User Pool ID from auth-api module"
  type        = string
  default     = ""
}

variable "cognito_client_id" {
  description = "Cognito App Client ID from auth-api module"
  type        = string
  default     = ""
}
