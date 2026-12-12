output "api_endpoint_url" {
  description = "API Gateway stage invoke URL"
  value       = module.auth_api.api_endpoint_url
}

output "frontend_url" {
  description = "CloudFront HTTPS URL for the frontend"
  value       = module.frontend_edge.frontend_url
}

output "cognito_user_pool_id" {
  description = "Cognito User Pool ID"
  value       = module.auth_api.cognito_user_pool_id
}

output "cognito_client_id" {
  description = "Cognito Web App Client ID"
  value       = module.auth_api.cognito_client_id
}

output "cloudwatch_dashboard_name" {
  description = "CloudWatch Dashboard name"
  value       = module.observability.dashboard_name
}
