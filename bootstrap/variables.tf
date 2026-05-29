variable "region" {
  description = "AWS region for the lab."
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Used as a prefix on every resource name."
  type        = string
  default     = "mercedes-serverless-lab"
}

variable "environment" {
  description = "Logical environment label."
  type        = string
  default     = "dev"
}

variable "log_retention_days" {
  description = "CloudWatch log retention for the runner."
  type        = number
  default     = 7
}

variable "task_cpu" {
  description = "Fargate task CPU units (256 = 0.25 vCPU)."
  type        = string
  default     = "512"
}

variable "task_memory" {
  description = "Fargate task memory in MB."
  type        = string
  default     = "1024"
}
