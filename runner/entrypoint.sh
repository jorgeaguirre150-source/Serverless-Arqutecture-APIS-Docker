#!/usr/bin/env bash
# Mercedes Serverless Runner — entrypoint
# Behaves like a serverless job: receives an action, runs to completion, exits.
set -euo pipefail

ACTION="${1:-help}"
STACK="${STACK:-}"
STACKS_ROOT="${STACKS_ROOT:-/workspace/examples}"

usage() {
  cat <<'EOF'
Mercedes Serverless Runner — Fase 1

Usage:  <action>

Actions:
  init       Initialize terraform for $STACK
  plan       Plan changes for $STACK
  apply      Apply changes for $STACK (auto-approve)
  destroy    Destroy $STACK
  validate   Validate terraform syntax (no backend)
  fmt        Format terraform code recursively
  output     Show stack outputs
  shell      Drop into bash inside the container
  help       Show this message

Env vars:
  STACK             Sub-directory under /workspace/examples (e.g. "mini-mboc")
  STACKS_ROOT       Override examples root (default /workspace/examples)
  AWS_ENDPOINT_URL  LocalStack endpoint (set by docker-compose)
  TF_LOG            Terraform log level (TRACE|DEBUG|INFO|WARN|ERROR)

Examples:
  docker compose run --rm runner plan
  docker compose run --rm -e STACK=mini-mboc runner apply
EOF
}

log()  { printf "\033[1;36m▶ %s\033[0m\n" "$*"; }
warn() { printf "\033[1;33m! %s\033[0m\n" "$*"; }
err()  { printf "\033[1;31m✖ %s\033[0m\n" "$*" >&2; }

case "$ACTION" in
  help|-h|--help) usage; exit 0 ;;
  shell)          exec bash ;;
esac

if [[ -z "$STACK" ]]; then
  err "STACK env var is required (e.g. STACK=mini-mboc)"
  usage; exit 1
fi

STACK_DIR="${STACKS_ROOT}/${STACK}"
if [[ ! -d "$STACK_DIR" ]]; then
  err "Stack directory not found: $STACK_DIR"
  exit 1
fi

cd "$STACK_DIR"

log "Action: $ACTION   Stack: $STACK   Dir: $STACK_DIR"
echo "──────────────────────────────────────────────────────────"

# tf_init — adds remote backend config when TF_STATE_BUCKET is exported.
# Fase 1 (LocalStack) leaves it unset → local backend.
# Fase 2+ (Fargate) sets it via the task definition → S3 backend.
tf_init() {
  local args=( "-input=false" "$@" )
  if [[ -n "${TF_STATE_BUCKET:-}" ]]; then
    args+=(
      "-backend-config=bucket=${TF_STATE_BUCKET}"
      "-backend-config=region=${AWS_DEFAULT_REGION:-us-east-1}"
    )
    [[ -n "${TF_STATE_LOCK:-}" ]] && \
      args+=( "-backend-config=dynamodb_table=${TF_STATE_LOCK}" )
    log "Backend: s3://${TF_STATE_BUCKET}  lock: ${TF_STATE_LOCK:-<none>}"
  else
    log "Backend: local"
  fi
  terraform init "${args[@]}"
}

case "$ACTION" in
  init)
    tf_init -upgrade
    ;;
  plan)
    tf_init
    terraform plan -out=tfplan
    ;;
  apply)
    tf_init
    terraform apply
    ;;
  destroy)
    tf_init
    terraform destroy
    ;;
  validate)
    terraform init -backend=false
    terraform validate
    ;;
  fmt)
    terraform fmt -recursive
    ;;
  output)
    tf_init
    terraform output
    ;;
  *)
    err "Unknown action: $ACTION"
    usage; exit 1
    ;;
esac

log "Done — exit 0 (the serverless way)"
