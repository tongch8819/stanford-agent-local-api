#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VENV_DIR="${ROOT_DIR}/.venv"

source "${ROOT_DIR}/scripts/env_helpers.sh"
ENV_FILE="$(resolve_env_file "${ROOT_DIR}")"

if [[ ! -d "${VENV_DIR}" ]]; then
  echo ".venv not found, run bash scripts/setup_venv.sh first"
  exit 1
fi

source "${VENV_DIR}/bin/activate"
cd "${ROOT_DIR}"
export PYTHONPATH="${ROOT_DIR}${PYTHONPATH:+:${PYTHONPATH}}"
load_env_file "${ENV_FILE}"

export OPENAI_BASE_URL="http://${HOST}:${PORT}/v1"
export OPENAI_API_KEY="${API_KEY}"
export OPENAI_MODEL="${MODEL_NAME}"

python examples/openai_client.py
