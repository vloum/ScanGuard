# ScanGuard 使用示例

本文档提供各种实际场景的使用示例。

## 📂 基本用法

### 示例 1：扫描本地项目

```bash
cd /path/to/ScanGuard/code-scan

# 扫描您的 Python 项目
./scan.sh $SONAR_TOKEN my-python-app report.md "" /Users/you/projects/my-app

# 扫描您的 Java 项目
./scan.sh $SONAR_TOKEN my-java-app report.md "" /Users/you/projects/java-app

# 扫描您的前端项目
./scan.sh $SONAR_TOKEN my-react-app report.md "" /Users/you/projects/react-app
```

### 示例 2：扫描当前工作目录

```bash
cd /your-project
/path/to/ScanGuard/code-scan/scan.sh $SONAR_TOKEN project-name report.md "" .
```

### 示例 3：扫描子目录

```bash
# 只扫描 src 目录
./scan.sh $SONAR_TOKEN src-only report.md "" /project/src

# 只扫描 backend
./scan.sh $SONAR_TOKEN backend report.md "" /project/backend

# 只扫描 frontend
./scan.sh $SONAR_TOKEN frontend report.md "" /project/frontend
```

---

## 🔄 实际场景

### 场景 A：新接手的遗留项目

**问题**：接手了一个老项目，不清楚代码质量如何，也不确定是什么技术栈。

**解决方案**：

```bash
# 第一步：直接扫描（让 SonarQube 自动检测）
cd /path/to/ScanGuard/code-scan
./scan.sh $SONAR_TOKEN legacy-project initial-scan.md "" /path/to/legacy-project

# 第二步：查看报告
cat reports/legacy-project_*.md

# 第三步：根据报告了解项目
# - 有多少问题？
# - 使用了哪些语言？
# - 主要问题集中在哪里？

# 第四步：制定改进计划
# 基于报告结果，逐步修复问题
```

**预期结果**：
```
检测到的语言：
  - Python (120 个文件)
  - JavaScript (45 个文件)
  - HTML (30 个文件)

问题总数: 245
  - CRITICAL: 5    ← 优先修复！
  - MAJOR: 82      ← 逐步处理
  - MINOR: 158     ← 有时间再处理
```

### 场景 B：微服务架构

**问题**：项目由多个微服务组成，想分别扫描每个服务。

**解决方案**：

```bash
#!/bin/bash
# scan-all-services.sh

SERVICES=(
    "user-service"
    "order-service"
    "payment-service"
    "notification-service"
    "api-gateway"
)

for service in "${SERVICES[@]}"; do
    echo "扫描 ${service}..."
    ./scan.sh $SONAR_TOKEN "${service}" "" "" "/project/services/${service}"
    echo "---"
done

echo "✅ 所有服务扫描完成！"
```

**查看所有报告**：

```bash
ls -la reports/
# user-service_20241211_101030.md
# order-service_20241211_101245.md
# payment-service_20241211_101520.md
# ...
```

### 场景 C：代码审查前的预检

**问题**：提交 Pull Request 前，想先检查代码质量。

**解决方案**：

```bash
# 在提交前扫描更改
cd /your-project
git checkout feature/new-feature

# 扫描当前分支
/path/to/ScanGuard/code-scan/scan.sh $SONAR_TOKEN feature-check review.md "" .

# 查看报告
cat /path/to/ScanGuard/code-scan/reports/feature-check_*.md

# 如果发现严重问题，先修复再提交
# 如果没问题，继续提交流程
```

### 场景 D：定期质量检查

**问题**：想每周自动扫描项目，跟踪代码质量趋势。

**解决方案**：

创建定时任务（crontab）：

```bash
# 编辑 crontab
crontab -e

# 添加：每周一早上 8 点扫描
0 8 * * 1 /path/to/ScanGuard/code-scan/scan.sh $SONAR_TOKEN weekly-scan "" "" /path/to/project > /tmp/scan.log 2>&1
```

或使用脚本：

```bash
#!/bin/bash
# weekly-scan.sh

DATE=$(date +%Y%m%d)
PROJECT_PATH="/path/to/your/project"
REPORT_NAME="weekly-scan-${DATE}.md"

cd /path/to/ScanGuard/code-scan
./scan.sh $SONAR_TOKEN "weekly-${DATE}" "${REPORT_NAME}" "" "${PROJECT_PATH}"

# 发送通知（可选）
if [ $? -eq 0 ]; then
    echo "✅ 本周扫描完成！查看报告: reports/${REPORT_NAME}"
else
    echo "❌ 扫描失败，请检查日志"
fi
```

### 场景 E：多团队共享 ScanGuard

**问题**：多个团队使用同一个 ScanGuard 实例，需要各自的配置。

**解决方案**：

```bash
# 团队 A（Python 项目，严格模式）
cd /team-a-project
cp /path/to/ScanGuard/configs/strict.conf ./sonar-rules.conf
cp /path/to/ScanGuard/configs/exclusions-python.txt ./exclusions.txt

# 扫描
/path/to/ScanGuard/code-scan/scan.sh $SONAR_TOKEN team-a-project "" "" .

# 团队 B（Java 项目，标准模式）
cd /team-b-project
cp /path/to/ScanGuard/configs/standard.conf ./sonar-rules.conf
cp /path/to/ScanGuard/configs/exclusions-java.txt ./exclusions.txt

# 扫描
/path/to/ScanGuard/code-scan/scan.sh $SONAR_TOKEN team-b-project "" "" .

# 团队 C（全栈项目，自定义配置）
cd /team-c-project
cat > sonar-rules.conf <<EOF
SCAN_STRICTNESS=CUSTOM
SONAR_PYTHON_COGNITIVE_COMPLEXITY=30
SONAR_JS_COGNITIVE_COMPLEXITY=20
EOF

# 扫描
/path/to/ScanGuard/code-scan/scan.sh $SONAR_TOKEN team-c-project "" "" .
```

---

## 🚀 CI/CD 集成示例

### GitLab CI

```yaml
# .gitlab-ci.yml

stages:
  - test
  - quality

code-quality:
  stage: quality
  script:
    - cd /path/to/ScanGuard/code-scan
    - ./scan.sh $SONAR_TOKEN $CI_PROJECT_NAME "ci-report.md" "" $CI_PROJECT_DIR
  artifacts:
    paths:
      - code-scan/reports/
    expire_in: 30 days
  only:
    - main
    - merge_requests
```

### GitHub Actions

```yaml
# .github/workflows/code-quality.yml

name: Code Quality Scan

on:
  push:
    branches: [ main ]
  pull_request:
    branches: [ main ]

jobs:
  scan:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      
      - name: Run ScanGuard
        env:
          SONAR_TOKEN: ${{ secrets.SONAR_TOKEN }}
        run: |
          cd /path/to/ScanGuard/code-scan
          ./scan.sh $SONAR_TOKEN ${{ github.repository }} report.md "" ${{ github.workspace }}
      
      - name: Upload Report
        uses: actions/upload-artifact@v3
        with:
          name: scan-report
          path: code-scan/reports/
```

### Jenkins

```groovy
// Jenkinsfile

pipeline {
    agent any
    
    environment {
        SONAR_TOKEN = credentials('sonar-token')
    }
    
    stages {
        stage('Code Quality') {
            steps {
                sh '''
                    cd /path/to/ScanGuard/code-scan
                    ./scan.sh $SONAR_TOKEN ${JOB_NAME} report.md "" ${WORKSPACE}
                '''
            }
        }
        
        stage('Archive Report') {
            steps {
                archiveArtifacts artifacts: 'code-scan/reports/*.md'
            }
        }
    }
}
```

---

## 🎯 高级用法

### 1. 条件扫描

```bash
#!/bin/bash
# conditional-scan.sh

PROJECT_PATH=$1

# 检查是否有 Python 文件
if find "$PROJECT_PATH" -name "*.py" -type f | grep -q .; then
    echo "发现 Python 文件，使用 Python 配置"
    cp configs/python.conf "$PROJECT_PATH/sonar-rules.conf"
fi

# 检查是否有 Java 文件
if find "$PROJECT_PATH" -name "*.java" -type f | grep -q .; then
    echo "发现 Java 文件，使用 Java 配置"
    cp configs/java.conf "$PROJECT_PATH/sonar-rules.conf"
fi

# 运行扫描
./scan.sh $SONAR_TOKEN auto-detect "" "" "$PROJECT_PATH"
```

### 2. 对比扫描

```bash
#!/bin/bash
# compare-branches.sh

# 扫描主分支
git checkout main
./scan.sh $SONAR_TOKEN main-branch "main-report.md" "" .
MAIN_ISSUES=$(grep "问题数量:" reports/main-branch_*.md | head -1)

# 扫描功能分支
git checkout feature-branch
./scan.sh $SONAR_TOKEN feature-branch "feature-report.md" "" .
FEATURE_ISSUES=$(grep "问题数量:" reports/feature-branch_*.md | head -1)

# 对比结果
echo "主分支: $MAIN_ISSUES"
echo "功能分支: $FEATURE_ISSUES"
```

### 3. 批量扫描多个项目

```bash
#!/bin/bash
# scan-all-projects.sh

PROJECTS_DIR="/path/to/projects"

for project in "$PROJECTS_DIR"/*; do
    if [ -d "$project" ]; then
        project_name=$(basename "$project")
        echo "扫描: $project_name"
        
        ./scan.sh $SONAR_TOKEN "$project_name" "" "" "$project"
        
        if [ $? -eq 0 ]; then
            echo "✅ $project_name 扫描成功"
        else
            echo "❌ $project_name 扫描失败"
        fi
        
        echo "---"
    fi
done
```

---

## 📊 报告处理示例

### 1. 提取关键指标

```bash
#!/bin/bash
# extract-metrics.sh

REPORT_FILE=$1

echo "=== 代码质量指标 ==="
grep -A 10 "扫描概况" "$REPORT_FILE"

echo ""
echo "=== 严重问题 ==="
grep "CRITICAL\|BLOCKER" "$REPORT_FILE"

echo ""
echo "=== 趋势 ==="
grep "相比上次" "$REPORT_FILE"
```

### 2. 生成 HTML 报告

```bash
#!/bin/bash
# markdown-to-html.sh

REPORT_MD=$1
REPORT_HTML="${REPORT_MD%.md}.html"

# 使用 pandoc 转换
pandoc "$REPORT_MD" -o "$REPORT_HTML" --standalone --css style.css

echo "✅ HTML 报告已生成: $REPORT_HTML"
```

### 3. 发送报告到邮件

```bash
#!/bin/bash
# email-report.sh

REPORT_FILE=$1
EMAIL=$2

# 提取摘要
SUMMARY=$(head -50 "$REPORT_FILE")

# 发送邮件
echo "$SUMMARY" | mail -s "代码质量扫描报告" "$EMAIL"
```

---

## 💡 实用技巧

### 技巧 1：快速检查单个文件

```bash
# 创建临时目录只包含该文件
mkdir -p /tmp/single-file-scan
cp /path/to/file.py /tmp/single-file-scan/

# 扫描
./scan.sh $SONAR_TOKEN single-file "" "" /tmp/single-file-scan
```

### 技巧 2：忽略第三方代码

```bash
# 编辑 exclusions.txt
cat >> exclusions.txt <<EOF
**/vendor/**
**/node_modules/**
**/third_party/**
**/libs/**
EOF
```

### 技巧 3：查看历史趋势

```bash
# 列出所有报告
ls -lt reports/*.md

# 对比两次扫描
diff reports/project_20241201_*.md reports/project_20241211_*.md
```

---

## 🆘 问题排查

### 问题 1：扫描失败

```bash
# 检查 SonarQube 状态
curl -u $SONAR_TOKEN: $SONAR_HOST/api/system/status

# 检查项目路径
ls -la /path/to/project

# 查看详细日志
./scan.sh $SONAR_TOKEN test "" "" /path 2>&1 | tee scan.log
```

### 问题 2：没有检测到文件

```bash
# 检查排除规则
cat exclusions.txt

# 查看 SonarQube 日志中的 "files indexed"
# 应该显示：X files indexed
```

### 问题 3：规则没有生效

```bash
# 检查配置文件
cat sonar-rules.conf

# 查看日志中的 "[CONFIG] 规则配置信息"
# 应该显示所有应用的规则
```

---

**更多示例和最佳实践，请参考：**
- [扫描能力说明](SCAN_CAPABILITIES.md)（当前目录）
- [团队使用指南](TEAM_GUIDE.md)（当前目录）
- [配置指南](code-scan/CONFIG_GUIDE.md)

