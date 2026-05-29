terraform {
  required_version = ">= 1.9"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

# No LocalStack overrides — straight to real AWS via the runner's task role.
provider "aws" {
  region = var.region

  default_tags {
    tags = {
      Project   = "mercedes-serverless-lab"
      Stack     = "mini-mboc-cloud"
      ManagedBy = "terraform"
      Phase     = "2-fargate"
    }
  }
}
