# Default VPC / SG — used to launch tasks without provisioning a VPC just for the lab.
data "aws_vpc" "default" {
  default = true
}

data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}

data "aws_security_group" "default" {
  vpc_id = data.aws_vpc.default.id
  name   = "default"
}

output "ecr_url" {
  description = "Push the runner image here."
  value       = aws_ecr_repository.runner.repository_url
}

output "ecs_cluster" {
  description = "Cluster name used by aws-run-task.ps1."
  value       = aws_ecs_cluster.lab.name
}

output "task_definition" {
  description = "Task definition family used by aws-run-task.ps1."
  value       = aws_ecs_task_definition.runner.family
}

output "tfstate_bucket" {
  value = aws_s3_bucket.tfstate.id
}

output "tflock_table" {
  value = aws_dynamodb_table.tflock.name
}

output "log_group" {
  value = aws_cloudwatch_log_group.runner.name
}

output "default_vpc_id" {
  value = data.aws_vpc.default.id
}

output "default_subnet_ids" {
  value = data.aws_subnets.default.ids
}

output "default_security_group_id" {
  value = data.aws_security_group.default.id
}

output "region" {
  value = var.region
}
