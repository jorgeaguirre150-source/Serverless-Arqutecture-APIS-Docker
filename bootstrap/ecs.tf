# ───── Fargate cluster — the serverless container runtime ─────
resource "aws_ecs_cluster" "lab" {
  name = "${local.name}-cluster"

  setting {
    name  = "containerInsights"
    value = "disabled" # keep it cheap for the lab
  }
}

resource "aws_ecs_cluster_capacity_providers" "lab" {
  cluster_name       = aws_ecs_cluster.lab.name
  capacity_providers = ["FARGATE", "FARGATE_SPOT"]

  # Spot is ~70% cheaper and totally fine for one-shot jobs that can be retried.
  default_capacity_provider_strategy {
    capacity_provider = "FARGATE_SPOT"
    weight            = 1
  }
}

# ───── Logs — the runner streams stdout/stderr here ─────
resource "aws_cloudwatch_log_group" "runner" {
  name              = "/ecs/${local.name}-runner"
  retention_in_days = var.log_retention_days
}

# ───── IAM ─────
data "aws_iam_policy_document" "ecs_tasks_assume" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["ecs-tasks.amazonaws.com"]
    }
  }
}

# Execution role — used by ECS itself to pull the image and write logs.
resource "aws_iam_role" "execution" {
  name               = "${local.name}-execution"
  assume_role_policy = data.aws_iam_policy_document.ecs_tasks_assume.json
}

resource "aws_iam_role_policy_attachment" "execution_managed" {
  role       = aws_iam_role.execution.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

# Task role — what the Terraform code INSIDE the container can do.
resource "aws_iam_role" "task" {
  name               = "${local.name}-task"
  assume_role_policy = data.aws_iam_policy_document.ecs_tasks_assume.json
}

data "aws_iam_policy_document" "task_perms" {
  # Terraform state and lock access.
  statement {
    sid    = "TerraformStateAndLock"
    effect = "Allow"
    actions = [
      "s3:ListBucket",
      "s3:GetObject",
      "s3:PutObject",
      "s3:DeleteObject",
      "dynamodb:GetItem",
      "dynamodb:PutItem",
      "dynamodb:DeleteItem"
    ]
    resources = [
      aws_s3_bucket.tfstate.arn,
      "${aws_s3_bucket.tfstate.arn}/*",
      aws_dynamodb_table.tflock.arn
    ]
  }

  # Resources the mini-mboc-cloud stack actually creates.
  # Broad on purpose for a learning sandbox — tighten when you move out of lab.
  statement {
    sid    = "MiniMbocDeploy"
    effect = "Allow"
    actions = [
      "ec2:*Vpc*",
      "ec2:*Subnet*",
      "ec2:Describe*",
      "ec2:CreateTags",
      "ec2:DeleteTags",
      "s3:CreateBucket",
      "s3:DeleteBucket",
      "s3:PutBucket*",
      "s3:GetBucket*",
      "s3:ListBucket*",
      "s3:PutEncryptionConfiguration",
      "s3:GetEncryptionConfiguration",
      "sts:GetCallerIdentity"
    ]
    resources = ["*"]
  }
}

resource "aws_iam_role_policy" "task" {
  name   = "${local.name}-task-perms"
  role   = aws_iam_role.task.id
  policy = data.aws_iam_policy_document.task_perms.json
}

# ───── Task definition — the blueprint for a Fargate run ─────
resource "aws_ecs_task_definition" "runner" {
  family                   = "${local.name}-runner"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = var.task_cpu
  memory                   = var.task_memory
  execution_role_arn       = aws_iam_role.execution.arn
  task_role_arn            = aws_iam_role.task.arn

  container_definitions = jsonencode([{
    name      = "runner"
    image     = "${aws_ecr_repository.runner.repository_url}:latest"
    essential = true

    environment = [
      { name = "AWS_DEFAULT_REGION", value = var.region },
      { name = "STACK", value = "mini-mboc-cloud" },
      { name = "USE_LOCALSTACK", value = "false" },
      { name = "TF_STATE_BUCKET", value = aws_s3_bucket.tfstate.id },
      { name = "TF_STATE_LOCK", value = aws_dynamodb_table.tflock.name }
    ]

    logConfiguration = {
      logDriver = "awslogs"
      options = {
        "awslogs-group"         = aws_cloudwatch_log_group.runner.name
        "awslogs-region"        = var.region
        "awslogs-stream-prefix" = "runner"
      }
    }
  }])
}
