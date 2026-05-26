#!/usr/bin/env python3
"""
RAG 数据导入脚本 - 专门处理合并后的 jsonl 文件（云端Qdrant版本）
将 multiLORA 目录中的 kongzi_all_datasets_merged.jsonl 和 libai_all_datasets_merged.jsonl 
转换为 RAG 格式并导入到云端 Qdrant 向量数据库
"""

import asyncio
import json
import sys
from pathlib import Path

# 添加项目根目录到 Python 路径
project_root = Path(__file__).parent.parent.parent.parent
sys.path.insert(0, str(project_root))

# 设置环境变量文件为云端配置
import os
os.environ['SAGES_QDRANT_URL'] = 'https://4ca5078b-0343-4cb8-a642-8d8561e9575c.sa-east-1-0.aws.cloud.qdrant.io:6333'
os.environ['SAGES_QDRANT_API_KEY'] = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJhY2Nlc3MiOiJtIiwic3ViamVjdCI6ImFwaS1rZXk6NGFmNWM3MGUtYzUzNi00YTcxLWIwZjctMDg4OGE4MjJkOTgxIn0.-Ogw_jbKH9Xxe8Ea2ms-pLszcJvbgayxG-bdIIIrOjs'

from backend.rag.indexer import build_index


def convert_merged_to_rag_format(input_file: str, output_dir: str, character: str):
    """
    将合并后的对话数据转换为 RAG 格式
    
    Args:
        input_file: 输入的合并数据文件路径
        output_dir: 输出目录路径
        character: 人物标识 (confucius 或 libai)
    """
    output_dir = Path(output_dir)
    output_dir.mkdir(parents=True, exist_ok=True)
    
    rag_records = []
    
    with open(input_file, 'r', encoding='utf-8') as f:
        for line_num, line in enumerate(f, 1):
            line = line.strip()
            if not line:
                continue
                
            try:
                data = json.loads(line)
                
                # 根据文件类型提取 assistant 的回复
                if 'messages' in data:
                    # 孔子数据格式
                    messages = data['messages']
                elif 'conversations' in data:
                    # 李白数据格式  
                    messages = data['conversations']
                else:
                    print(f"警告: 第 {line_num} 行数据格式不支持")
                    continue
                
                # 找到 assistant 的回复
                assistant_content = None
                for msg in messages:
                    if msg.get('role') == 'assistant':
                        assistant_content = msg.get('content')
                        break
                
                if not assistant_content:
                    continue
                
                # 创建 RAG 记录
                rag_record = {
                    "text": assistant_content,
                    "source_type": "dialogue",
                    "source_work": "",  # 可以根据内容进一步分类
                    "topic": [],        # 可以根据内容提取主题
                    "emotion": ""       # 可以根据内容判断情感
                }
                
                rag_records.append(rag_record)
                
            except json.JSONDecodeError as e:
                print(f"警告: 第 {line_num} 行 JSON 解析错误: {e}")
                continue
            except Exception as e:
                print(f"警告: 第 {line_num} 行处理错误: {e}")
                continue
    
    # 写入 RAG 格式的 jsonl 文件
    output_file = output_dir / f"{character}_rag_data.jsonl"
    with open(output_file, 'w', encoding='utf-8') as f:
        for record in rag_records:
            f.write(json.dumps(record, ensure_ascii=False) + '\n')
    
    print(f"已转换 {len(rag_records)} 条记录到 {output_file}")
    return str(output_dir)


async def main():
    """主函数"""
    # 创建临时目录用于存放转换后的数据
    temp_dir = Path("temp_rag_data")
    temp_dir.mkdir(exist_ok=True)
    
    try:
        # 处理孔子数据
        print("正在处理孔子数据...")
        kongzi_input = "e:/新建文件夹/Celebrity/multiLORA/kongzi_all_datasets_merged.jsonl"
        kongzi_output_dir = convert_merged_to_rag_format(
            kongzi_input, 
            str(temp_dir / "confucius"), 
            "confucius"
        )
        
        print("正在导入孔子 RAG 数据...")
        await build_index(
            data_dir=kongzi_output_dir,
            character="confucius",
            batch_size=32
        )
        print("孔子 RAG 数据导入成功！")
        
        # 处理李白数据  
        print("正在处理李白数据...")
        libai_input = "e:/新建文件夹/Celebrity/multiLORA/libai_all_datasets_merged.jsonl"
        libai_output_dir = convert_merged_to_rag_format(
            libai_input,
            str(temp_dir / "libai"),
            "libai"
        )
        
        print("正在导入李白 RAG 数据...")
        await build_index(
            data_dir=libai_output_dir,
            character="libai", 
            batch_size=32
        )
        print("李白 RAG 数据导入成功！")
        
    except Exception as e:
        print(f"数据导入失败: {e}")
        import traceback
        traceback.print_exc()
    finally:
        # 清理临时目录
        import shutil
        if temp_dir.exists():
            shutil.rmtree(temp_dir)
        print("临时文件已清理")


if __name__ == "__main__":
    asyncio.run(main())