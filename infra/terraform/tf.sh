#!/usr/bin/env bash
# Run Terraform for one stack in one environment.
#
#   ./tf.sh <env> <stack> <command> [extra terraform args]
#   ./tf.sh dev platform plan
#   ./tf.sh dev workspace apply
#
# env:   dev | test | prod   (test and prod are applied by CI only; see README)
# stack: platform | workspace
#
# Re-initialises the backend each run so switching environments can never point a
# plan at the wrong state file.
set -euo pipefail

usage() { sed -n '2,10p' "$0"; exit 1; }

[[ $# -ge 3 ]] || usage
env="$1"; stack="$2"; cmd="$3"; shift 3

case "$env" in dev|test|prod) ;; *) echo "unknown env: $env" >&2; usage ;; esac
case "$stack" in platform|workspace) ;; *) echo "unknown stack: $stack" >&2; usage ;; esac

if [[ "$env" != "dev" && "$cmd" =~ ^(apply|destroy|import)$ && "${CI:-}" != "true" ]]; then
  echo "Refusing to $cmd $env from a local machine. $env changes go through CI." >&2
  exit 1
fi

root="$(cd "$(dirname "$0")" && pwd)"
cd "$root/stacks/$stack"

terraform init -input=false -reconfigure \
  -backend-config="$root/envs/backend.hcl" \
  -backend-config="key=$env/$stack.tfstate" >/dev/null

case "$cmd" in
  plan|apply|destroy|import|refresh)
    terraform "$cmd" -input=false -var-file="$root/envs/$env/$stack.tfvars" "$@"
    ;;
  *)
    terraform "$cmd" "$@"
    ;;
esac
