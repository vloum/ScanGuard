# ScanGuard 快速集成指南 ⚡

## 🎯 一分钟快速开始

### 镜像扫描

**本地执行：**
```bash
curl -sL https://cnb.cool/fagougou/ScanGuard/-/git/raw/main/integrations/scripts/image-scan.sh | \
bash -s -- nginx:latest HIGH "your-webhook-key"
```

**在 CI/CD 中：**
```bash
# 设置环境变量
export WECHAT_KEY="your-webhook-key"

# 执行扫描
curl -sL https://cnb.cool/fagougou/ScanGuard/-/git/raw/main/integrations/scripts/image-scan.sh | \
bash -s -- ${IMAGE_NAME} HIGH
```

### 代码扫描

**本地执行：**
```bash
# 方式1：使用环境变量（推荐）
export SONAR_TOKEN="your-sonar-token"
export SONAR_HOST="https://sonar.example.com"
curl -sL https://cnb.cool/fagougou/ScanGuard/-/git/raw/main/integrations/scripts/code-scan.sh | \
bash -s -- ${SONAR_TOKEN} my-project "" "your-webhook-key" .

# 方式2：使用命令行参数
curl -sL https://cnb.cool/fagougou/ScanGuard/-/git/raw/main/integrations/scripts/code-scan.sh | \
bash -s -- ${SONAR_TOKEN} my-project "" "your-webhook-key" . "https://sonar.example.com"
```

**在 CI/CD 中：**
```bash
# 设置环境变量
export SONAR_TOKEN="your-sonar-token"
export SONAR_HOST="https://sonar.example.com"
export WECHAT_KEY="your-webhook-key"

# 执行扫描（使用环境变量）
curl -sL https://cnb.cool/fagougou/ScanGuard/-/git/raw/main/integrations/scripts/code-scan.sh | \
bash -s -- ${SONAR_TOKEN} ${CI_PROJECT_NAME} "" ${WECHAT_KEY} ${CI_PROJECT_DIR}

# 或使用命令行参数指定 SONAR_HOST
curl -sL https://cnb.cool/fagougou/ScanGuard/-/git/raw/main/integrations/scripts/code-scan.sh | \
bash -s -- ${SONAR_TOKEN} ${CI_PROJECT_NAME} "" ${WECHAT_KEY} ${CI_PROJECT_DIR} "https://sonar.example.com"
```

## 📋 环境变量说明

### 镜像扫描
- `WECHAT_KEY`: 企业微信 webhook key（可选）
- `WECHAT_WEBHOOK`: 企业微信完整 URL（可选，向后兼容）

### 代码扫描
- `SONAR_TOKEN`: SonarQube Token（必需）
- `SONAR_HOST`: SonarQube 服务器地址（默认: http://localhost:9000）
- `SONAR_PROJECT`: 项目 Key（可选）
- `WECHAT_KEY`: 企业微信 webhook key（可选）

## 🔗 更多集成方式

- [GitLab CI 集成](image-scan/gitlab-ci.yml) / [代码扫描](code-scan/gitlab-ci.yml)
- [GitHub Actions 集成](image-scan/github-actions.yml) / [代码扫描](code-scan/github-actions.yml)
- [Jenkins Pipeline 集成](image-scan/jenkins-pipeline.groovy) / [代码扫描](code-scan/jenkins-pipeline.groovy)

## 📖 完整文档

查看 [README.md](README.md) 获取详细说明。

