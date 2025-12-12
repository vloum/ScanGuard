#!/bin/bash
# =================================================================
# 🛡️ 团队通用容器安全扫描脚本 v4.0 (全环境兼容版)
# 用法: ./scan.sh <IMAGE_NAME> [BLOCK_LEVEL] [WEBHOOK_KEY]
#       或: WEBHOOK_KEY=<key> ./scan.sh <IMAGE_NAME> [BLOCK_LEVEL]
#       或: WECHAT_WEBHOOK=<full_url> ./scan.sh <IMAGE_NAME> [BLOCK_LEVEL]
# 特性: 
#   1. 智能 Docker/Local 双模式扫描
#   2. 企业微信 Webhook 告警 (Markdown 格式)
#   3. 环境自适应: 宿主机无 Python 时自动使用 Docker 容器发送通知
#   4. 零依赖: Python 脚本改用原生 urllib，无需 pip install
# 参数说明:
#   IMAGE_NAME: 要扫描的镜像名称（必需）
#   BLOCK_LEVEL: 阻断级别 (CRITICAL|HIGH|MEDIUM|LOW|NONE)，默认 HIGH
#   WEBHOOK_KEY: 企业微信 webhook key（可选，也可通过 WECHAT_KEY 环境变量设置）
#   或使用 WECHAT_WEBHOOK 环境变量传入完整的 webhook URL
# =================================================================

IMAGE_NAME=$1
BLOCK_LEVEL=${2:-HIGH}
WEBHOOK_KEY=${3:-${WECHAT_KEY:-""}}

# 构建 Webhook URL（如果提供了 key）
if [ -n "$WEBHOOK_KEY" ]; then
    WEBHOOK_URL="https://qyapi.weixin.qq.com/cgi-bin/webhook/send?key=${WEBHOOK_KEY}"
else
    # 也支持直接传入完整的 webhook URL（向后兼容）
    WEBHOOK_URL=${WECHAT_WEBHOOK:-""}
fi

TRIVY_IMAGE="aquasec/trivy:latest"
PYTHON_IMAGE="python:3-alpine" # 用于生成报告的轻量级镜像
REPORT_DIR="security-reports"
JSON_REPORT="${REPORT_DIR}/scan-result.json"

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}=========================================${NC}"
echo -e "${BLUE}   🛡️  团队安全扫描启动 (v4.0)${NC}"
echo -e "${BLUE}=========================================${NC}"

if [ -z "$IMAGE_NAME" ]; then
    echo -e "${RED}[错误] 请提供镜像名称${NC}"
    echo "用法: $0 <image_name> [block_level] [webhook_key]"
    echo "     或: WECHAT_KEY=<key> $0 <image_name> [block_level]"
    echo "     或: WECHAT_WEBHOOK=<url> $0 <image_name> [block_level]"
    exit 1
fi

# 参数检查
if [[ "$IMAGE_NAME" == -* ]]; then
    echo -e "${RED}[错误] 镜像名称不应以 '-' 开头: ${IMAGE_NAME}${NC}"
    echo -e "${YELLOW}提示: 本地执行请勿加 '-s --'${NC}"
    exit 1
fi

echo -e "${YELLOW}[INFO] 目标镜像: ${IMAGE_NAME}${NC}"
echo -e "${YELLOW}[INFO] 阻断级别: ${BLOCK_LEVEL}${NC}"
if [ -n "$WEBHOOK_URL" ]; then
    echo -e "${YELLOW}[INFO] 告警通知: 已启用${NC}"
else
    echo -e "${YELLOW}[INFO] 告警通知: 未配置（跳过上传）${NC}"
fi

# 创建报告目录
mkdir -p ${REPORT_DIR}
chmod 777 ${REPORT_DIR}

# --- 1. 执行扫描 ---

scan_with_docker() {
    echo -e "${YELLOW}[MODE] 检测到 Docker，使用容器化方式扫描...${NC}"
    # 尝试拉取 (后台静默)
    docker pull ${TRIVY_IMAGE} > /dev/null 2>&1 &

    echo -e "${YELLOW}[SCAN] 生成详细 JSON 报告...${NC}"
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
        
    return $?
}

scan_with_binary() {
    echo -e "${YELLOW}[MODE] 本地模式扫描...${NC}"
    if ! command -v trivy &> /dev/null; then
        echo -e "${YELLOW}[INIT] 安装 Trivy...${NC}"
        curl -sfL https://raw.githubusercontent.com/aquasecurity/trivy/main/contrib/install.sh | sh -s -- -b .
        export PATH=$PATH:.
    fi

    trivy image --format json --output ${JSON_REPORT} ${IMAGE_NAME}

    EXIT_CODE_OPT=""
    SEVERITY_OPT=""
    if [ "$BLOCK_LEVEL" != "NONE" ]; then 
        EXIT_CODE_OPT="--exit-code 1"
        SEVERITY_OPT="--severity ${BLOCK_LEVEL}"
    fi
    trivy image ${EXIT_CODE_OPT} ${SEVERITY_OPT} --scanners vuln --no-progress ${IMAGE_NAME}
    return $?
}

# 执行扫描
if command -v docker &> /dev/null; then
    scan_with_docker
    SCAN_RESULT=$?
else
    scan_with_binary
    SCAN_RESULT=$?
fi

# --- 2. 报告生成与推送 (环境自适应) ---

if [ -f "$JSON_REPORT" ]; then
    echo -e "${YELLOW}[REPORT] 正在生成报告...${NC}"
    
    # 获取脚本目录
    SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
    LOCAL_PYTHON_SCRIPT="${SCRIPT_DIR}/generate_report.py"
    
    # 确保报告目录存在
    mkdir -p ${REPORT_DIR}
    
    # 策略 1: 尝试使用本地 Python 脚本
    if [ -f "${LOCAL_PYTHON_SCRIPT}" ]; then
        echo -e "${YELLOW}[MODE] 使用本地报告生成脚本...${NC}"
        
        # 策略 1.1: 尝试宿主机 Python
        if command -v python3 &> /dev/null; then
            if [ -n "$WEBHOOK_URL" ]; then
                python3 "${LOCAL_PYTHON_SCRIPT}" "$JSON_REPORT" "$IMAGE_NAME" "$WEBHOOK_URL"
            else
                python3 "${LOCAL_PYTHON_SCRIPT}" "$JSON_REPORT" "$IMAGE_NAME"
            fi
        
        # 策略 1.2: 宿主机无 Python，使用 Docker (Python 容器)
        elif command -v docker &> /dev/null; then
            echo -e "${YELLOW}[MODE] 本地无 Python，使用 Docker 容器生成报告...${NC}"
            ABS_REPORT_DIR=$(pwd)/${REPORT_DIR}
            ABS_SCRIPT_DIR=$(cd "${SCRIPT_DIR}" && pwd)
            
            if [ -n "$WEBHOOK_URL" ]; then
                docker run --rm \
                    -v "${ABS_REPORT_DIR}:/reports" \
                    -v "${ABS_SCRIPT_DIR}/generate_report.py:/generate_report.py" \
                    ${PYTHON_IMAGE} \
                    python3 /generate_report.py "/reports/scan-result.json" "$IMAGE_NAME" "$WEBHOOK_URL"
            else
                docker run --rm \
                    -v "${ABS_REPORT_DIR}:/reports" \
                    -v "${ABS_SCRIPT_DIR}/generate_report.py:/generate_report.py" \
                    ${PYTHON_IMAGE} \
                    python3 /generate_report.py "/reports/scan-result.json" "$IMAGE_NAME"
            fi
        else
            echo -e "${RED}[WARN] 无法生成报告：未找到 Python 环境且 Docker 不可用${NC}"
        fi
    else
        echo -e "${YELLOW}[WARN] 本地报告生成脚本不存在: ${LOCAL_PYTHON_SCRIPT}${NC}"
        echo -e "${YELLOW}[INFO] 仅生成 JSON 报告，跳过 Markdown 报告生成${NC}"
    fi
fi

# --- 3. 结果处理 ---

echo -e "\n${BLUE}=========================================${NC}"
if [ $SCAN_RESULT -eq 0 ]; then
    echo -e "${GREEN}✅ 安全检查通过！${NC}"
    exit 0
else
    echo -e "${RED}❌ 安全检查失败！${NC}"
    exit 1
fi
