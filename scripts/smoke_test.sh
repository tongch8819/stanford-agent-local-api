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

python - <<'PY'
import os
from openai import OpenAI

base_url = f"http://{os.environ['HOST']}:{os.environ['PORT']}/v1"
api_key = os.environ["API_KEY"]
model = os.environ["MODEL_NAME"]

client = OpenAI(base_url=base_url, api_key=api_key)

resp = client.chat.completions.create(
    model=model,
    temperature=0.2,
    messages=[
        {"role": "system", "content": "You are a concise assistant."},
        {"role": "user", "content": "Reply with only: smoke test passed"},
    ],
)

print(resp.choices[0].message.content)
PY
