variable "project_name" {
  description = "Short project identifier used in naming and tags"
  type        = string
  default     = "p1-serverless"
}

variable "environment" {
  description = "Deployment environment name (e.g., dev, demo)"
  type        = string
  default     = "dev"
}

variable "aws_region" {
  description = "AWS region where resources will be provisioned"
  type        = string
  default     = "us-east-1"
}

variable "alert_email" {
  description = "Email endpoint subscribed to SNS operational and DLQ alarms"
  type        = string
}
