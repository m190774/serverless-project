output "api_endpoint_url" {
  description = "Base invoke URL of the deployed API Gateway stage"
  value       = aws_api_gateway_stage.main.invoke_url
}

output "api_rest_id" {
  description = "ID of the API Gateway REST API"
  value       = aws_api_gateway_rest_api.main.id
}

output "cognito_user_pool_id" {
  description = "ID of the Cognito User Pool"
  value       = aws_cognito_user_pool.main.id
}

output "cognito_user_pool_arn" {
  description = "ARN of the Cognito User Pool"
  value       = aws_cognito_user_pool.main.arn
}

output "cognito_client_id" {
  description = "App client ID for authenticating against Cognito"
  value       = aws_cognito_user_pool_client.web.id
}
