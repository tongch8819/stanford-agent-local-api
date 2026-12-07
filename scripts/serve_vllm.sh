#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VENV_DIR="${ROOT_DIR}/.venv"
ENV_FILE="${ENV_FILE:-${ROOT_DIR}/.env}"

if [[ ! -d "${VENV_DIR}" ]]; then
  echo ".venv not found, run bash scripts/setup_venv.sh first"
  exit 1
fi

PYTHON_BIN="${VENV_DIR}/bin/python"

if [[ ! -x "${PYTHON_BIN}" ]]; then
  echo "Python executable not found in ${VENV_DIR}; recreate the virtual environment first"
  exit 1
fi

if [[ ! -f "${ENV_FILE}" ]]; then
  echo ".env not found, copy .env.example to .env first"
  exit 1
fi

cd "${ROOT_DIR}"
set -a
source "${ENV_FILE}"
set +a

SAFE_LD_LIBRARY_PATH="/usr/lib/x86_64-linux-gnu:/lib/x86_64-linux-gnu"
IFS=':' read -r -a LD_PATHS <<< "${LD_LIBRARY_PATH:-}"
for path in "${LD_PATHS[@]}"; do
  [[ -z "${path}" ]] && continue
  [[ "${path}" == *".trae-server"* ]] && continue
  case ":${SAFE_LD_LIBRARY_PATH}:" in
    *":${path}:"*) ;;
    *) SAFE_LD_LIBRARY_PATH="${SAFE_LD_LIBRARY_PATH}:${path}" ;;
  esac
done

export CUDA_DEVICE_MAX_CONNECTIONS="${CUDA_DEVICE_MAX_CONNECTIONS:-1}"
export LD_LIBRARY_PATH="${SAFE_LD_LIBRARY_PATH}"
export NCCL_DEBUG="${NCCL_DEBUG:-WARN}"
export PYTHONPATH="${ROOT_DIR}${PYTHONPATH:+:${PYTHONPATH}}"
unset RH2_PYTHONPATH
export VLLM_WORKER_MULTIPROC_METHOD="${VLLM_WORKER_MULTIPROC_METHOD:-spawn}"

echo "Starting vLLM server"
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
