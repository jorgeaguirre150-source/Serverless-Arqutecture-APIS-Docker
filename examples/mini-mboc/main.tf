# mini-MBOC — a deliberately tiny mirror of the real MBOC network module.
# Goal: enough resources to feel the plan/apply cycle, small enough to destroy in seconds.

locals {
  name_prefix = "${var.environment}-mboc"
}

# ───── Network ─────
resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = "${local.name_prefix}-vpc"
    Tier = "core"
  }
}

resource "aws_subnet" "private" {
  count             = length(var.private_subnets)
  vpc_id            = aws_vpc.main.id
  cidr_block        = var.private_subnets[count.index]
  availability_zone = "${var.region}${["a", "b", "c"][count.index]}"

  tags = {
    Name = "${local.name_prefix}-private-${count.index + 1}"
    Tier = "private"
  }
}

# ───── Data bucket (mirrors MBOC's S3 application bucket pattern) ─────
resource "aws_s3_bucket" "data" {
  bucket        = "${local.name_prefix}-data-${var.environment}"
  force_destroy = true

  tags = {
    Name    = "${local.name_prefix}-data"
    Purpose = "application-data"
  }
}

resource "aws_s3_bucket_versioning" "data" {
  bucket = aws_s3_bucket.data.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "data" {
  bucket = aws_s3_bucket.data.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}
