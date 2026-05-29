terraform {
  required_version = ">= 1.9"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

# AWS provider pointed at LocalStack.
# In Fase 2 we delete the endpoints block and credentials → same code, real AWS.
provider "aws" {
  region                      = var.region
  access_key                  = "test"
  secret_key                  = "test"
  s3_use_path_style           = true
  skip_credentials_validation = true
  skip_metadata_api_check     = true
  skip_requesting_account_id  = true

  endpoints {
    s3       = var.localstack_endpoint
    ec2      = var.localstack_endpoint
    iam      = var.localstack_endpoint
    sts      = var.localstack_endpoint
    dynamodb = var.localstack_endpoint
    logs     = var.localstack_endpoint
  }

  default_tags {
    tags = {
      Project   = "mercedes-serverless-lab"
      Stack     = "mini-mboc"
      ManagedBy = "terraform"
      Phase     = "1-local-emulation"
    }
  }
}
