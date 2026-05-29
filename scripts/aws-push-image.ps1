# Mercedes Serverless Lab — Fase 2
# Builds the runner image and pushes it to the ECR repo from the bootstrap stack.
#
# Run AFTER `aws-bootstrap.ps1 apply` succeeds.

[CmdletBinding()]
param(
    [string]$Tag = "latest"
)

$ErrorActionPreference = "Stop"

$bootstrapDir = (Resolve-Path (Join-Path $PSScriptRoot ".." "bootstrap")).Path
$runnerDir    = (Resolve-Path (Join-Path $PSScriptRoot ".." "runner")).Path

# Read ECR URL + region from bootstrap outputs.
Push-Location $bootstrapDir
try {
    $ecrUrl = (terraform output -raw ecr_url).Trim()
    $region = (terraform output -raw region).Trim()
}
finally {
    Pop-Location
}

if (-not $ecrUrl) {
    throw "ECR URL not found. Did you run aws-bootstrap.ps1 apply?"
}

$registry = $ecrUrl.Split('/')[0]
$image    = "${ecrUrl}:${Tag}"

Write-Host "▶ ECR registry: $registry"   -ForegroundColor Cyan
Write-Host "▶ Target image: $image"      -ForegroundColor Cyan
Write-Host "▶ Region:       $region"     -ForegroundColor Cyan

# Login to ECR
Write-Host "`n[1/3] Authenticating Docker against ECR..." -ForegroundColor Yellow
aws ecr get-login-password --region $region | docker login --username AWS --password-stdin $registry

# Build
Write-Host "`n[2/3] Building runner image..." -ForegroundColor Yellow
docker build -t $image $runnerDir

# Push
Write-Host "`n[3/3] Pushing image to ECR..." -ForegroundColor Yellow
docker push $image

Write-Host "`n✔ Pushed: $image" -ForegroundColor Green
