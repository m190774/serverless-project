# 1. Data & Configuration Layer
module "data_config" {
  source = "./modules/data-config"

  project_name = var.project_name
  environment  = var.environment
  ssm_prefix   = "/${var.project_name}/${var.environment}"
}

# 2. Compute & Asynchronous Workflow Layer
module "compute_workflow" {
  source = "./modules/compute-workflow"

  project_name        = var.project_name
  environment         = var.environment
  dynamodb_table_name = module.data_config.dynamodb_table_name
  dynamodb_table_arn  = module.data_config.dynamodb_table_arn
  docs_bucket_name    = module.data_config.docs_bucket_name
  docs_bucket_arn     = module.data_config.docs_bucket_arn
}

# 3. Authentication & API Layer
module "auth_api" {
  source = "./modules/auth-api"

  project_name             = var.project_name
  environment              = var.environment
  api_lambda_invoke_arn    = module.compute_workflow.api_lambda_invoke_arn
  api_lambda_function_name = module.compute_workflow.api_lambda_function_name
}

# 4. Frontend & Edge Delivery Layer
module "frontend_edge" {
  source = "./modules/frontend-edge"

  project_name         = var.project_name
  environment          = var.environment
  api_endpoint_url     = module.auth_api.api_endpoint_url
  cognito_user_pool_id = module.auth_api.cognito_user_pool_id
  cognito_client_id    = module.auth_api.cognito_client_id
}

# 5. Observability & Alerting Layer
module "observability" {
  source = "./modules/observability"

  project_name                = var.project_name
  environment                 = var.environment
  alert_email                 = var.alert_email
  api_lambda_function_name    = module.compute_workflow.api_lambda_function_name
  worker_lambda_function_name = module.compute_workflow.worker_lambda_function_name
  dlq_name                    = module.compute_workflow.workflow_dlq_name
  api_rest_id                 = module.auth_api.api_rest_id
}
