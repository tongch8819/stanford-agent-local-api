SHELL := /bin/bash

.PHONY: help check-host setup serve smoke example list-configs show-config

help:
	@echo "Targets:"
	@echo "  make check-host  - 检查 GPU / Python / 网络端口条件"
	@echo "  make setup       - 创建 .venv 并安装依赖"
	@echo "  make serve       - 启动 OpenAI 兼容本地模型 API"
	@echo "  make smoke       - 对本地 API 做最小连通性验证"
	@echo "  make example     - 运行最小 OpenAI SDK 客户端示例"
	@echo "  make list-configs - 列出可切换的 configs/*.env"
	@echo "  make show-config - 显示当前生效配置"
	@echo ""
	@echo "可选参数:"
	@echo "  PROFILE=<name>   - 使用 configs/<name>.env"
	@echo "  ENV_FILE=<path>  - 使用指定配置文件路径"

check-host:
	@bash scripts/check_host.sh

setup:
	@bash scripts/setup_venv.sh

serve:
	@PROFILE="$(PROFILE)" ENV_FILE="$(ENV_FILE)" bash scripts/serve_vllm.sh

smoke:
	@PROFILE="$(PROFILE)" ENV_FILE="$(ENV_FILE)" bash scripts/smoke_test.sh

example:
	@PROFILE="$(PROFILE)" ENV_FILE="$(ENV_FILE)" bash scripts/run_example.sh

list-configs:
	@find configs -maxdepth 1 -type f -name '*.env' -printf '%f\n' | sed 's/\.env$$//' | sort

show-config:
	@PROFILE="$(PROFILE)" ENV_FILE="$(ENV_FILE)" bash scripts/show_config.sh
