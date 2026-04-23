#!/usr/bin/env bash
set -euo pipefail

# Usage: ./scripts/deploy.sh <environment> <action>
# Example: ./scripts/deploy.sh shared init
#          ./scripts/deploy.sh dev plan
#          ./scripts/deploy.sh staging apply
#          ./scripts/deploy.sh prod destroy

VALID_ENVS=("shared" "dev" "staging" "prod")
VALID_ACTIONS=("init" "plan" "apply" "destroy" "output")

ENV="${1:-}"
ACTION="${2:-plan}"

# --- Validation ---
if [[ -z "$ENV" ]]; then
  echo "Usage: ./scripts/deploy.sh <environment> [action]"
  echo "  Environments: ${VALID_ENVS[*]}"
  echo "  Actions:      ${VALID_ACTIONS[*]} (default: plan)"
  exit 1
fi

if [[ ! " ${VALID_ENVS[*]} " =~ " ${ENV} " ]]; then
  echo "Error: Invalid environment '$ENV'. Must be one of: ${VALID_ENVS[*]}"
  exit 1
fi

if [[ ! " ${VALID_ACTIONS[*]} " =~ " ${ACTION} " ]]; then
  echo "Error: Invalid action '$ACTION'. Must be one of: ${VALID_ACTIONS[*]}"
  exit 1
fi

ENV_DIR="environments/${ENV}"

if [[ ! -d "$ENV_DIR" ]]; then
  echo "Error: Environment directory '$ENV_DIR' does not exist."
  exit 1
fi

echo "============================================"
echo " Environment : ${ENV}"
echo " Action      : ${ACTION}"
echo " Directory   : ${ENV_DIR}"
echo "============================================"

# --- Execute ---
case "$ACTION" in
  init)
    terraform -chdir="$ENV_DIR" init -backend-config=backend.hcl
    ;;
  plan)
    terraform -chdir="$ENV_DIR" plan
    ;;
  apply)
    terraform -chdir="$ENV_DIR" apply
    ;;
  destroy)
    terraform -chdir="$ENV_DIR" destroy
    ;;
  output)
    terraform -chdir="$ENV_DIR" output
    ;;
esac
