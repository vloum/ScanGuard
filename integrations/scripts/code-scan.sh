#!/bin/bash
# =================================================================
# ScanGuard 代码扫描 - 远程执行脚本
# 用法: curl -sL <URL> | bash -s -- <TOKEN> <PROJECT> [OUTPUT] [WECHAT_KEY] [SCAN_DIR] [SONAR_HOST]
# =================================================================

set -e

SONAR_TOKEN=$1
SONAR_PROJECT=$2
OUTPUT_FILE=${3:-""}
WECHAT_KEY=${4:-""}
SCAN_DIR=${5:-"."}
SONAR_HOST=${6:-${SONAR_HOST:-"http://localhost:9000"}}
SCANNER_IMAGE="sonarsource/sonar-scanner-cli:latest"

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}=========================================${NC}"
echo -e "${BLUE}   🔍 ScanGuard 代码质量扫描${NC}"
echo -e "${BLUE}=========================================${NC}"

if [ -z "$SONAR_TOKEN" ] || [ -z "$SONAR_PROJECT" ]; then
    echo -e "${RED}[错误] 请提供 SonarQube Token 和项目名称${NC}"
    echo "用法: curl -sL <URL> | bash -s -- <token> <project> [output] [wechat_key] [scan_dir] [sonar_host]"
    exit 1
fi

echo -e "${YELLOW}[INFO] SonarQube 服务器: ${SONAR_HOST}${NC}"
echo -e "${YELLOW}[INFO] 项目 Key: ${SONAR_PROJECT}${NC}"
echo -e "${YELLOW}[INFO] 扫描目录: ${SCAN_DIR}${NC}"

# 确保扫描目录存在
if [ ! -d "$SCAN_DIR" ]; then
    echo -e "${RED}[错误] 扫描目录不存在: ${SCAN_DIR}${NC}"
    exit 1
fi

# 下载 exclusions 配置（如果项目中没有）
if [ ! -f "${SCAN_DIR}/exclusions.txt" ]; then
    echo -e "${YELLOW}[INFO] 下载默认排除规则...${NC}"
    curl -sL https://cnb.cool/fagougou/ScanGuard/-/git/raw/main/code-scan/exclusions.txt -o "${SCAN_DIR}/exclusions.txt" || true
fi

# 读取 exclusions
EXCLUSIONS=""
if [ -f "${SCAN_DIR}/exclusions.txt" ]; then
    EXCLUSIONS=$(grep -v '^[[:space:]]*#' "${SCAN_DIR}/exclusions.txt" | sed '/^[[:space:]]*$/d' | tr '\n' ',' | sed 's/,$//')
fi

# 执行扫描
echo -e "${YELLOW}[SCAN] 开始代码扫描...${NC}"
docker run --rm \
    -v "$(cd ${SCAN_DIR} && pwd):/usr/src" \
    -w /usr/src \
    -e SONAR_HOST_URL="${SONAR_HOST}" \
    -e SONAR_TOKEN="${SONAR_TOKEN}" \
    ${SCANNER_IMAGE} \
    sonar-scanner \
    -Dsonar.projectKey="${SONAR_PROJECT}" \
    -Dsonar.projectName="${SONAR_PROJECT}" \
    -Dsonar.exclusions="${EXCLUSIONS}" \
    -Dsonar.sourceEncoding=UTF-8

SCAN_RESULT=$?

# 生成报告（如果配置了 webhook）
if [ $SCAN_RESULT -eq 0 ] && [ -n "$WECHAT_KEY" ]; then
    echo -e "${YELLOW}[REPORT] 正在生成报告...${NC}"
    
    # 下载报告生成脚本
    REPORT_SCRIPT="/tmp/generate_report.py"
    if ! curl -sL https://cnb.cool/fagougou/ScanGuard/-/git/raw/main/code-scan/generate_report.py -o ${REPORT_SCRIPT}; then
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
        -v "$(cd ${SCAN_DIR} && pwd):/workspace" \
        -v ${REPORT_SCRIPT}:/generate_report.py \
        -e SONAR_HOST="${SONAR_HOST}" \
        -e SONAR_TOKEN="${SONAR_TOKEN}" \
        python:3-alpine \
        python3 /generate_report.py \
            --host "${SONAR_HOST}" \
            --token "${SONAR_TOKEN}" \
            --project "${SONAR_PROJECT}" \
            --wechat-key "${WECHAT_KEY}" \
            --output "${OUTPUT_FILE:-代码审查报告.md}"
fi

# 结果处理
echo -e "\n${BLUE}=========================================${NC}"
if [ $SCAN_RESULT -eq 0 ]; then
    echo -e "${GREEN}✅ 代码扫描完成！${NC}"
    echo -e "${GREEN}查看结果: ${SONAR_HOST}/dashboard?id=${SONAR_PROJECT}${NC}"
    exit 0
else
    echo -e "${RED}❌ 代码扫描失败！${NC}"
    exit 1
fi

