# Stanford Agent Local API

这个仓库用于把公开课里依赖云端 LLM API 的示例，改造成可在本机运行的 OpenAI 兼容接口。

当前设计目标：

1. 优先兼容公开课常见的 `OpenAI SDK` 调用方式。
2. 支持本地开源模型，避免继续购买云 API。
3. 在当前机器 `4 x NVIDIA B200` 上可扩展到长期常驻服务。
4. 保留单卡 smoke 模式，先把整条链路跑通。
5. 支持保留多份配置，按 profile 快速切换启动参数。

## 为什么这样设计

公开课里的 agent 代码大多并不关心底层模型是谁，只关心两件事：

- 能不能通过 `chat.completions` 或类似接口发起对话。
- 能不能支持较强的指令跟随、长上下文和工具调用。

因此最稳妥的做法不是去改每份课程代码，而是在本地起一个 **OpenAI 兼容服务**。  
课程代码只要改 `base_url` 和 `api_key`，大部分就能继续用。

## 技术路线

推荐默认路线：

- 推理引擎：`vLLM`
- 对外协议：OpenAI-compatible `/v1`
- 模型家族：`Qwen2.5 Instruct`
- 客户端：`openai` Python SDK

这样选的原因：

- `vLLM` 是目前最常见的本地高性能 LLM 服务方案之一。
- OpenAI 兼容接口最容易接入 Stanford agent 课程里的代码。
- `Qwen` 指令模型在多轮对话、函数调用、agent 任务里通常比很多纯聊天模型更合适。
- 你这台机器有 4 张 B200，完全可以把仓库做成“先小模型验证，再切大模型常驻”。

## 推荐模型档位

### 1. Smoke 验证

用于先验证环境、API 和课程代码接线是否正确：

- 模型：`Qwen/Qwen2.5-7B-Instruct`
- 卡数：`1`
- 用途：快速下载、快速起服务、快速查错

### 2. 平衡默认档

用于长期本地开发，比较推荐：

- 模型：`Qwen/Qwen2.5-32B-Instruct`
- 卡数：`4`
- 用途：本地 agent、工具调用、工作流测试

### 3. 强能力档

用于更复杂的 Agent 任务：

- 模型：`Qwen/Qwen2.5-72B-Instruct`
- 卡数：`4`
- 用途：更强推理、更稳定的多步任务

## 当前环境结论

我在这台机器上确认到：

- GPU：`4 x NVIDIA B200`
- 单卡显存：约 `183 GB`
- 驱动：`580.126.20`
- CUDA：`13.1`
- Python：`3.12.4`
- `git`、`pip` 可用
- `docker` / `podman` 当前不可用

另外还发现一个重要现象：

- 全局环境里的 `torch` 直接导入失败，原因是 `libstdc++` 版本冲突。
- 宿主机默认 `_sqlite3` 扩展也有动态库符号问题。

所以这个仓库默认不依赖宿主机的全局 Python 包，而是使用：

- 项目内独立 `.venv`
- 项目内显式安装 `vllm`、`openai` 等依赖
- 项目内 `sitecustomize.py` 自动切换到 `pysqlite3-binary`
- `setup_venv.sh` 会把仓库根目录注入虚拟环境 `PYTHONPATH`

这一步是为了提高“能跑通”的概率。

## 仓库结构

```text
stanford-agent-local-api/
├── .env.example
├── .gitignore
├── Makefile
├── README.md
├── requirements.txt
├── sitecustomize.py
├── configs/
│   ├── model-profiles.env
│   ├── qwen32b.env
│   └── qwen32b-2gpu.env
├── examples/
│   └── openai_client.py
└── scripts/
│   ├── check_host.sh
│   ├── env_helpers.sh
│   ├── install_vllm.sh
│   ├── run_example.sh
│   ├── serve_vllm.sh
│   ├── show_config.sh
│   ├── setup_venv.sh
│   └── smoke_test.sh
```

## 快速开始

### 1. 检查宿主机

```bash
make check-host
```

### 2. 建立虚拟环境

```bash
make setup
```

### 3. 安装 vLLM

```bash
bash scripts/install_vllm.sh
```

如果官方后续对 B200 / CUDA 13.1 的推荐安装命令发生变化，可以这样覆盖：

```bash
VLLM_PKG='vllm' bash scripts/install_vllm.sh
```

### 4. 生成本地配置

```bash
cp .env.example .env
```

先保持默认配置，验证单卡 smoke 模式：

```dotenv
MODEL_NAME=Qwen/Qwen2.5-7B-Instruct
TENSOR_PARALLEL_SIZE=1
```

说明：

- `.env` 仍然是默认配置，兼容你之前的使用方式。
- 现在也支持通过 `PROFILE=<name>` 直接切换到 `configs/<name>.env`。
- 如果你有临时配置文件，也可以直接传 `ENV_FILE=/path/to/file.env`。

### 5. 启动服务

```bash
make serve
```

或者直接切换 profile 启动：

```bash
make serve PROFILE=qwen32b
make serve PROFILE=qwen32b-2gpu
```

服务起来以后，会暴露 OpenAI 兼容接口：

- `http://127.0.0.1:8000/v1`

### 6. 做最小连通性验证

```bash
make smoke
```

也可以对指定 profile 做验证：

```bash
make smoke PROFILE=qwen32b-2gpu
```

### 7. 运行最小示例客户端

```bash
export OPENAI_BASE_URL=http://127.0.0.1:8000/v1
export OPENAI_API_KEY=local-dev-key
export OPENAI_MODEL=Qwen/Qwen2.5-7B-Instruct
make example
```

如果使用 profile，则不需要手工 export：

```bash
make example PROFILE=qwen32b-2gpu
```

## 配置切换

为了适配开发机 GPU 资源动态变化的情况，现在支持三种配置来源，优先级从高到低如下：

1. `ENV_FILE=/absolute/or/relative/path.env`
2. `PROFILE=<name>`，自动解析为 `configs/<name>.env`
3. 默认 `.env`

常用命令：

```bash
make list-configs
make show-config PROFILE=qwen32b-2gpu
make serve PROFILE=qwen32b-2gpu
make smoke PROFILE=qwen32b-2gpu
make example PROFILE=qwen32b-2gpu
```

目前仓库里已有这些配置：

- `.env`：默认本地工作配置，通常保留为单卡 smoke。
- `configs/qwen32b.env`：原有 4 卡 32B 配置。
- `configs/qwen32b-2gpu.env`：新增 2 卡 32B 配置，适合当前这台 2 x A100 80GB 机器。

建议做法：

- 把最稳妥、最低成本的调试参数放在 `.env`。
- 把不同 GPU 档位分别保存为 `configs/*.env`。
- 每次资源变化时，只切 `PROFILE`，不要反复改写 `.env`。

## 切到 4 卡模式

当单卡 smoke 验证通过后，再改 `.env`：

```dotenv
MODEL_NAME=Qwen/Qwen2.5-32B-Instruct
TENSOR_PARALLEL_SIZE=4
MAX_MODEL_LEN=32768
GPU_MEMORY_UTILIZATION=0.92
```

或者更强一些：

```dotenv
MODEL_NAME=Qwen/Qwen2.5-72B-Instruct
TENSOR_PARALLEL_SIZE=4
MAX_MODEL_LEN=32768
GPU_MEMORY_UTILIZATION=0.92
```

## 如何接 Stanford 公开课代码

如果课程代码原来是：

```python
from openai import OpenAI

client = OpenAI(api_key="YOUR_OPENAI_KEY")
```

改成：

```python
from openai import OpenAI

client = OpenAI(
    api_key="local-dev-key",
    base_url="http://127.0.0.1:8000/v1",
)
```

调用时把模型名改成你本地服务启动时使用的名字，例如：

```python
response = client.chat.completions.create(
    model="Qwen/Qwen2.5-32B-Instruct",
    messages=[{"role": "user", "content": "hello"}],
)
```

## 后续建议

这个仓库现在是第一版基础骨架，下一步最值得补的能力有：

1. 增加 `litellm proxy` 层，用统一模型别名兼容更多课程示例。
2. 增加 `tool calling` 示例，验证 agent 工具调用链路。
3. 增加 `systemd` 或 `tmux` 常驻部署脚本。
4. 增加下载模型缓存目录与磁盘占用说明。
5. 补一个 `notebooks/` 目录，直接放公开课实验改造版。

## 我对这版设计的判断

这版仓库已经满足你当前的核心目标：

- 有独立 git 仓库。
- 有明确的本地模型 API 技术路线。
- 能对接 Stanford agent 课程常见代码形式。
- 考虑到了你现在这台 `4 x B200` 机器。
- 明确规避了当前宿主机全局 `torch` 导入冲突。

如果你要，我下一步可以继续直接做两件事中的任意一个：

1. 把这个仓库补成“可直接一键安装并启动”的版本。
2. 直接把某一份 Stanford agent 公开课代码接进来，替换成走本地模型 API。
