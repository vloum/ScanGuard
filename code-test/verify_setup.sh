#!/bin/bash

# ScanGuard 测试环境验证脚本
# 用于验证所有测试文件和配置是否正确

set -e

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}ScanGuard 测试环境验证${NC}"
echo -e "${BLUE}========================================${NC}"
echo ""

SUCCESS_COUNT=0
FAIL_COUNT=0

# 函数：检查文件
check_file() {
    local file=$1
    local desc=$2
    
    if [ -f "${file}" ]; then
        echo -e "${GREEN}✓${NC} ${desc}"
        ((SUCCESS_COUNT++))
        return 0
    else
        echo -e "${RED}✗${NC} ${desc} - 文件不存在: ${file}"
        ((FAIL_COUNT++))
        return 1
    fi
}

# 函数：检查目录
check_dir() {
    local dir=$1
    local desc=$2
    
    if [ -d "${dir}" ]; then
        echo -e "${GREEN}✓${NC} ${desc}"
        ((SUCCESS_COUNT++))
        return 0
    else
        echo -e "${RED}✗${NC} ${desc} - 目录不存在: ${dir}"
        ((FAIL_COUNT++))
        return 1
    fi
}

# 函数：语法检查
check_syntax() {
    local file=$1
    local cmd=$2
    local desc=$3
    
    if eval "${cmd}" > /dev/null 2>&1; then
        echo -e "${GREEN}✓${NC} ${desc}"
        ((SUCCESS_COUNT++))
        return 0
    else
        echo -e "${RED}✗${NC} ${desc} - 语法错误"
        ((FAIL_COUNT++))
        return 1
    fi
}

echo -e "${YELLOW}[1/6] 检查项目结构...${NC}"
check_dir "${SCRIPT_DIR}/python-demo" "Python 测试项目目录"
check_dir "${SCRIPT_DIR}/java-demo" "Java 测试项目目录"
check_dir "${SCRIPT_DIR}/javascript-demo" "JavaScript 测试项目目录"
check_dir "${SCRIPT_DIR}/go-demo" "Go 测试项目目录"
check_dir "${SCRIPT_DIR}/mixed-demo" "混合语言测试项目目录"
echo ""

echo -e "${YELLOW}[2/6] 检查测试代码文件...${NC}"
check_file "${SCRIPT_DIR}/python-demo/app.py" "Python 测试代码"
check_file "${SCRIPT_DIR}/java-demo/UserService.java" "Java 测试代码"
check_file "${SCRIPT_DIR}/javascript-demo/app.js" "JavaScript 测试代码"
check_file "${SCRIPT_DIR}/go-demo/main.go" "Go 测试代码"
check_file "${SCRIPT_DIR}/mixed-demo/app.py" "混合项目 Python 代码"
check_file "${SCRIPT_DIR}/mixed-demo/utils.js" "混合项目 JavaScript 代码"
echo ""

echo -e "${YELLOW}[3/6] 检查配置文件...${NC}"
check_file "${SCRIPT_DIR}/python-demo/sonar-rules.conf" "Python 配置文件"
check_file "${SCRIPT_DIR}/python-demo/exclusions.txt" "Python 排除文件"
check_file "${SCRIPT_DIR}/java-demo/sonar-rules.conf" "Java 配置文件"
check_file "${SCRIPT_DIR}/java-demo/exclusions.txt" "Java 排除文件"
check_file "${SCRIPT_DIR}/javascript-demo/sonar-rules.conf" "JavaScript 配置文件"
check_file "${SCRIPT_DIR}/javascript-demo/exclusions.txt" "JavaScript 排除文件"
check_file "${SCRIPT_DIR}/go-demo/sonar-rules.conf" "Go 配置文件"
check_file "${SCRIPT_DIR}/go-demo/exclusions.txt" "Go 排除文件"
check_file "${SCRIPT_DIR}/mixed-demo/sonar-rules.conf" "混合项目配置文件"
check_file "${SCRIPT_DIR}/mixed-demo/exclusions.txt" "混合项目排除文件"
echo ""

echo -e "${YELLOW}[4/6] 检查测试脚本和文档...${NC}"
check_file "${SCRIPT_DIR}/run_all_tests.sh" "批量测试脚本"
check_file "${SCRIPT_DIR}/README.md" "测试项目说明文档"
check_file "${SCRIPT_DIR}/TEST_GUIDE.md" "测试执行指南"
check_file "${SCRIPT_DIR}/../code-scan/scan.sh" "代码扫描脚本"
echo ""

echo -e "${YELLOW}[5/6] 检查代码语法...${NC}"
check_syntax "${SCRIPT_DIR}/python-demo/app.py" "python3 -m py_compile ${SCRIPT_DIR}/python-demo/app.py" "Python 代码语法"
check_syntax "${SCRIPT_DIR}/javascript-demo/app.js" "node -c ${SCRIPT_DIR}/javascript-demo/app.js" "JavaScript 代码语法"
check_syntax "${SCRIPT_DIR}/run_all_tests.sh" "bash -n ${SCRIPT_DIR}/run_all_tests.sh" "测试脚本语法"
check_syntax "${SCRIPT_DIR}/../code-scan/scan.sh" "bash -n ${SCRIPT_DIR}/../code-scan/scan.sh" "扫描脚本语法"
echo ""

echo -e "${YELLOW}[6/6] 检查配置模板...${NC}"
check_file "${SCRIPT_DIR}/../configs/strict.conf" "严格模式配置"
check_file "${SCRIPT_DIR}/../configs/standard.conf" "标准模式配置"
check_file "${SCRIPT_DIR}/../configs/relaxed.conf" "宽松模式配置"
check_file "${SCRIPT_DIR}/../configs/python.conf" "Python 专用配置"
check_file "${SCRIPT_DIR}/../configs/java.conf" "Java 专用配置"
check_file "${SCRIPT_DIR}/../configs/javascript.conf" "JavaScript 专用配置"
echo ""

# 统计测试代码行数
echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}测试代码统计${NC}"
echo -e "${BLUE}========================================${NC}"

if command -v wc > /dev/null 2>&1; then
    PYTHON_LINES=$(wc -l "${SCRIPT_DIR}/python-demo/app.py" 2>/dev/null | awk '{print $1}')
    JAVA_LINES=$(wc -l "${SCRIPT_DIR}/java-demo/UserService.java" 2>/dev/null | awk '{print $1}')
    JS_LINES=$(wc -l "${SCRIPT_DIR}/javascript-demo/app.js" 2>/dev/null | awk '{print $1}')
    GO_LINES=$(wc -l "${SCRIPT_DIR}/go-demo/main.go" 2>/dev/null | awk '{print $1}')
    MIXED_PY_LINES=$(wc -l "${SCRIPT_DIR}/mixed-demo/app.py" 2>/dev/null | awk '{print $1}')
    MIXED_JS_LINES=$(wc -l "${SCRIPT_DIR}/mixed-demo/utils.js" 2>/dev/null | awk '{print $1}')
    
    TOTAL_LINES=$((PYTHON_LINES + JAVA_LINES + JS_LINES + GO_LINES + MIXED_PY_LINES + MIXED_JS_LINES))
    
    echo -e "Python Demo:      ${PYTHON_LINES} 行"
    echo -e "Java Demo:        ${JAVA_LINES} 行"
    echo -e "JavaScript Demo:  ${JS_LINES} 行"
    echo -e "Go Demo:          ${GO_LINES} 行"
    echo -e "Mixed Demo (Py):  ${MIXED_PY_LINES} 行"
    echo -e "Mixed Demo (JS):  ${MIXED_JS_LINES} 行"
    echo -e "${GREEN}总计:             ${TOTAL_LINES} 行${NC}"
    echo ""
fi

# 显示总结
echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}验证总结${NC}"
echo -e "${BLUE}========================================${NC}"
echo -e "检查项总数: $((SUCCESS_COUNT + FAIL_COUNT))"
echo -e "${GREEN}成功: ${SUCCESS_COUNT}${NC}"
echo -e "${RED}失败: ${FAIL_COUNT}${NC}"
echo ""

if [ ${FAIL_COUNT} -eq 0 ]; then
    echo -e "${GREEN}🎉 所有验证通过！测试环境已就绪。${NC}"
    echo ""
    echo -e "${YELLOW}下一步：${NC}"
    echo -e "1. 启动 SonarQube 服务："
    echo -e "   ${BLUE}cd ../code-scan && docker-compose up -d${NC}"
    echo ""
    echo -e "2. 访问 http://localhost:9000 生成 Token"
    echo ""
    echo -e "3. 运行测试："
    echo -e "   ${BLUE}cd ${SCRIPT_DIR}${NC}"
    echo -e "   ${BLUE}./run_all_tests.sh <YOUR_SONAR_TOKEN>${NC}"
    echo ""
    echo -e "详细说明请查看: ${BLUE}TEST_GUIDE.md${NC}"
    exit 0
else
    echo -e "${RED}⚠️  部分验证失败，请检查上面的错误信息${NC}"
    exit 1
fi

