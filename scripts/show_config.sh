#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

source "${ROOT_DIR}/scripts/env_helpers.sh"
ENV_FILE="$(resolve_env_file "${ROOT_DIR}")"
load_env_file "${ENV_FILE}"

cat <<EOF
CONFIG_FILE=${ENV_FILE}
HOST=${HOST}
PORT=${PORT}
API_KEY=${API_KEY}
MODEL_NAME=${MODEL_NAME}
TENSOR_PARALLEL_SIZE=${TENSOR_PARALLEL_SIZE}
GPU_MEMORY_UTILIZATION=${GPU_MEMORY_UTILIZATION}
MAX_MODEL_LEN=${MAX_MODEL_LEN}
DTYPE=${DTYPE}
EOF
