FROM nvcr.io/nvidia/pytorch:24.05-py3

# 安装系统依赖
RUN apt-get update && apt-get install -y --no-install-recommends \
    curl \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# 安装vLLM和相关依赖
RUN pip install --upgrade pip
RUN pip install vllm==0.6.3 \
    transformers==4.44.2 \
    torch==2.3.1 \
    sentencepiece \
    accelerate

# 创建工作目录
WORKDIR /app

# 复制模型文件（在构建时挂载或复制）
# 注意：实际使用时需要将训练好的LoRA适配器放在models目录下

EXPOSE 8002

# 启动vLLM服务器，支持多LoRA适配器
CMD ["python", "-m", "vllm.entrypoints.openai.api_server", \
     "--model", "/app/models/base-model", \
     "--served-model-name", "base-model", \
     "--enable-lora", \
     "--lora-modules", \
     "kongzi=/app/models/qwen3-kongzi-lora,libai=/app/models/qwen3-libai-lora", \
     "--max-lora-rank", "64", \
     "--host", "0.0.0.0", \
     "--port", "8002", \
     "--tensor-parallel-size", "1", \
     "--gpu-memory-utilization", "0.9"]