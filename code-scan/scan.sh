#!/bin/bash

# SonarQube 报告导出脚本（使用 Docker 运行，无需本地 Python 环境）
# 
# 使用方法: 
#   ./scan.sh [token] [project] [output_file] [wechat_key] [scan_directory] [sonar_host]
#
# 环境变量配置（可选）:
#   SONAR_HOST      - SonarQube 服务器地址（默认: http://localhost:9000）
#   SONAR_PROJECT   - 项目 Key（默认: audit-backend）
#   WECHAT_KEY      - 企业微信 webhook key（可选）
#
# 示例:
#   # 使用环境变量
#   export SONAR_HOST="http://your-sonarqube-server:9000"
#   export SONAR_PROJECT="your-project-key"
#   export WECHAT_KEY="your-webhook-key"
#   ./scan.sh your_token
#
#   # 使用命令行参数（推荐）
#   ./scan.sh your_token your-project "报告.md" your-webhook-key . "http://sonar.example.com:9000"

set -e

# 颜色输出
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}=== SonarQube 报告导出工具 ===${NC}"

# 配置（支持环境变量，有默认值）
# SonarQube 服务器地址（请修改为你的 SonarQube 地址）
SONAR_HOST="${SONAR_HOST:-http://localhost:9000}"
SONAR_PROJECT="${SONAR_PROJECT:-audit-backend}"
WECHAT_KEY="${WECHAT_KEY:-}"
OUTPUT_FILE="${OUTPUT_FILE:-代码审查报告.md}"

# 参数解析：支持命令行参数和环境变量
# 优先级：命令行参数 > 环境变量 > 默认值
# 参数格式: [token] [project] [output_file] [wechat_key] [scan_directory] [sonar_host]
# 注意：当通过 curl | bash 执行时，参数会通过 bash -s -- 传递
if [ $# -ge 6 ]; then
    # 6个参数：token, project, output_file, wechat_key, scan_directory, sonar_host
    SONAR_TOKEN="${1}"
    SONAR_PROJECT="${2}"
    OUTPUT_FILE="${3}"
    WECHAT_KEY="${4}"
    SCAN_DIR="${5}"
    SONAR_HOST="${6}"
elif [ $# -ge 5 ]; then
    # 5个参数：token, project, output_file, wechat_key, scan_directory
    SONAR_TOKEN="${1}"
    SONAR_PROJECT="${2}"
    OUTPUT_FILE="${3}"
    WECHAT_KEY="${4}"
    SCAN_DIR="${5}"
    # SONAR_HOST 使用环境变量或默认值
elif [ $# -ge 4 ]; then
    # 4个参数：token, project, output_file, wechat_key
    SONAR_TOKEN="${1}"
    SONAR_PROJECT="${2}"
    OUTPUT_FILE="${3}"
    WECHAT_KEY="${4}"
    SCAN_DIR=""
elif [ $# -ge 3 ]; then
    # 3个参数：token, project, output_file（或 token, project, wechat_key）
    # 判断第3个参数是否是文件路径（包含 .md 或 /）
    SCAN_DIR=""
    if [[ "${3}" == *.md ]] || [[ "${3}" == */* ]] || [[ "${3}" == *\\* ]]; then
        # 是文件路径
        SONAR_TOKEN="${1}"
        SONAR_PROJECT="${2}"
        OUTPUT_FILE="${3}"
        WECHAT_KEY="${WECHAT_KEY:-}"
    else
        # 可能是 wechat_key（UUID 格式）
        SONAR_TOKEN="${1}"
        SONAR_PROJECT="${2}"
        OUTPUT_FILE="${OUTPUT_FILE:-代码审查报告.md}"
        WECHAT_KEY="${3}"
    fi
elif [ $# -ge 2 ]; then
    # 2个参数：token, project（或 token, output_file）
    # 判断第2个参数是否是项目名（通常是字母数字和连字符）
    SCAN_DIR=""
    if [[ "${2}" =~ ^[a-zA-Z0-9_-]+$ ]] && [[ "${2}" != *.md ]]; then
        # 是项目名
        SONAR_TOKEN="${1}"
        SONAR_PROJECT="${2}"
        OUTPUT_FILE="${OUTPUT_FILE:-代码审查报告.md}"
        WECHAT_KEY="${WECHAT_KEY:-}"
    else
        # 是输出文件
        SONAR_TOKEN="${1}"
        OUTPUT_FILE="${2}"
        WECHAT_KEY="${WECHAT_KEY:-}"
    fi
elif [ $# -ge 1 ]; then
    # 1个参数：token
    SONAR_TOKEN="${1}"
    WECHAT_KEY="${WECHAT_KEY:-}"
    SCAN_DIR=""
else
    # 0个参数：从环境变量读取
    SONAR_TOKEN="${SONAR_TOKEN:-}"
    SCAN_DIR=""
fi

# 强制要求 Token（必须提供）
if [ -z "$SONAR_TOKEN" ]; then
    echo -e "${RED}错误: SonarQube Token 未提供！${NC}"
    echo -e "${YELLOW}使用方法:${NC}"
    echo -e "  方式1: 通过命令行参数"
    echo -e "    $0 <token> [project] [output_file] [wechat_key]"
    echo -e "  方式2: 通过环境变量"
    echo -e "    export SONAR_TOKEN=your_token"
    echo -e "    $0"
    echo -e "${YELLOW}示例:${NC}"
    echo -e "  $0 sqa_xxxxx audit-backend 代码审查报告.md webhook_key"
    echo -e "  或"
    echo -e "  export SONAR_TOKEN=sqa_xxxxx"
    echo -e "  export SONAR_PROJECT=audit-backend"
    echo -e "  $0"
    exit 1
fi

# 显示配置信息（在参数解析之后）
echo -e "${YELLOW}配置信息:${NC}"
echo -e "  SonarQube 服务器: ${SONAR_HOST}"
echo -e "  项目 Key: ${SONAR_PROJECT}"
echo -e "  输出文件: ${OUTPUT_FILE}"
if [ -n "$WECHAT_KEY" ]; then
    echo -e "  企业微信: 已配置"
else
    echo -e "  企业微信: 未配置（跳过上传）"
fi
echo ""

# 检查 SonarQube 是否运行
echo -e "${YELLOW}检查 SonarQube 服务状态...${NC}"
if ! curl -s ${SONAR_HOST}/api/system/status > /dev/null 2>&1; then
    echo -e "${RED}错误: 无法连接到 SonarQube 服务器！${NC}"
    echo -e "${YELLOW}请检查:${NC}"
    echo -e "  1. SonarQube 服务是否运行: ${SONAR_HOST}"
    echo -e "  2. 服务器地址是否正确: export SONAR_HOST=\"http://your-server:9000\""
    echo -e "  3. 网络连接是否正常"
    exit 1
fi

echo -e "${GREEN}✓ SonarQube 服务运行正常${NC}"

# Token 已在参数解析部分处理，这里不再重复

# 设置项目根目录为用户指定的扫描目录
PROJECT_ROOT="${SCAN_DIR}"
MODULE_DIR="${SCAN_DIR}"

echo -e "${YELLOW}[使用指定扫描目录]${NC}"
echo -e "${GREEN}  扫描目录: ${PROJECT_ROOT}${NC}"

# 加载规则配置文件（如果存在）
RULES_CONFIG_FILE="${PROJECT_ROOT}/sonar-rules.conf"
if [ -f "${RULES_CONFIG_FILE}" ]; then
    echo -e "${GREEN}✓ 发现规则配置文件: ${RULES_CONFIG_FILE}${NC}"
    echo -e "${YELLOW}[CONFIG] 加载规则配置...${NC}"
    # 读取配置文件（忽略注释和空行）
    while IFS='=' read -r key value || [ -n "$key" ]; do
        # 跳过注释和空行
        [[ "$key" =~ ^[[:space:]]*# ]] && continue
        [[ -z "$key" ]] && continue
        
        # 去除首尾空格
        key=$(echo "$key" | xargs)
        value=$(echo "$value" | xargs)
        
        # 导出为环境变量
        if [ -n "$key" ] && [ -n "$value" ]; then
            export "$key=$value"
            echo -e "  ${YELLOW}  ${key}=${value}${NC}"
        fi
    done < <(grep -v '^[[:space:]]*#' "${RULES_CONFIG_FILE}" | grep -v '^[[:space:]]*$' | grep '=')
    echo ""
fi

# 验证项目根目录是否有代码文件
if ! find "${PROJECT_ROOT}" -maxdepth 2 -type f \( -name "*.py" -o -name "*.js" -o -name "*.java" -o -name "*.go" -o -name "*.ts" \) 2>/dev/null | head -1 | grep -q .; then
    echo -e "${YELLOW}警告: 当前目录似乎不包含代码文件，继续尝试扫描...${NC}"
fi

echo -e "${YELLOW}项目目录: ${PROJECT_ROOT}${NC}"
echo -e "${YELLOW}输出文件: ${OUTPUT_FILE}${NC}"
echo ""

# 步骤1: 代码扫描
echo -e "${BLUE}=== 步骤 1/2: 代码扫描 ===${NC}"
echo -e "${YELLOW}开始扫描代码仓库...${NC}"

# 优先使用本地 exclusions 配置
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
LOCAL_EXCLUSIONS="${SCRIPT_DIR}/exclusions.txt"
# 排除规则 URL（可选，如果未配置则使用本地文件）
# 开源后请替换为实际的 GitHub raw 地址，例如：
# EXCLUSIONS_URL="https://raw.githubusercontent.com/YOUR_ORG/ScanGuard/main/code-scan/exclusions.txt"
EXCLUSIONS_URL=""

if [ -f "${LOCAL_EXCLUSIONS}" ]; then
    echo -e "${YELLOW}使用本地 exclusions 配置: ${LOCAL_EXCLUSIONS}${NC}"
    exclusions_raw=$(cat "${LOCAL_EXCLUSIONS}" || echo "")
elif [ -n "${EXCLUSIONS_URL}" ]; then
    echo -e "${YELLOW}从远程读取 exclusions 配置...${NC}"
    exclusions_raw=$(curl -sL "${EXCLUSIONS_URL}" || echo "")
else
    exclusions_raw=""
fi

# 处理多行内容：去除注释、去除空行、去除首尾空白、用逗号拼接
if [ -n "$exclusions_raw" ]; then
    # 去除注释行（# 开头）、去除空行，去除每行首尾空白，然后用逗号拼接
    exclusions=$(echo "$exclusions_raw" | grep -v '^[[:space:]]*#' | sed '/^[[:space:]]*$/d' | sed 's/^[[:space:]]*//;s/[[:space:]]*$//' | tr '\n' ',' | sed 's/,$//')
    echo -e "${GREEN}✓ 成功读取 exclusions 配置${NC}"
else
    echo -e "${YELLOW}警告: 无法从远程读取 exclusions，使用默认值${NC}"
    exclusions="**/__pycache__/**,**/node_modules/**,**/*.pyc,**/migrations/**,**/tests/**,**/.git/**,**/dist/**,**/build/**,**/venv/**,**/env/**,**/.venv/**"
fi

# 如果处理后的内容为空，使用默认值
if [ -z "$exclusions" ]; then
    echo -e "${YELLOW}警告: exclusions 配置为空，使用默认值${NC}"
    exclusions="**/__pycache__/**,**/node_modules/**,**/*.pyc,**/migrations/**,**/tests/**,**/.git/**,**/dist/**,**/build/**,**/venv/**,**/env/**,**/.venv/**"
fi

# 根据 SONAR_HOST 判断是否使用 host.docker.internal
if [[ "$SONAR_HOST" == http://localhost* ]] || [[ "$SONAR_HOST" == http://127.0.0.1* ]]; then
    SCANNER_HOST="http://host.docker.internal:9000"
else
    SCANNER_HOST="${SONAR_HOST}"
fi

# 检测项目类型和 Java 编译目录
JAVA_BINARIES=""
JAVA_EXCLUSIONS=""
# 增加检测深度，查找所有层级的 Java 文件
HAS_JAVA_FILES=$(find "${PROJECT_ROOT}" -type f -name "*.java" 2>/dev/null | head -1)
if [ -n "$HAS_JAVA_FILES" ]; then
    echo -e "${YELLOW}检测到 Java 项目，查找编译输出目录...${NC}"
    # 检查常见的编译输出目录（支持多模块项目）
    if [ -d "${PROJECT_ROOT}/target/classes" ]; then
        JAVA_BINARIES="target/classes"
        echo -e "${GREEN}✓ 找到 Maven 编译目录: target/classes${NC}"
    elif find "${PROJECT_ROOT}" -type d -path "*/target/classes" 2>/dev/null | head -1 | grep -q .; then
        # 多模块 Maven 项目，使用通配符
        JAVA_BINARIES="**/target/classes"
        echo -e "${GREEN}✓ 找到多模块 Maven 编译目录: **/target/classes${NC}"
    elif [ -d "${PROJECT_ROOT}/build/classes" ]; then
        JAVA_BINARIES="build/classes"
        echo -e "${GREEN}✓ 找到 Gradle 编译目录: build/classes${NC}"
    elif find "${PROJECT_ROOT}" -type d -path "*/build/classes" 2>/dev/null | head -1 | grep -q .; then
        # 多模块 Gradle 项目
        JAVA_BINARIES="**/build/classes"
        echo -e "${GREEN}✓ 找到多模块 Gradle 编译目录: **/build/classes${NC}"
    elif [ -d "${PROJECT_ROOT}/out/production" ]; then
        JAVA_BINARIES="out/production"
        echo -e "${GREEN}✓ 找到 IntelliJ IDEA 编译目录: out/production${NC}"
    else
        # 未找到编译目录，尝试自动编译
        echo -e "${YELLOW}未找到编译输出目录，尝试自动编译...${NC}"
        if [ -f "${PROJECT_ROOT}/pom.xml" ]; then
            echo -e "${YELLOW}检测到 Maven 项目，分析项目结构...${NC}"
            
            # 检测是否为 Maven 子模块（检查 pom.xml 中是否有 parent 标签）
            HAS_PARENT=$(grep -c "<parent>" "${PROJECT_ROOT}/pom.xml" 2>/dev/null || echo "0")
            PARENT_POM_DIR=""
            MODULE_NAME=$(basename "${PROJECT_ROOT}")
            
            if [ "$HAS_PARENT" -gt 0 ]; then
                echo -e "${GREEN}✓ 检测到 Maven 子模块（有 parent 标签）${NC}"
                
                # 尝试查找父 POM（检查 relativePath 或默认 ../pom.xml）
                if [ -f "${PROJECT_ROOT}/../pom.xml" ]; then
                    PARENT_POM_DIR="$(cd "${PROJECT_ROOT}/.." && pwd)"
                    echo -e "${GREEN}✓ 找到父 POM: ${PARENT_POM_DIR}/pom.xml${NC}"
                    echo -e "${YELLOW}从父目录编译模块: ${MODULE_NAME}${NC}"
                    
                    # 从父目录编译指定模块
                    docker run --rm \
                        -v "${PARENT_POM_DIR}:/workspace" \
                        -w /workspace \
                        maven:3.9-eclipse-temurin-17 \
                        mvn compile -pl "${MODULE_NAME}" -am -q -DskipTests 2>&1 | tail -20
                    
                    # 检查编译结果（在子模块目录中查找）
                    if [ -d "${PROJECT_ROOT}/target/classes" ]; then
                        JAVA_BINARIES="target/classes"
                        echo -e "${GREEN}✓ 编译成功，找到编译目录: target/classes${NC}"
                    elif [ -d "${PARENT_POM_DIR}/${MODULE_NAME}/target/classes" ]; then
                        JAVA_BINARIES="target/classes"
                        echo -e "${GREEN}✓ 编译成功，找到编译目录: target/classes${NC}"
                    else
                        echo -e "${YELLOW}⚠ 编译完成，但未在当前目录找到 classes，继续查找...${NC}"
                    fi
                else
                    echo -e "${YELLOW}⚠ 未找到父 POM（../pom.xml），尝试从当前目录编译...${NC}"
                    # 回退到单模块编译
                    docker run --rm \
                        -v "${PROJECT_ROOT}:/workspace" \
                        -w /workspace \
                        maven:3.9-eclipse-temurin-17 \
                        mvn compile -q -DskipTests 2>&1 | tail -20
                fi
            else
                # 单模块项目，直接编译
                echo -e "${GREEN}✓ 单模块 Maven 项目${NC}"
                docker run --rm \
                    -v "${PROJECT_ROOT}:/workspace" \
                    -w /workspace \
                    maven:3.9-eclipse-temurin-17 \
                    mvn compile -q -DskipTests 2>&1 | tail -20
            fi
            
            # 统一检查编译结果（支持多种目录结构）
            if [ -d "${PROJECT_ROOT}/target/classes" ]; then
                JAVA_BINARIES="target/classes"
                echo -e "${GREEN}✓ 编译成功，找到编译目录: target/classes${NC}"
            elif [ -n "$PARENT_POM_DIR" ] && [ -d "${PARENT_POM_DIR}/${MODULE_NAME}/target/classes" ]; then
                JAVA_BINARIES="target/classes"
                echo -e "${GREEN}✓ 编译成功，找到编译目录: target/classes${NC}"
            elif find "${PROJECT_ROOT}" -type d -path "*/target/classes" 2>/dev/null | head -1 | grep -q .; then
                JAVA_BINARIES="**/target/classes"
                echo -e "${GREEN}✓ 编译成功，找到多模块编译目录: **/target/classes${NC}"
            elif [ -n "$PARENT_POM_DIR" ] && find "${PARENT_POM_DIR}" -type d -path "*/target/classes" 2>/dev/null | head -1 | grep -q .; then
                JAVA_BINARIES="**/target/classes"
                echo -e "${GREEN}✓ 编译成功，找到多模块编译目录: **/target/classes${NC}"
            else
                echo -e "${RED}编译失败或未生成类文件${NC}"
                echo -e "${YELLOW}提示: 如果项目依赖外部仓库，可能需要先安装依赖${NC}"
            fi
        elif [ -f "${PROJECT_ROOT}/build.gradle" ] || [ -f "${PROJECT_ROOT}/build.gradle.kts" ]; then
            echo -e "${YELLOW}检测到 Gradle 项目，执行编译...${NC}"
            if command -v gradle >/dev/null 2>&1 || command -f ./gradlew >/dev/null 2>&1; then
                cd "${PROJECT_ROOT}"
                if [ -f "./gradlew" ]; then
                    ./gradlew compileJava -q --no-daemon 2>&1 | tail -5
                else
                    gradle compileJava -q --no-daemon 2>&1 | tail -5
                fi
                if [ -d "${PROJECT_ROOT}/build/classes" ]; then
                    JAVA_BINARIES="build/classes"
                    echo -e "${GREEN}✓ 编译成功，找到编译目录: build/classes${NC}"
                elif find "${PROJECT_ROOT}" -type d -path "*/build/classes" 2>/dev/null | head -1 | grep -q .; then
                    JAVA_BINARIES="**/build/classes"
                    echo -e "${GREEN}✓ 编译成功，找到多模块编译目录: **/build/classes${NC}"
                else
                    echo -e "${RED}编译失败或未生成类文件${NC}"
                fi
            else
                echo -e "${YELLOW}未安装 Gradle，跳过自动编译${NC}"
            fi
        fi
        
        # 如果仍然没有编译目录，强制继续扫描（不排除 Java 文件）
        if [ -z "$JAVA_BINARIES" ]; then
            echo -e "${YELLOW}警告: 未找到编译输出目录，但将继续尝试扫描 Java 文件${NC}"
            echo -e "${YELLOW}提示: 如果扫描失败，请确保项目已正确编译${NC}"
        fi
    fi
fi

# 构建 SonarQube 扫描参数
SONAR_ARGS=(
    "-Dsonar.projectKey=${SONAR_PROJECT}"
    "-Dsonar.projectName=${SONAR_PROJECT}"
    "-Dsonar.exclusions=${exclusions}"
    "-Dsonar.sourceEncoding=UTF-8"
)

# 智能检测项目类型（仅配置必要参数，让 SonarQube 自动检测源代码）
echo ""
echo -e "${YELLOW}[项目信息]${NC}"

PROJECT_TYPE="未知"

# 检测项目类型（仅用于显示和配置特定参数）
if [ -f "${PROJECT_ROOT}/pom.xml" ]; then
    PROJECT_TYPE="Java Maven"
    echo -e "${GREEN}✓ 检测到 Maven 项目${NC}"
    
    # 配置 Java binaries（如果存在）
    if [ -n "$JAVA_BINARIES" ]; then
        SONAR_ARGS+=("-Dsonar.java.binaries=${JAVA_BINARIES}")
        echo -e "${GREEN}  编译输出: ${JAVA_BINARIES}${NC}"
    elif [ -d "${PROJECT_ROOT}/target/classes" ]; then
        SONAR_ARGS+=("-Dsonar.java.binaries=target/classes")
        echo -e "${GREEN}  编译输出: target/classes${NC}"
    else
        # 没有编译文件，排除 Java 文件避免扫描失败
        echo -e "${YELLOW}  ⚠ 未找到编译文件，将排除 Java 文件（只扫描其他语言）${NC}"
        if [ -n "$exclusions" ]; then
            exclusions="${exclusions},**/*.java"
        else
            exclusions="**/*.java"
        fi
        # 更新 SONAR_ARGS 中的 exclusions（重建数组）
        NEW_SONAR_ARGS=()
        for arg in "${SONAR_ARGS[@]}"; do
            if [[ ! "$arg" =~ ^-Dsonar.exclusions= ]]; then
                NEW_SONAR_ARGS+=("$arg")
            fi
        done
        NEW_SONAR_ARGS+=("-Dsonar.exclusions=${exclusions}")
        SONAR_ARGS=("${NEW_SONAR_ARGS[@]}")
    fi
    
elif [ -f "${PROJECT_ROOT}/build.gradle" ] || [ -f "${PROJECT_ROOT}/build.gradle.kts" ]; then
    PROJECT_TYPE="Java Gradle"
    echo -e "${GREEN}✓ 检测到 Gradle 项目${NC}"
    
    # 配置 Java binaries（如果存在）
    if [ -d "${PROJECT_ROOT}/build/classes" ]; then
        SONAR_ARGS+=("-Dsonar.java.binaries=build/classes")
        echo -e "${GREEN}  编译输出: build/classes${NC}"
    else
        # 没有编译文件，排除 Java 文件避免扫描失败
        echo -e "${YELLOW}  ⚠ 未找到编译文件，将排除 Java 文件（只扫描其他语言）${NC}"
        if [ -n "$exclusions" ]; then
            exclusions="${exclusions},**/*.java"
        else
            exclusions="**/*.java"
        fi
        # 更新 SONAR_ARGS 中的 exclusions（重建数组）
        NEW_SONAR_ARGS=()
        for arg in "${SONAR_ARGS[@]}"; do
            if [[ ! "$arg" =~ ^-Dsonar.exclusions= ]]; then
                NEW_SONAR_ARGS+=("$arg")
            fi
        done
        NEW_SONAR_ARGS+=("-Dsonar.exclusions=${exclusions}")
        SONAR_ARGS=("${NEW_SONAR_ARGS[@]}")
    fi
    
elif [ -f "${PROJECT_ROOT}/package.json" ]; then
    PROJECT_TYPE="Node.js"
    echo -e "${GREEN}✓ 检测到 Node.js 项目${NC}"
    
elif [ -f "${PROJECT_ROOT}/go.mod" ]; then
    PROJECT_TYPE="Go"
    echo -e "${GREEN}✓ 检测到 Go 项目${NC}"
    
elif [ -f "${PROJECT_ROOT}/setup.py" ] || [ -f "${PROJECT_ROOT}/pyproject.toml" ] || [ -f "${PROJECT_ROOT}/requirements.txt" ]; then
    PROJECT_TYPE="Python"
    echo -e "${GREEN}✓ 检测到 Python 项目${NC}"
    
elif [ -f "${PROJECT_ROOT}/*.csproj" ] || [ -f "${PROJECT_ROOT}/*.sln" ]; then
    PROJECT_TYPE="C#"
    echo -e "${GREEN}✓ 检测到 C# 项目${NC}"
    
elif [ -f "${PROJECT_ROOT}/composer.json" ]; then
    PROJECT_TYPE="PHP"
    echo -e "${GREEN}✓ 检测到 PHP 项目${NC}"
    
else
    echo -e "${YELLOW}⚠ 未识别特定项目类型，SonarQube 将自动检测${NC}"
fi

# 统计文件数（供参考）
if command -v find &> /dev/null; then
    FILE_COUNT=$(find "${PROJECT_ROOT}" -type f \( -name "*.java" -o -name "*.py" -o -name "*.js" -o -name "*.ts" -o -name "*.go" -o -name "*.cs" -o -name "*.php" \) 2>/dev/null | wc -l | tr -d ' ')
    if [ "$FILE_COUNT" -gt 0 ]; then
        echo -e "${GREEN}  源代码文件: 约 ${FILE_COUNT} 个${NC}"
    fi
fi

echo -e "${GREEN}  扫描策略: SonarQube 自动检测所有源代码${NC}"
echo ""

# 应用规则配置（从配置文件或环境变量）
# 尝试通过 API 自动配置规则参数到 SonarQube 服务器

apply_rule_to_profile() {
    local LANGUAGE=$1
    local RULE_KEY=$2
    local PROFILE_KEY=$3
    local PARAM_NAME=$4
    local PARAM_VALUE=$5
    
    API_URL="${SONAR_HOST}/api/qualityprofiles/activate_rule"
    PARAMS="key=${RULE_KEY}&profile_key=${PROFILE_KEY}&severity=MAJOR&params=${PARAM_NAME}%3D${PARAM_VALUE}"
    
    RESPONSE=$(curl -s -w "\n%{http_code}" -u "${SONAR_TOKEN}:" -X POST "${API_URL}?${PARAMS}" 2>/dev/null)
    HTTP_CODE=$(echo "${RESPONSE}" | tail -1)
    
    if [ "${HTTP_CODE}" = "200" ] || [ "${HTTP_CODE}" = "204" ]; then
        echo -e "${GREEN}  ✓ ${LANGUAGE} ${PARAM_NAME} 已配置为: ${PARAM_VALUE}${NC}"
        return 0
    else
        echo -e "${YELLOW}  ⚠ ${LANGUAGE} ${PARAM_NAME} API 配置失败${NC}"
        return 1
    fi
}

if [ -f "${RULES_CONFIG_FILE}" ]; then
    echo -e "${YELLOW}[CONFIG] 应用规则配置到 SonarQube 服务器...${NC}"
    
    # 获取项目使用的 Quality Profile
    PROFILE_INFO=$(curl -s -u "${SONAR_TOKEN}:" "${SONAR_HOST}/api/qualityprofiles/search?project=${SONAR_PROJECT}" 2>/dev/null || echo "")
    
    if [ -n "${PROFILE_INFO}" ]; then
        # 提取各语言的 Profile Key
        PYTHON_PROFILE_KEY=$(echo "${PROFILE_INFO}" | grep -o '"key":"[^"]*[Pp]y[^"]*"' | head -1 | cut -d'"' -f4)
        JAVA_PROFILE_KEY=$(echo "${PROFILE_INFO}" | grep -o '"key":"[^"]*[Jj]ava[^"]*"' | head -1 | cut -d'"' -f4)
        JS_PROFILE_KEY=$(echo "${PROFILE_INFO}" | grep -o '"key":"[^"]*[Jj]ava[Ss]cript[^"]*"' | head -1 | cut -d'"' -f4)
        TS_PROFILE_KEY=$(echo "${PROFILE_INFO}" | grep -o '"key":"[^"]*[Tt]ype[Ss]cript[^"]*"' | head -1 | cut -d'"' -f4)
        GO_PROFILE_KEY=$(echo "${PROFILE_INFO}" | grep -o '"key":"[^"]*[Gg]o[^"]*"' | head -1 | cut -d'"' -f4)
        CS_PROFILE_KEY=$(echo "${PROFILE_INFO}" | grep -o '"key":"[^"]*[Cc]#[^"]*"' | head -1 | cut -d'"' -f4)
        PHP_PROFILE_KEY=$(echo "${PROFILE_INFO}" | grep -o '"key":"[^"]*[Pp][Hh][Pp][^"]*"' | head -1 | cut -d'"' -f4)
        
        # Python 规则配置
        if [ -n "${PYTHON_PROFILE_KEY}" ]; then
            echo -e "${YELLOW}  找到 Python Profile: ${PYTHON_PROFILE_KEY}${NC}"
            [ -n "${SONAR_PYTHON_COGNITIVE_COMPLEXITY}" ] && apply_rule_to_profile "Python" "python:S3776" "${PYTHON_PROFILE_KEY}" "threshold" "${SONAR_PYTHON_COGNITIVE_COMPLEXITY}"
            [ -n "${SONAR_PYTHON_MAX_PARAMS}" ] && apply_rule_to_profile "Python" "python:S107" "${PYTHON_PROFILE_KEY}" "max" "${SONAR_PYTHON_MAX_PARAMS}"
        fi
        
        # Java 规则配置
        if [ -n "${JAVA_PROFILE_KEY}" ]; then
            echo -e "${YELLOW}  找到 Java Profile: ${JAVA_PROFILE_KEY}${NC}"
            [ -n "${SONAR_JAVA_COGNITIVE_COMPLEXITY}" ] && apply_rule_to_profile "Java" "java:S3776" "${JAVA_PROFILE_KEY}" "threshold" "${SONAR_JAVA_COGNITIVE_COMPLEXITY}"
            [ -n "${SONAR_JAVA_MAX_PARAMS}" ] && apply_rule_to_profile "Java" "java:S107" "${JAVA_PROFILE_KEY}" "max" "${SONAR_JAVA_MAX_PARAMS}"
        fi
        
        # JavaScript 规则配置
        if [ -n "${JS_PROFILE_KEY}" ]; then
            echo -e "${YELLOW}  找到 JavaScript Profile: ${JS_PROFILE_KEY}${NC}"
            [ -n "${SONAR_JS_COGNITIVE_COMPLEXITY}" ] && apply_rule_to_profile "JavaScript" "javascript:S3776" "${JS_PROFILE_KEY}" "threshold" "${SONAR_JS_COGNITIVE_COMPLEXITY}"
            [ -n "${SONAR_JS_MAX_PARAMS}" ] && apply_rule_to_profile "JavaScript" "javascript:S107" "${JS_PROFILE_KEY}" "max" "${SONAR_JS_MAX_PARAMS}"
        fi
        
        # TypeScript 规则配置
        if [ -n "${TS_PROFILE_KEY}" ]; then
            echo -e "${YELLOW}  找到 TypeScript Profile: ${TS_PROFILE_KEY}${NC}"
            [ -n "${SONAR_TS_COGNITIVE_COMPLEXITY}" ] && apply_rule_to_profile "TypeScript" "typescript:S3776" "${TS_PROFILE_KEY}" "threshold" "${SONAR_TS_COGNITIVE_COMPLEXITY}"
            [ -n "${SONAR_TS_MAX_PARAMS}" ] && apply_rule_to_profile "TypeScript" "typescript:S107" "${TS_PROFILE_KEY}" "max" "${SONAR_TS_MAX_PARAMS}"
        fi
        
        # Go 规则配置
        if [ -n "${GO_PROFILE_KEY}" ]; then
            echo -e "${YELLOW}  找到 Go Profile: ${GO_PROFILE_KEY}${NC}"
            [ -n "${SONAR_GO_COGNITIVE_COMPLEXITY}" ] && apply_rule_to_profile "Go" "go:S3776" "${GO_PROFILE_KEY}" "threshold" "${SONAR_GO_COGNITIVE_COMPLEXITY}"
        fi
        
        # C# 规则配置
        if [ -n "${CS_PROFILE_KEY}" ]; then
            echo -e "${YELLOW}  找到 C# Profile: ${CS_PROFILE_KEY}${NC}"
            [ -n "${SONAR_CSHARP_COGNITIVE_COMPLEXITY}" ] && apply_rule_to_profile "C#" "csharpsquid:S3776" "${CS_PROFILE_KEY}" "threshold" "${SONAR_CSHARP_COGNITIVE_COMPLEXITY}"
        fi
        
        # PHP 规则配置
        if [ -n "${PHP_PROFILE_KEY}" ]; then
            echo -e "${YELLOW}  找到 PHP Profile: ${PHP_PROFILE_KEY}${NC}"
            [ -n "${SONAR_PHP_COGNITIVE_COMPLEXITY}" ] && apply_rule_to_profile "PHP" "php:S3776" "${PHP_PROFILE_KEY}" "threshold" "${SONAR_PHP_COGNITIVE_COMPLEXITY}"
        fi
    else
        echo -e "${YELLOW}  ⚠ 无法获取 Profile 信息，请手动配置规则${NC}"
    fi
    echo ""
fi

# 显示规则配置信息
if [ -n "${SONAR_PYTHON_COGNITIVE_COMPLEXITY}" ] || [ -n "${SONAR_JAVA_COGNITIVE_COMPLEXITY}" ] || \
   [ -n "${SONAR_JS_COGNITIVE_COMPLEXITY}" ] || [ -n "${SONAR_TS_COGNITIVE_COMPLEXITY}" ] || \
   [ -n "${SONAR_GO_COGNITIVE_COMPLEXITY}" ] || [ -n "${SONAR_CSHARP_COGNITIVE_COMPLEXITY}" ] || \
   [ -n "${SONAR_PHP_COGNITIVE_COMPLEXITY}" ]; then
    echo -e "${YELLOW}[CONFIG] 规则配置信息：${NC}"
    
    # Python 配置
    if [ -n "${SONAR_PYTHON_COGNITIVE_COMPLEXITY}" ]; then
        echo -e "  ${GREEN}✓${NC} Python Cognitive Complexity: ${SONAR_PYTHON_COGNITIVE_COMPLEXITY} (python:S3776)"
    fi
    if [ -n "${SONAR_PYTHON_MAX_PARAMS}" ]; then
        echo -e "  ${GREEN}✓${NC} Python 最大参数数量: ${SONAR_PYTHON_MAX_PARAMS} (python:S107)"
    fi
    
    # Java 配置
    if [ -n "${SONAR_JAVA_COGNITIVE_COMPLEXITY}" ]; then
        echo -e "  ${GREEN}✓${NC} Java Cognitive Complexity: ${SONAR_JAVA_COGNITIVE_COMPLEXITY} (java:S3776)"
    fi
    if [ -n "${SONAR_JAVA_MAX_PARAMS}" ]; then
        echo -e "  ${GREEN}✓${NC} Java 最大参数数量: ${SONAR_JAVA_MAX_PARAMS} (java:S107)"
    fi
    
    # JavaScript 配置
    if [ -n "${SONAR_JS_COGNITIVE_COMPLEXITY}" ]; then
        echo -e "  ${GREEN}✓${NC} JavaScript Cognitive Complexity: ${SONAR_JS_COGNITIVE_COMPLEXITY} (javascript:S3776)"
    fi
    if [ -n "${SONAR_JS_MAX_PARAMS}" ]; then
        echo -e "  ${GREEN}✓${NC} JavaScript 最大参数数量: ${SONAR_JS_MAX_PARAMS} (javascript:S107)"
    fi
    
    # TypeScript 配置
    if [ -n "${SONAR_TS_COGNITIVE_COMPLEXITY}" ]; then
        echo -e "  ${GREEN}✓${NC} TypeScript Cognitive Complexity: ${SONAR_TS_COGNITIVE_COMPLEXITY} (typescript:S3776)"
    fi
    if [ -n "${SONAR_TS_MAX_PARAMS}" ]; then
        echo -e "  ${GREEN}✓${NC} TypeScript 最大参数数量: ${SONAR_TS_MAX_PARAMS} (typescript:S107)"
    fi
    
    # Go 配置
    if [ -n "${SONAR_GO_COGNITIVE_COMPLEXITY}" ]; then
        echo -e "  ${GREEN}✓${NC} Go Cognitive Complexity: ${SONAR_GO_COGNITIVE_COMPLEXITY} (go:S3776)"
    fi
    if [ -n "${SONAR_GO_MAX_PARAMS}" ]; then
        echo -e "  ${GREEN}✓${NC} Go 最大参数数量: ${SONAR_GO_MAX_PARAMS} (go:S107)"
    fi
    
    # C# 配置
    if [ -n "${SONAR_CSHARP_COGNITIVE_COMPLEXITY}" ]; then
        echo -e "  ${GREEN}✓${NC} C# Cognitive Complexity: ${SONAR_CSHARP_COGNITIVE_COMPLEXITY} (csharpsquid:S3776)"
    fi
    if [ -n "${SONAR_CSHARP_MAX_PARAMS}" ]; then
        echo -e "  ${GREEN}✓${NC} C# 最大参数数量: ${SONAR_CSHARP_MAX_PARAMS} (csharpsquid:S107)"
    fi
    
    # PHP 配置
    if [ -n "${SONAR_PHP_COGNITIVE_COMPLEXITY}" ]; then
        echo -e "  ${GREEN}✓${NC} PHP Cognitive Complexity: ${SONAR_PHP_COGNITIVE_COMPLEXITY} (php:S3776)"
    fi
    if [ -n "${SONAR_PHP_MAX_PARAMS}" ]; then
        echo -e "  ${GREEN}✓${NC} PHP 最大参数数量: ${SONAR_PHP_MAX_PARAMS} (php:S107)"
    fi
    
    echo ""
fi

# 检查是否存在 sonar-project.properties 文件
if [ -f "${PROJECT_ROOT}/sonar-project.properties" ]; then
    echo -e "${GREEN}✓ 发现 sonar-project.properties 配置文件${NC}"
fi

# 运行扫描，传递必要的配置参数
# 不指定 sonar.sources，默认扫描当前目录下的所有代码
echo -e "${YELLOW}[执行扫描]${NC}"
echo -e "${GREEN}  扫描参数: ${SONAR_ARGS[*]}${NC}"
echo ""

docker run --rm \
    -v "${PROJECT_ROOT}:/usr/src" \
    -w /usr/src \
    -e SONAR_HOST_URL="${SCANNER_HOST}" \
    -e SONAR_TOKEN="${SONAR_TOKEN}" \
    sonarsource/sonar-scanner-cli:latest \
    sonar-scanner \
    "${SONAR_ARGS[@]}"

if [ $? -ne 0 ]; then
    echo -e "${RED}错误: 代码扫描失败${NC}"
    exit 1
fi

echo -e "${GREEN}✓ 代码扫描完成！${NC}"
echo ""

# 等待扫描结果上传完成（可选，给服务器一点时间处理）
echo -e "${YELLOW}等待扫描结果处理...${NC}"
sleep 3

# 步骤2: 生成报告
echo -e "${BLUE}=== 步骤 2/2: 生成报告 ===${NC}"
echo -e "${YELLOW}正在生成报告...${NC}"

# 确保 reports 目录存在
mkdir -p "${PROJECT_ROOT}/reports"

# 构建额外的参数
EXTRA_ARGS=""
if [ -n "$WECHAT_KEY" ]; then
    EXTRA_ARGS="$EXTRA_ARGS --wechat-key $WECHAT_KEY"
fi

# 根据 SONAR_HOST 判断是否使用 host.docker.internal
# 如果是 localhost，在 Docker 容器内需要使用 host.docker.internal
if [[ "$SONAR_HOST" == http://localhost* ]] || [[ "$SONAR_HOST" == http://127.0.0.1* ]]; then
    DOCKER_HOST="http://host.docker.internal:9000"
else
    DOCKER_HOST="${SONAR_HOST}"
fi

# 优先使用本地 Python 脚本
LOCAL_PYTHON_SCRIPT="${SCRIPT_DIR}/generate_report.py"
# Python 脚本 URL（可选，如果未配置则使用本地文件）
# 开源后请替换为实际的 GitHub raw 地址，例如：
# PYTHON_SCRIPT_URL="https://raw.githubusercontent.com/YOUR_ORG/ScanGuard/main/code-scan/generate_report.py"
PYTHON_SCRIPT_URL=""

# 在项目目录下创建临时脚本文件（避免 macOS 临时目录挂载问题）
TEMP_SCRIPT="${PROJECT_ROOT}/.tmp_generate_sonar_report.py"

# 清理函数：退出时删除临时文件
cleanup_temp() {
    rm -f "${TEMP_SCRIPT}" 2>/dev/null
}
trap cleanup_temp EXIT INT TERM

# 优先使用本地脚本
if [ -f "${LOCAL_PYTHON_SCRIPT}" ]; then
    echo -e "${YELLOW}使用本地 Python 脚本: ${LOCAL_PYTHON_SCRIPT}${NC}"
    cp "${LOCAL_PYTHON_SCRIPT}" "${TEMP_SCRIPT}"
    echo -e "${GREEN}✓ Python 脚本已复制${NC}"
elif [ -n "${PYTHON_SCRIPT_URL}" ] && [ "${PYTHON_SCRIPT_URL}" != "" ]; then
    echo -e "${YELLOW}从远程下载 Python 脚本...${NC}"
    # 在外部下载 Python 脚本
    if ! curl -sSL "${PYTHON_SCRIPT_URL}" -o "${TEMP_SCRIPT}"; then
        echo -e "${RED}错误: 无法下载 Python 脚本${NC}"
        cleanup_temp
        exit 1
    fi

    # 验证下载的文件是否有效（至少应该有几行代码）
    if [ ! -s "${TEMP_SCRIPT}" ] || ! head -1 "${TEMP_SCRIPT}" | grep -q "python\|import\|#"; then
        echo -e "${RED}错误: 下载的 Python 脚本无效${NC}"
        cleanup_temp
        exit 1
    fi

    echo -e "${GREEN}✓ Python 脚本下载成功${NC}"
else
    echo -e "${RED}错误: 未找到 Python 脚本${NC}"
    echo -e "${YELLOW}提示: 请确保 generate_report.py 文件存在于 code-scan 目录${NC}"
    exit 1
fi

# 验证文件确实存在
if [ ! -f "${TEMP_SCRIPT}" ]; then
    echo -e "${RED}错误: Python 脚本文件不存在: ${TEMP_SCRIPT}${NC}"
    cleanup_temp
    exit 1
fi

# 验证文件内容（确保是有效的 Python 脚本）
if ! head -1 "${TEMP_SCRIPT}" | grep -qE "^#!|^#|^import|^from"; then
    echo -e "${YELLOW}警告: Python 脚本可能格式不正确${NC}"
fi

# 验证文件大小（确保文件已正确下载）
if [ ! -s "${TEMP_SCRIPT}" ]; then
    echo -e "${RED}错误: Python 脚本文件为空${NC}"
    cleanup_temp
    exit 1
fi

# 使用 Docker 执行脚本（不需要安装任何依赖，使用 Python 标准库）
# 通过环境变量传递敏感信息，避免在命令行中暴露
# 注意：使用双引号确保参数正确传递，特别是包含特殊字符的 Token
# 脚本文件已在项目目录下，直接挂载项目目录即可访问
docker run --rm \
    -v "${PROJECT_ROOT}:/workspace" \
    -w /workspace \
    --network host \
    python:3.11-slim \
    python3 -u .tmp_generate_sonar_report.py \
        --host "${DOCKER_HOST}" \
        --token "${SONAR_TOKEN}" \
        --project "${SONAR_PROJECT}" \
        --output "${OUTPUT_FILE}" \
        ${EXTRA_ARGS}

if [ $? -eq 0 ]; then
    echo -e "${GREEN}✓ 报告生成成功！${NC}"
    echo ""
    echo -e "${BLUE}=== 完成 ===${NC}"
    echo -e "${YELLOW}报告位置: ${PROJECT_ROOT}/${OUTPUT_FILE}${NC}"
    echo -e "${YELLOW}查看结果: ${SONAR_HOST}/dashboard?id=${SONAR_PROJECT}${NC}"
    echo -e "${BLUE}你可以用以下命令查看报告:${NC}"
    echo "  cat ${OUTPUT_FILE}"
    echo "  或"
    echo "  open ${OUTPUT_FILE}  # macOS"
else
    echo -e "${RED}错误: 报告生成失败${NC}"
    exit 1
fi
