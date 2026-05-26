#!/bin/bash

# vLLM服务启动脚本
# 支持动态加载LoRA适配器

set -e

# 基础配置
BASE_MODEL_PATH="/models/qwen3-4b-rpg-roleplay-v2"
LORA_KONGZI_PATH="/adapters/qwen3-kongzi-lora"
LORA_LIBAI_PATH="/adapters/qwen3-libai-lora"

# 检查模型是否存在
if [ ! -d "$BASE_MODEL_PATH" ]; then
    echo "错误: 基础模型不存在: $BASE_MODEL_PATH"
    exit 1
fi

# 构建LoRA路径参数
LORA_ARGS=""
if [ -d "$LORA_KONGZI_PATH" ]; then
    LORA_ARGS="$LORA_ARGS --lora-modules kongzi=$LORA_KONGZI_PATH"
    echo "已加载孔子LoRA适配器: $LORA_KONGZI_PATH"
fi

if [ -d "$LORA_LIBAI_PATH" ]; then
    LORA_ARGS="$LORA_ARGS --lora-modules libai=$LORA_LIBAI_PATH"
    echo "已加载李白LoRA适配器: $LORA_LIBAI_PATH"
fi

# 启动vLLM服务
echo "启动vLLM服务..."
echo "基础模型: $BASE_MODEL_PATH"
echo "LoRA参数: $LORA_ARGS"

python3 -m vllm.entrypoints.openai.api_server \
    --model "$BASE_MODEL_PATH" \
    --host 0.0.0.0 \
    --port 8002 \
    --tensor-parallel-size 1 \
    --max-model-len 4096 \
    --dtype auto \
    --gpu-memory-utilization 0.9 \
    $LORA_ARGS