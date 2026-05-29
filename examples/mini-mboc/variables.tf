variable "region" {
  description = "AWS region (LocalStack ignores it but providers require it)."
  type        = string
  default     = "us-east-1"
}

variable "environment" {
  description = "Logical environment label baked into resource names and tags."
  type        = string
  default     = "dev"
}

variable "localstack_endpoint" {
  description = "LocalStack URL reachable from the runner container."
  type        = string
  default     = "http://localstack:4566"
}

variable "vpc_cidr" {
  description = "CIDR block for the lab VPC."
  type        = string
  default     = "10.0.0.0/16"
}

variable "private_subnets" {
  description = "Private subnet CIDRs — one per AZ."
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]
}
