Cloud & DevOps Terraform Projects Documentation

This single README.md separates both projects clearly so each architecture, directory tree, workflow, and operational note has its own dedicated section.

Serverless 3-Tier AWS Architecture (serverless-project)

AWS Modular Serverless Stack: S3 + CloudFront + Cognito + API Gateway + Lambda + SQS + Step Functions + DynamoDB + CloudWatch

📌 Project Overview

Modular serverless infrastructure on AWS provisioned with Terraform across five infrastructure modules and Python Lambda functions under src/lambdas/.

Frontend & Edge Layer (frontend-edge): Private S3 bucket for static web assets fronted by Amazon CloudFront with Origin Access Control (OAC) (https redirect, PriceClass_100).

Auth & API Layer (auth-api): Amazon Cognito User Pool and web client paired with an Amazon API Gateway REST API (v1/items) integrated with the API Lambda function.

Compute, Workflow & Data Layer (compute-workflow + data-config): Python Lambda functions (api_handler and workflow_worker), Amazon SQS workflow queue and Dead Letter Queue (DLQ), an AWS Step Functions state machine, an Amazon DynamoDB table (<project>-<env>-items) with encryption at rest and point-in-time recovery, a private encrypted S3 documents bucket with versioning and lifecycle rules, and runtime parameters in AWS Systems Manager (SSM) Parameter Store.

Observability Layer (observability): Amazon CloudWatch alarms, an Amazon SNS alert topic, and a CloudWatch Dashboard (<project>-<env>-overview).

📂 Directory Structure

serverless-project/
├── backend.tf
├── providers.tf
├── main.tf
├── variables.tf
├── outputs.tf
├── README.md
├── modules/
│   ├── auth-api/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   ├── compute-workflow/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   ├── data-config/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   ├── frontend-edge/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   └── observability/
│       ├── main.tf
│       ├── variables.tf
│       └── outputs.tf
├── src/
│   └── lambdas/
│       ├── requirements.txt
│       ├── api_handler/
│       │   ├── handler.py
│       │   └── requirements.txt
│       └── workflow_worker/
│           ├── handler.py
│           └── requirements.txt
└── tests/
    └── infra.tftest.hcl

🛠️ Prerequisites & Execution Steps

Verify AWS CLI identity:

aws sts get-caller-identity

Format and validate configuration locally:

terraform fmt -recursive
terraform validate

Run native tests (tests/):

terraform test

Plan and apply (when allowed by account policies):

terraform plan -var="alert_email=your-email@example.com"
terraform apply -var="alert_email=your-email@example.com"

🌐 Outputs and Verification (serverless-project)

api_endpoint_url: Base invoke URL for the API Gateway stage (v1).

frontend_url: CloudFront distribution URL serving the frontend bucket.

cognito_user_pool_id: ID of the Cognito User Pool.

cognito_client_id: ID of the Cognito web application client.

cloudwatch_dashboard_name: Name of the provisioned CloudWatch dashboard (<project>-<env>-overview).

⚠️ Environment & Policy Constraints (serverless-project)

SCP Restriction (p-sgzzpomq): In account 715832091281 (arn:aws:iam::715832091281:user/serverless-project), terraform test (command = plan) and terraform plan hit an explicit AccessDeniedException on states:ValidateStateMachineDefinition due to Service Control Policy p-sgzzpomq.

Status: The Terraform configuration and aws_sfn_state_machine resource remain unchanged; terraform fmt -recursive and terraform validate verify syntax and module wiring locally.

🧹 Cleanup (serverless-project)

terraform destroy -var="alert_email=your-email@example.com"