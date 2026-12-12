# Cloud & DevOps Terraform Projects Documentation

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
```    

## 🛠️ Prerequisites

Before running the project against a real AWS account, make sure these tools are available on your machine:

1. **Terraform CLI**: version `1.7.0` or newer.
2. **Verify AWS CLI identity**: 
   ```bash
   aws configure
   ```
3. Verify that you are logged in:
   ```bash
   aws sts get-caller-identity
   ```

---

### Step 1: Initialize Terraform

Download the providers and register the local modules:

```bash
terraform init
```

### Step 2: Format and Validate

Make sure the syntax is correct and the configuration has no errors:

```bash
terraform fmt -recursive
terraform validate
```

### Step 3: Run the Native Automated Tests

Check the network, private subnets, database and output requirements programmatically (AWS is mocked, so no credentials are needed):

```bash
terraform test
```

### Step 4: Review the Plan

Generate a plan that shows the resources that will be created in AWS:

```bash
terraform plan
```

### Step 5: Apply and Deploy

Build the actual resources on your AWS account:

```bash
terraform apply -auto-approve
```


## 🧹 Cleanup and Teardown to Avoid Costs

After you finish testing the project, destroy all cloud resources right away to avoid using up your account credit:

```bash
terraform destroy -auto-approve -var="alert_email=placeholder@example.com"

```