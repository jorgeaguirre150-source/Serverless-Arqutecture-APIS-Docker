# Same resources as examples/mini-mboc/main.tf — the lesson is the diff:
# what stays the same when you move from local emulation to real cloud.

locals {
  name_prefix = "${var.project_name}-${var.environment}"
}

data "aws_caller_identity" "current" {}

# ───── Network ─────
resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = "${local.name_prefix}-mboc-vpc"
    Tier = "core"
  }
}

resource "aws_subnet" "private" {
  count             = length(var.private_subnets)
  vpc_id            = aws_vpc.main.id
  cidr_block        = var.private_subnets[count.index]
  availability_zone = "${var.region}${["a", "b", "c"][count.index]}"

  tags = {
    Name = "${local.name_prefix}-mboc-private-${count.index + 1}"
    Tier = "private"
  }
}

# ───── Data bucket — account-id suffix because S3 names are global. ─────
resource "aws_s3_bucket" "data" {
  bucket        = "${local.name_prefix}-mboc-data-${data.aws_caller_identity.current.account_id}"
  force_destroy = true

  tags = {
    Name    = "${local.name_prefix}-mboc-data"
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

resource "aws_s3_bucket_public_access_block" "data" {
  bucket                  = aws_s3_bucket.data.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}
