# vLLM LLM Service 部署指南

## 目录结构

```
models/
├── base-model/                 # Qwen3-4B-RPG-Roleplay-V2 基础模型
│   ├── config.json
│   ├── tokenizer.json
│   ├── model-*.safetensors
│   └── ...
├── qwen3-kongzi-lora/         # 孔子LoRA适配器
│   ├── adapter_config.json
│   ├── adapter_model.safetensors
│   └── ...
└── qwen3-libai-lora/          # 李白LoRA适配器
    ├── adapter_config.json
    ├── adapter_model.safetensors
    └── ...
```

## 模型准备步骤

### 1. 下载基础模型
```bash
cd multiLORA
./download_models.sh
# 或者
python download_qwen3_modelscope.py
```

### 2. 复制模型到部署目录
```bash
# 创建models目录
mkdir -p sages-app/sages-app/docker/models

# 复制基础模型
cp -r /path/to/Qwen3-4B-RPG-Roleplay-V2 sages-app/sages-app/docker/models/base-model

# 复制LoRA适配器
cp -r multiLORA/qwen3-kongzi-lora sages-app/sages-app/docker/models/
cp -r multiLORA/qwen3-libai-lora sages-app/sages-app/docker/models/
```

### 3. 构建Docker镜像
```bash
cd sages-app/sages-app/docker
docker build -f llm-service.Dockerfile -t sages-llm-service .
```

### 4. 启动vLLM服务
```bash
# GPU模式（推荐）
docker run --gpus all -p 8002:8002 \
  -v $(pwd)/models:/app/models \
  sages-llm-service

# CPU模式（仅用于测试，性能较差）
docker run -p 8002:8002 \
  -v $(pwd)/models:/app/models \
  sages-llm-service
```

## 环境变量配置

在backend/.env中确保以下配置：

```env
SAGES_LLM_BASE_URL=http://localhost:8002/v1
SAGES_LLM_MODEL_NAME=base-model
SAGES_LLM_API_KEY=not-needed
```

## API测试

启动后可以通过以下命令测试：

```bash
# 测试模型列表
curl http://localhost:8002/v1/models

# 测试非流式对话
curl -X POST http://localhost:8002/v1/chat/completions \
  -H "Content-Type: application/json" \
  -d '{
    "model": "kongzi",
    "messages": [
      {"role": "system", "content": "你是孔子，中国古代伟大的思想家和教育家。"},
      {"role": "user", "content": "你好，能介绍一下你自己吗？"}
    ],
    "stream": false
  }'

# 测试流式对话
curl -X POST http://localhost:8002/v1/chat/completions \
  -H "Content-Type: application/json" \
  -d '{
    "model": "libai",
    "messages": [
      {"role": "system", "content": "你是李白，唐代伟大的浪漫主义诗人。"},
      {"role": "user", "content": "写一首关于月亮的诗。"}
    ],
    "stream": true
  }'
```

## 故障排除

1. **CUDA内存不足**: 调整`--gpu-memory-utilization`参数或使用更小的模型
2. **模型加载失败**: 确保模型文件完整且路径正确
3. **LoRA适配器未生效**: 检查adapter_config.json中的base_model_name是否匹配
4. **端口冲突**: 修改端口号并更新backend配置