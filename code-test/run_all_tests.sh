#!/bin/bash

# 运行所有测试项目的扫描
# 用法: ./run_all_tests.sh <SONAR_TOKEN>

set -e

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 检查参数
if [ -z "$1" ]; then
    echo -e "${RED}错误: 请提供 SonarQube Token${NC}"
    echo "用法: $0 <SONAR_TOKEN>"
    exit 1
fi

SONAR_TOKEN=$1
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
SCAN_SCRIPT="${SCRIPT_DIR}/../code-scan/scan.sh"

# 检查扫描脚本是否存在
if [ ! -f "${SCAN_SCRIPT}" ]; then
    echo -e "${RED}错误: 找不到扫描脚本 ${SCAN_SCRIPT}${NC}"
    exit 1
fi

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}ScanGuard 多语言测试${NC}"
echo -e "${BLUE}========================================${NC}"
echo ""

# 测试项目列表
PROJECTS=(
    "python-demo:Python 测试项目"
    "java-demo:Java 测试项目"
    "javascript-demo:JavaScript 测试项目"
    "go-demo:Go 测试项目"
    "mixed-demo:混合语言测试项目"
)

SUCCESS_COUNT=0
FAIL_COUNT=0
TOTAL_COUNT=${#PROJECTS[@]}

# 遍历测试项目
for PROJECT_INFO in "${PROJECTS[@]}"; do
    IFS=':' read -r PROJECT_NAME PROJECT_DESC <<< "$PROJECT_INFO"
    PROJECT_PATH="${SCRIPT_DIR}/${PROJECT_NAME}"
    
    echo -e "${YELLOW}========================================${NC}"
    echo -e "${YELLOW}测试项目: ${PROJECT_DESC}${NC}"
    echo -e "${YELLOW}路径: ${PROJECT_PATH}${NC}"
    echo -e "${YELLOW}========================================${NC}"
    echo ""
    
    # 检查项目目录是否存在
    if [ ! -d "${PROJECT_PATH}" ]; then
        echo -e "${RED}✗ 项目目录不存在: ${PROJECT_PATH}${NC}"
        ((FAIL_COUNT++))
        echo ""
        continue
    fi
    
    # 检查配置文件
    if [ ! -f "${PROJECT_PATH}/sonar-rules.conf" ]; then
        echo -e "${YELLOW}⚠ 未找到配置文件，使用默认配置${NC}"
    else
        echo -e "${GREEN}✓ 找到配置文件${NC}"
    fi
    
    # 运行扫描
    echo -e "${BLUE}开始扫描...${NC}"
    echo ""
    
    # 生成报告文件名（带时间戳）
    TIMESTAMP=$(date +%Y%m%d_%H%M%S)
    REPORT_FILE="code-scan-report-${PROJECT_NAME}-${TIMESTAMP}.md"
    
    if cd "${SCRIPT_DIR}/../code-scan" && ./scan.sh "${SONAR_TOKEN}" "${PROJECT_NAME}" "${REPORT_FILE}" "" "${PROJECT_PATH}"; then
        echo ""
        echo -e "${GREEN}✓ ${PROJECT_DESC} 扫描完成${NC}"
        if [ -f "reports/${REPORT_FILE}" ]; then
            echo -e "${GREEN}  报告已生成: reports/${REPORT_FILE}${NC}"
        fi
        ((SUCCESS_COUNT++))
    else
        echo ""
        echo -e "${RED}✗ ${PROJECT_DESC} 扫描失败${NC}"
        ((FAIL_COUNT++))
    fi
    
    echo ""
    echo -e "${BLUE}----------------------------------------${NC}"
    echo ""
    sleep 2
done

# 显示总结
echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}测试总结${NC}"
echo -e "${BLUE}========================================${NC}"
echo -e "总计: ${TOTAL_COUNT} 个项目"
echo -e "${GREEN}成功: ${SUCCESS_COUNT}${NC}"
echo -e "${RED}失败: ${FAIL_COUNT}${NC}"
echo ""

if [ ${FAIL_COUNT} -eq 0 ]; then
    echo -e "${GREEN}🎉 所有测试项目扫描成功！${NC}"
    exit 0
else
    echo -e "${YELLOW}⚠️  部分测试项目扫描失败，请查看上面的日志${NC}"
    exit 1
fi

