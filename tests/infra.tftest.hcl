variables {
  project_name = "p1-serverless"
  environment  = "dev"
  aws_region   = "us-east-1"
  alert_email  = "test-alerts@example.com"
}

run "validate_root_and_outputs" {
  command = plan

  assert {
    condition     = output.api_endpoint_url != ""
    error_message = "Expected api_endpoint_url output to be non-empty"
  }

  assert {
    condition     = output.frontend_url != ""
    error_message = "Expected frontend_url output to be non-empty"
  }

  assert {
    condition     = output.cognito_user_pool_id != ""
    error_message = "Expected cognito_user_pool_id output to be non-empty"
  }

  assert {
    condition     = output.cognito_client_id != ""
    error_message = "Expected cognito_client_id output to be non-empty"
  }

  assert {
    condition     = output.cloudwatch_dashboard_name == "p1-serverless-dev-overview"
    error_message = "Expected CloudWatch dashboard name to match project and environment naming convention"
  }
}
