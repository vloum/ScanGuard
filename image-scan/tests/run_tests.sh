#!/bin/bash
# 运行镜像扫描模块的单元测试

set -e

# 获取脚本所在目录
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
cd "$SCRIPT_DIR"

echo "🧪 运行镜像扫描模块单元测试..."
echo ""

# 运行测试
python3 -m unittest discover -s . -p "test_*.py" -v

echo ""
echo "✅ 测试完成！"

