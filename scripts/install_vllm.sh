#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VENV_DIR="${ROOT_DIR}/.venv"
VLLM_PKG="${VLLM_PKG:-vllm}"

if [[ ! -d "${VENV_DIR}" ]]; then
  echo ".venv not found, run bash scripts/setup_venv.sh first"
  exit 1
fi

PYTHON_BIN="${VENV_DIR}/bin/python"

if [[ ! -x "${PYTHON_BIN}" ]]; then
  echo "Python executable not found in ${VENV_DIR}; recreate the virtual environment first"
  exit 1
fi

"${PYTHON_BIN}" -m pip install "${VLLM_PKG}"

"${PYTHON_BIN}" - <<'PY'
import importlib
mod = importlib.import_module("vllm")
print("vllm:", getattr(mod, "__version__", "unknown"))
PY
