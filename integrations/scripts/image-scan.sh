#!/bin/bash
# =================================================================
# ScanGuard 镜像扫描 - 远程执行脚本
# 用法: curl -sL <URL> | bash -s -- <IMAGE_NAME> [BLOCK_LEVEL] [WEBHOOK_KEY]
# =================================================================

set -e

IMAGE_NAME=$1
BLOCK_LEVEL=${2:-HIGH}
WEBHOOK_KEY=${3:-${WECHAT_KEY:-""}}

# 构建 Webhook URL（如果提供了 key）
if [ -n "$WEBHOOK_KEY" ]; then
    WEBHOOK_URL="https://qyapi.weixin.qq.com/cgi-bin/webhook/send?key=${WEBHOOK_KEY}"
else
    WEBHOOK_URL=${WECHAT_WEBHOOK:-""}
fi

TRIVY_IMAGE="aquasec/trivy:latest"
PYTHON_IMAGE="python:3-alpine"
REPORT_DIR="security-reports"
JSON_REPORT="${REPORT_DIR}/scan-result.json"

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}=========================================${NC}"
echo -e "${BLUE}   🛡️  ScanGuard 镜像安全扫描${NC}"
echo -e "${BLUE}=========================================${NC}"

if [ -z "$IMAGE_NAME" ]; then
    echo -e "${RED}[错误] 请提供镜像名称${NC}"
    echo "用法: curl -sL <URL> | bash -s -- <image_name> [block_level] [webhook_key]"
    exit 1
fi

echo -e "${YELLOW}[INFO] 目标镜像: ${IMAGE_NAME}${NC}"
echo -e "${YELLOW}[INFO] 阻断级别: ${BLOCK_LEVEL}${NC}"
if [ -n "$WEBHOOK_URL" ]; then
    echo -e "${YELLOW}[INFO] 告警通知: 已启用${NC}"
fi

# 创建报告目录
mkdir -p ${REPORT_DIR}

# 执行扫描
echo -e "${YELLOW}[SCAN] 开始扫描镜像...${NC}"
docker run --rm \
    -v /var/run/docker.sock:/var/run/docker.sock \
    -v $(pwd)/${REPORT_DIR}:/reports \
    ${TRIVY_IMAGE} image \
    --format json \
    --output /reports/scan-result.json \
    --no-progress \
    ${IMAGE_NAME}

echo -e "${YELLOW}[SCAN] 执行安全检查...${NC}"
EXIT_CODE_OPT=""
SEVERITY_OPT=""
if [ "$BLOCK_LEVEL" != "NONE" ]; then 
    EXIT_CODE_OPT="--exit-code 1"
    SEVERITY_OPT="--severity ${BLOCK_LEVEL}"
fi

docker run --rm \
    -v /var/run/docker.sock:/var/run/docker.sock \
    ${TRIVY_IMAGE} image \
    ${EXIT_CODE_OPT} \
    ${SEVERITY_OPT} \
    --scanners vuln \
    --no-progress \
    ${IMAGE_NAME}

SCAN_RESULT=$?

# 生成报告（如果配置了 webhook）
if [ -f "$JSON_REPORT" ] && [ -n "$WEBHOOK_URL" ]; then
    echo -e "${YELLOW}[REPORT] 正在生成报告...${NC}"
    
    # 下载报告生成脚本
    REPORT_SCRIPT="/tmp/generate_report.py"
    if ! curl -sL https://cnb.cool/fagougou/ScanGuard/-/git/raw/main/image-scan/generate_report.py -o ${REPORT_SCRIPT}; then
        echo -e "${RED}错误: 无法下载报告生成脚本${NC}"
        exit 1
    fi
    # 验证下载的文件是否有效
    if [ ! -s "${REPORT_SCRIPT}" ] || ! head -1 "${REPORT_SCRIPT}" | grep -q "python\|import\|#"; then
        echo -e "${RED}错误: 下载的 Python 脚本无效${NC}"
        rm -f ${REPORT_SCRIPT}
        exit 1
    fi
    
    # 使用 Docker 生成报告
    docker run --rm \
        -v $(pwd)/${REPORT_DIR}:/reports \
        -v ${REPORT_SCRIPT}:/generate_report.py \
        ${PYTHON_IMAGE} \
        python3 /generate_report.py "/reports/scan-result.json" "$IMAGE_NAME" "$WEBHOOK_URL"
fi

# 结果处理
echo -e "\n${BLUE}=========================================${NC}"
if [ $SCAN_RESULT -eq 0 ]; then
    echo -e "${GREEN}✅ 安全检查通过！${NC}"
    exit 0
else
    echo -e "${RED}❌ 安全检查失败！${NC}"
    exit 1
fi

