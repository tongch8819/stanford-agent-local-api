SHELL := /bin/bash

.PHONY: help check-host setup serve smoke example

help:
	@echo "Targets:"
	@echo "  make check-host  - 检查 GPU / Python / 网络端口条件"
	@echo "  make setup       - 创建 .venv 并安装依赖"
	@echo "  make serve       - 启动 OpenAI 兼容本地模型 API"
	@echo "  make smoke       - 对本地 API 做最小连通性验证"
	@echo "  make example     - 运行最小 OpenAI SDK 客户端示例"

check-host:
	@bash scripts/check_host.sh

setup:
	@bash scripts/setup_venv.sh

serve:
	@bash scripts/serve_vllm.sh

smoke:
	@bash scripts/smoke_test.sh

example:
	@source .venv/bin/activate && export PYTHONPATH="$$(pwd)$${PYTHONPATH:+:$${PYTHONPATH}}" && python examples/openai_client.py
