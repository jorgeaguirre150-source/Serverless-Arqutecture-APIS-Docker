# Mercedes Serverless Lab — Fase 2
# Launches a Fargate task that runs Terraform against examples/mini-mboc-cloud/.
#
# Run AFTER `aws-bootstrap.ps1 apply` and `aws-push-image.ps1`.
#
# Usage:
#   .\scripts\aws-run-task.ps1 plan
#   .\scripts\aws-run-task.ps1 apply
#   .\scripts\aws-run-task.ps1 destroy
#   .\scripts\aws-run-task.ps1 output
#
# Behaviour:
#   1. Reads cluster / task-def / subnets / SG from bootstrap outputs
#   2. Launches a Fargate Spot task with the given action as command override
#   3. Tails CloudWatch logs until the task finishes

[CmdletBinding()]
param(
    [Parameter(Position = 0)]
    [ValidateSet("plan", "apply", "destroy", "output", "validate", "fmt")]
    [string]$Action = "plan",

    [switch]$NoTail
)

$ErrorActionPreference = "Stop"

$bootstrapDir = (Resolve-Path (Join-Path $PSScriptRoot ".." "bootstrap")).Path

Push-Location $bootstrapDir
try {
    $cluster   = (terraform output -raw ecs_cluster).Trim()
    $taskDef   = (terraform output -raw task_definition).Trim()
    $region    = (terraform output -raw region).Trim()
    $logGroup  = (terraform output -raw log_group).Trim()
    $subnetIds = (terraform output -json default_subnet_ids | ConvertFrom-Json)
    $sgId      = (terraform output -raw default_security_group_id).Trim()
}
finally {
    Pop-Location
}

$subnetCsv = ($subnetIds -join ",")

# Build the container override (action becomes the entrypoint argument).
$overridesObj = @{
    containerOverrides = @(
        @{
            name    = "runner"
            command = @($Action)
        }
    )
}
$overridesJson = $overridesObj | ConvertTo-Json -Depth 5 -Compress

# AWS CLI on Windows expects --overrides as a JSON string OR a file URI.
# File URI is more reliable across quoting edge cases.
$overridesFile = New-TemporaryFile
$overridesJson | Out-File -FilePath $overridesFile -Encoding utf8 -NoNewline

$networkCfg = "awsvpcConfiguration={subnets=[$subnetCsv],securityGroups=[$sgId],assignPublicIp=ENABLED}"

Write-Host "▶ Launching Fargate task" -ForegroundColor Cyan
Write-Host "   cluster:    $cluster"
Write-Host "   task def:   $taskDef"
Write-Host "   action:     $Action"
Write-Host "   capacity:   FARGATE_SPOT"

$taskArn = aws ecs run-task `
    --cluster $cluster `
    --task-definition $taskDef `
    --capacity-provider-strategy "capacityProvider=FARGATE_SPOT,weight=1" `
    --network-configuration $networkCfg `
    --overrides "file://$overridesFile" `
    --region $region `
    --query 'tasks[0].taskArn' `
    --output text

Remove-Item $overridesFile -Force -ErrorAction SilentlyContinue

if (-not $taskArn -or $taskArn -eq "None") {
    throw "Task launch failed."
}

$taskId = $taskArn.Split('/')[-1]
Write-Host "`n✔ Task launched: $taskId" -ForegroundColor Green

if ($NoTail) {
    Write-Host "Skipping log tail. Stream manually:" -ForegroundColor Yellow
    Write-Host "   aws logs tail $logGroup --follow --since 1m"
    exit 0
}

Write-Host "`n▶ Waiting for task to start (Fargate cold start ~30s)..." -ForegroundColor Cyan
aws ecs wait tasks-running --cluster $cluster --tasks $taskArn --region $region 2>$null

Write-Host "`n▶ Tailing logs (Ctrl+C to detach — task keeps running)" -ForegroundColor Cyan
Write-Host "──────────────────────────────────────────────────────────"
aws logs tail $logGroup --follow --since 1m --region $region
