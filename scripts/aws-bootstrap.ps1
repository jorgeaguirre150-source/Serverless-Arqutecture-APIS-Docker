# Mercedes Serverless Lab — Fase 2
# Deploys the AWS scaffolding the runner needs (ECR, S3 state, DynamoDB, ECS).
#
# Prereqs (do once on your machine):
#   1. AWS sandbox account with $5 budget alert configured
#   2. `aws configure` with the sandbox IAM user (us-east-1 by default)
#   3. Docker Desktop running
#
# Usage:
#   .\scripts\aws-bootstrap.ps1 plan
#   .\scripts\aws-bootstrap.ps1 apply
#   .\scripts\aws-bootstrap.ps1 output
#   .\scripts\aws-bootstrap.ps1 destroy   # cleanup at end of session

[CmdletBinding()]
param(
    [Parameter(Position = 0)]
    [ValidateSet("init", "plan", "apply", "destroy", "output", "validate")]
    [string]$Action = "plan"
)

$ErrorActionPreference = "Stop"

$bootstrapDir = Join-Path $PSScriptRoot ".." "bootstrap"
$bootstrapDir = (Resolve-Path $bootstrapDir).Path

Write-Host "▶ Bootstrap stack: $Action" -ForegroundColor Cyan

Push-Location $bootstrapDir
try {
    if ($Action -in @("plan", "apply", "destroy", "output")) {
        terraform init -input=false
    }

    switch ($Action) {
        "init"     { terraform init -upgrade }
        "plan"     { terraform plan }
        "apply"    { terraform apply -auto-approve }
        "destroy"  { terraform destroy -auto-approve }
        "output"   { terraform output }
        "validate" { terraform init -backend=false; terraform validate }
    }
}
finally {
    Pop-Location
}
