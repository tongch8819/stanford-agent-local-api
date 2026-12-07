#!/usr/bin/env bash

set -euo pipefail

echo "== Host Check =="
echo

if command -v nvidia-smi >/dev/null 2>&1; then
  echo "[GPU]"
  nvidia-smi --query-gpu=index,name,memory.total,driver_version --format=csv,noheader
else
  echo "[GPU] nvidia-smi not found"
fi

echo
echo "[Python]"
python3 --version
pip3 --version

echo
echo "[Container Runtime]"
if command -v docker >/dev/null 2>&1; then
  docker --version
elif command -v podman >/dev/null 2>&1; then
  podman --version
else
  echo "not installed"
fi

echo
echo "[Torch Import Check]"
if python3 - <<'PY'
try:
    import torch
    print("torch:", torch.__version__)
    print("cuda available:", torch.cuda.is_available())
    print("device count:", torch.cuda.device_count())
except Exception as exc:
    print("torch import failed:", exc)
    raise
PY
then
  true
else
  echo "Global torch import failed. This repo uses an isolated .venv to avoid host pollution."
fi

echo
echo "[Port Check]"
python3 - <<'PY'
import socket
port = 8000
sock = socket.socket()
sock.settimeout(0.3)
try:
    sock.connect(("127.0.0.1", port))
except OSError:
    print(f"127.0.0.1:{port} is free")
else:
    print(f"127.0.0.1:{port} is already in use")
finally:
    sock.close()
PY
