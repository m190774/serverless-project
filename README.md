Cloud & DevOps Terraform Projects Documentation

This single README.md separates both projects clearly so each architecture, directory tree, workflow, and operational note has its own dedicated section.

# Serverless 3-Tier AWS Architecture Guide with Terraform

### AWS Modular Serverless Stack: S3 + CloudFront + Cognito + API Gateway + Lambda + SQS + Step Functions + DynamoDB + CloudWatch

---

## 📌 Project Overview

This project is a modular, serverless three-tier cloud infrastructure on **AWS** provisioned with **Terraform**. It separates infrastructure concerns across five reusable modules and Python Lambda handlers under `src/lambdas/`.

The project connects the core serverless layers:

1. **Frontend & Edge Layer (`frontend-edge`):** A private **S3** bucket for static web assets fronted by **Amazon CloudFront** with **Origin Access Control (OAC)** (`https` redirect, `PriceClass_100`).
2. **Auth & API Layer (`auth-api`):** An **Amazon Cognito** User Pool and web client paired with an **Amazon API Gateway** REST API (`v1/items`) integrated with the API Lambda function.
3. **Compute, Workflow & Data Layer (`compute-workflow` + `data-config`):** Python **Lambda** functions (`api_handler` and `workflow_worker`), **Amazon SQS** workflow queue and Dead Letter Queue (**DLQ**), an **AWS Step Functions** state machine, an **Amazon DynamoDB** table (`<project>-<env>-items`) with point-in-time recovery and encryption at rest, a private encrypted **S3** documents bucket with versioning and lifecycle expiration, and runtime parameters in **AWS Systems Manager (SSM) Parameter Store**.
4. **Observability Layer (`observability`):** **Amazon CloudWatch** alarms, an **Amazon SNS** alert topic, and a **CloudWatch Dashboard** (`<project>-<env>-overview`).

---

## 📂 Directory Structure

```text
serverless-project/
├── backend.tf                  # Terraform state backend configuration
├── providers.tf                # Terraform and AWS / archive provider configuration
├── main.tf                     # Root wiring across the five infrastructure modules
├── variables.tf                # Root input variables (project_name, environment, aws_region, alert_email)
├── outputs.tf                  # Root outputs (API URL, frontend URL, Cognito IDs, dashboard name)
├── README.md                   # Project documentation and execution guide
├── modules/
│   ├── auth-api/               # Cognito User Pool/Client, API Gateway REST API, Lambda invoke permission
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   ├── compute-workflow/       # Lambda packaging/functions, IAM roles/policies, SQS/DLQ, Step Functions
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   ├── data-config/            # DynamoDB table, private S3 docs bucket, SSM Parameter Store entries
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   ├── frontend-edge/          # S3 frontend bucket, CloudFront OAC, CloudFront distribution
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   └── observability/          # CloudWatch alarms, SNS topic/subscriptions, CloudWatch dashboard
│       ├── main.tf
│       ├── variables.tf
│       └── outputs.tf
├── src/
│   └── lambdas/
│       ├── requirements.txt    # Shared Python dependencies for Lambda functions
│       ├── api_handler/
│       │   ├── handler.py      # API Gateway HTTP handler
│       │   └── requirements.txt
│       └── workflow_worker/
│           ├── handler.py      # Asynchronous queue / workflow worker handler
│           └── requirements.txt
└── tests/
    └── infra.tftest.hcl        # Terraform native test suite (*.tftest.hcl)


## 🛠️ Prerequisites & Execution Steps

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

## 🌐 Outputs and Verification (serverless-project)

api_endpoint_url: Base invoke URL for the API Gateway stage (v1).

frontend_url: CloudFront distribution URL serving the frontend bucket.

cognito_user_pool_id: ID of the Cognito User Pool.

cognito_client_id: ID of the Cognito web application client.

cloudwatch_dashboard_name: Name of the provisioned CloudWatch dashboard (<project>-<env>-overview).

## ⚠️ Environment & Policy Constraints (serverless-project)

SCP Restriction (p-sgzzpomq): In account 715832091281 (arn:aws:iam::715832091281:user/serverless-project), terraform test (command = plan) and terraform plan hit an explicit AccessDeniedException on states:ValidateStateMachineDefinition due to Service Control Policy p-sgzzpomq.

Status: The Terraform configuration and aws_sfn_state_machine resource remain unchanged; terraform fmt -recursive and terraform validate verify syntax and module wiring locally.

## 🧹 Cleanup (serverless-project)

terraform destroy -var="alert_email=your-email@example.com"