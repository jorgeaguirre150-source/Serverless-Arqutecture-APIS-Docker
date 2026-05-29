# Mercedes Serverless Lab — Windows helper
# Wraps the most common docker-compose calls so you can focus on the architecture.

[CmdletBinding()]
param(
    [Parameter(Position = 0)]
    [ValidateSet("up", "down", "build", "plan", "apply", "destroy", "output", "validate", "fmt", "shell", "logs", "status", "clean")]
    [string]$Action = "status",

    [string]$Stack = "mini-mboc"
)

$ErrorActionPreference = "Stop"
$env:STACK = $Stack

function Invoke-Runner([string]$verb) {
    docker compose run --rm runner $verb
}

switch ($Action) {
    "up"       { docker compose up -d localstack azurite }
    "down"     { docker compose down }
    "build"    { docker compose build runner }
    "plan"     { Invoke-Runner "plan" }
    "apply"    { Invoke-Runner "apply" }
    "destroy"  { Invoke-Runner "destroy" }
    "output"   { Invoke-Runner "output" }
    "validate" { Invoke-Runner "validate" }
    "fmt"      { Invoke-Runner "fmt" }
    "shell"    { docker compose run --rm runner shell }
    "logs"     { docker compose logs -f localstack }
    "status"   { docker compose ps }
    "clean"    { docker compose down -v; Write-Host "Volumes wiped." -ForegroundColor Yellow }
}
