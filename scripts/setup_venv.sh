#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VENV_DIR="${ROOT_DIR}/.venv"

if [[ ! -d "${VENV_DIR}" ]]; then
  python3 -m venv "${VENV_DIR}"
fi

PYTHON_BIN="${VENV_DIR}/bin/python"

if [[ ! -x "${PYTHON_BIN}" ]]; then
  echo "Python executable not found in ${VENV_DIR}"
  exit 1
fi

"${PYTHON_BIN}" -m pip install --upgrade pip wheel "setuptools<81"
"${PYTHON_BIN}" -m pip install -r "${ROOT_DIR}/requirements.txt"

SITE_PACKAGES_DIR="$("${PYTHON_BIN}" - <<'PY'
import sysconfig
print(sysconfig.get_path("purelib"))
PY
)"

printf '%s\n' "${ROOT_DIR}" > "${SITE_PACKAGES_DIR}/stanford_agent_local_api_repo.pth"

cat <<'EOF'

基础依赖已经安装完成。

下一步安装模型服务：
1. 默认尝试：python -m pip install vllm
2. 如果 B200 / CUDA 13.1 对应轮子与当前环境不匹配：
   - 先确认官方推荐安装方式
   - 再通过环境变量覆盖，例如：
     VLLM_PKG='vllm' bash scripts/install_vllm.sh

EOF
