#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VENV_DIR="${ROOT_DIR}/.venv"

# Shared config resolution for .env / PROFILE / explicit ENV_FILE modes.
source "${ROOT_DIR}/scripts/env_helpers.sh"
ENV_FILE="$(resolve_env_file "${ROOT_DIR}")"

if [[ ! -d "${VENV_DIR}" ]]; then
  echo ".venv not found, run bash scripts/setup_venv.sh first"
  exit 1
fi

PYTHON_BIN="${VENV_DIR}/bin/python"

if [[ ! -x "${PYTHON_BIN}" ]]; then
  echo "Python executable not found in ${VENV_DIR}; recreate the virtual environment first"
  exit 1
fi

cd "${ROOT_DIR}"
load_env_file "${ENV_FILE}"

export CUDA_DEVICE_MAX_CONNECTIONS="${CUDA_DEVICE_MAX_CONNECTIONS:-1}"
export LD_LIBRARY_PATH="$(sanitize_ld_library_path)"
export NCCL_DEBUG="${NCCL_DEBUG:-WARN}"
export PYTHONPATH="${ROOT_DIR}${PYTHONPATH:+:${PYTHONPATH}}"
unset RH2_PYTHONPATH
export VLLM_WORKER_MULTIPROC_METHOD="${VLLM_WORKER_MULTIPROC_METHOD:-spawn}"

echo "Starting vLLM server"
echo "CONFIG_FILE=${ENV_FILE}"
echo "LD_LIBRARY_PATH=${LD_LIBRARY_PATH}"
echo "MODEL_NAME=${MODEL_NAME}"
echo "HOST=${HOST}"
echo "PORT=${PORT}"
echo "TENSOR_PARALLEL_SIZE=${TENSOR_PARALLEL_SIZE}"

"${PYTHON_BIN}" -m vllm.entrypoints.openai.api_server \
  --host "${HOST}" \
  --port "${PORT}" \
  --api-key "${API_KEY}" \
  --model "${MODEL_NAME}" \
  --served-model-name "${MODEL_NAME}" \
  --tensor-parallel-size "${TENSOR_PARALLEL_SIZE}" \
  --gpu-memory-utilization "${GPU_MEMORY_UTILIZATION}" \
  --max-model-len "${MAX_MODEL_LEN}" \
  --dtype "${DTYPE}"
