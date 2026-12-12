# terraform {
#   backend "s3" {
#     bucket         = "REPLACE-WITH-YOUR-TFSTATE-BUCKET"
#     key            = "project-01/serverless-3tier/terraform.tfstate"
#     region         = "us-east-1"
#     dynamodb_table = "REPLACE-WITH-YOUR-TFLOCK-TABLE"
#     encrypt        = true
#   }
# }
