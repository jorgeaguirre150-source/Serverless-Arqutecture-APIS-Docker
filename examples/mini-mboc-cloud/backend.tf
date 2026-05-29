# Partial backend config — bucket + region + dynamodb_table arrive at init time
# via -backend-config flags (see runner/entrypoint.sh).
terraform {
  backend "s3" {
    key     = "stacks/mini-mboc-cloud/terraform.tfstate"
    encrypt = true
  }
}
