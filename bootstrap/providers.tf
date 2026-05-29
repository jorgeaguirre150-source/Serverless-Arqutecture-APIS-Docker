terraform {
  required_version = ">= 1.9"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

# Real AWS — credentials taken from the host's `aws configure` / env vars.
provider "aws" {
  region = var.region

  default_tags {
    tags = {
      Project   = "mercedes-serverless-lab"
      Stack     = "bootstrap"
      ManagedBy = "terraform"
      Phase     = "2-fargate"
    }
  }
}
