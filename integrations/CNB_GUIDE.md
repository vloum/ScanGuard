# CNB 平台集成指南 🚀

CNB（Cloud Native Build）是腾讯云提供的云原生构建平台，支持声明式 CI/CD 配置。本文档介绍如何在 CNB 平台集成 ScanGuard。

## 📋 前置要求

1. **CNB 账号**：确保你已注册并登录 CNB 平台
2. **项目仓库**：在 CNB 平台创建或导入项目
3. **密钥配置**：在 CNB 密钥仓库中配置必要的环境变量

## 🎯 快速开始

### 步骤 1：创建 `.cnb.yml` 配置文件

在项目根目录创建 `.cnb.yml` 文件：

```bash
# 方式一：直接复制配置文件
curl -sL https://cnb.cool/fagougou/ScanGuard/-/git/raw/main/integrations/image-scan/cnb.yml -o .cnb.yml

# 方式二：手动创建并复制内容
touch .cnb.yml
# 然后复制 integrations/image-scan/cnb.yml 的内容
```

### 步骤 2：配置环境变量

在 CNB 平台的**密钥仓库**中配置以下环境变量：

#### 镜像扫描所需变量

| 变量名 | 说明 | 是否必需 | 默认值 |
|--------|------|---------|--------|
| `WECHAT_KEY` | 企业微信 webhook key | 否 | - |
| `BLOCK_LEVEL` | 阻断级别 | 否 | `HIGH` |

#### 代码扫描所需变量

| 变量名 | 说明 | 是否必需 | 默认值 |
|--------|------|---------|--------|
| `SONAR_TOKEN` | SonarQube Token | **是** | - |
| `SONAR_HOST` | SonarQube 服务器地址 | 否 | `http://localhost:9000` |
| `SONAR_PROJECT` | 项目 Key | 否 | 项目名称 |
| `WECHAT_KEY` | 企业微信 webhook key | 否 | - |

**配置步骤：**

1. 登录 CNB 平台
2. 进入项目设置 → 密钥仓库
3. 添加上述环境变量
4. 保存配置

### 步骤 3：推送代码

将 `.cnb.yml` 文件提交并推送到代码仓库：

```bash
git add .cnb.yml
git commit -m "feat: 添加 ScanGuard 扫描配置"
git push
```

### 步骤 4：触发构建

CNB 会自动检测 `.cnb.yml` 文件并触发构建流程。

## 📦 镜像扫描集成

### 完整配置示例

```yaml
# .cnb.yml
main:
  push:
    - docker:
        image: docker:latest
      stages:
        - name: 安装依赖
          script: |
            apk add --no-cache curl
            docker pull aquasec/trivy:latest
        - name: 构建镜像
          script: |
            IMAGE_NAME="${CNB_PROJECT_NAME}:${CNB_BRANCH}"
            echo "IMAGE_NAME=${IMAGE_NAME}" >> $CNB_ENV_FILE
        - name: 执行镜像安全扫描
          script: |
            source $CNB_ENV_FILE
            curl -sL https://cnb.cool/fagougou/ScanGuard/-/git/raw/main/integrations/scripts/image-scan.sh | \
            bash -s -- ${IMAGE_NAME} ${BLOCK_LEVEL:-HIGH} ${WECHAT_KEY}
```

### 使用 imports 导入（推荐）

```yaml
# .cnb.yml
main:
  push:
    - imports: https://cnb.cool/fagougou/ScanGuard/-/git/raw/main/integrations/image-scan/cnb.yml
```

### 分支配置

CNB 支持为不同分支配置不同的扫描策略：

```yaml
# 主分支使用严格模式
main:
  push:
    - imports: https://cnb.cool/fagougou/ScanGuard/-/git/raw/main/integrations/image-scan/cnb.yml
      env:
        BLOCK_LEVEL: "CRITICAL"

# 开发分支使用标准模式
develop:
  push:
    - imports: https://cnb.cool/fagougou/ScanGuard/-/git/raw/main/integrations/image-scan/cnb.yml
      env:
        BLOCK_LEVEL: "HIGH"
```

## 💻 代码扫描集成

### 完整配置示例

```yaml
# .cnb.yml
main:
  push:
    - docker:
        image: sonarsource/sonar-scanner-cli:latest
      stages:
        - name: 安装依赖
          script: |
            apk add --no-cache curl
        - name: 执行代码质量扫描
          script: |
            curl -sL https://cnb.cool/fagougou/ScanGuard/-/git/raw/main/integrations/scripts/code-scan.sh | \
            bash -s -- \
              ${SONAR_TOKEN} \
              ${SONAR_PROJECT:-${CNB_PROJECT_NAME}} \
              "代码审查报告.md" \
              ${WECHAT_KEY} \
              ${CNB_PROJECT_DIR}
        - name: 上传扫描报告
          script: |
            if [ -f "代码审查报告.md" ]; then
              echo "✅ 扫描报告已生成：代码审查报告.md"
            fi
          artifacts:
            paths:
              - "代码审查报告.md"
```

### 使用 imports 导入（推荐）

```yaml
# .cnb.yml
main:
  push:
    - imports: https://cnb.cool/fagougou/ScanGuard/-/git/raw/main/integrations/code-scan/cnb.yml
```

### 合并请求扫描

为合并请求创建独立的扫描任务：

```yaml
merge_request:
  push:
    - imports: https://cnb.cool/fagougou/ScanGuard/-/git/raw/main/integrations/code-scan/cnb.yml
      env:
        SONAR_PROJECT: "${CNB_PROJECT_NAME}-mr-${CNB_MERGE_REQUEST_IID}"
```

## 🔧 高级配置

### 组合使用镜像扫描和代码扫描

```yaml
# .cnb.yml
main:
  push:
    # 镜像扫描
    - imports: https://cnb.cool/fagougou/ScanGuard/-/git/raw/main/integrations/image-scan/cnb.yml
    # 代码扫描
    - imports: https://cnb.cool/fagougou/ScanGuard/-/git/raw/main/integrations/code-scan/cnb.yml
```

### 自定义缓存策略

```yaml
main:
  push:
    - docker:
        image: docker:latest
        volumes:
          - /root/.trivy:copy-on-write  # 缓存 Trivy 数据库
      stages:
        - name: 执行镜像扫描
          script: |
            # ... 扫描脚本 ...
```

### 条件执行

```yaml
main:
  push:
    - docker:
        image: docker:latest
      stages:
        - name: 执行扫描
          script: |
            # 仅在特定条件下执行扫描
            if [ "$CNB_BRANCH" = "main" ] || [ -n "$CNB_TAG" ]; then
              curl -sL https://cnb.cool/fagougou/ScanGuard/-/git/raw/main/integrations/scripts/image-scan.sh | \
              bash -s -- ${IMAGE_NAME} CRITICAL ${WECHAT_KEY}
            fi
```

## 📊 CNB 环境变量说明

CNB 平台提供以下内置环境变量：

| 变量名 | 说明 | 示例 |
|--------|------|------|
| `CNB_PROJECT_NAME` | 项目名称 | `my-project` |
| `CNB_BRANCH` | 当前分支名 | `main` |
| `CNB_COMMIT_SHA` | 提交 SHA | `abc123...` |
| `CNB_TAG` | 标签名（如果存在） | `v1.0.0` |
| `CNB_MERGE_REQUEST_IID` | 合并请求 ID | `123` |
| `CNB_PROJECT_DIR` | 项目目录 | `/workspace/my-project` |
| `CNB_REGISTRY_IMAGE` | 镜像仓库地址 | `registry.cnb.cool/my-org/my-project` |
| `CNB_ENV_FILE` | 环境变量文件路径 | `/tmp/cnb-env` |

## 🎯 最佳实践

1. **使用 imports**：推荐使用 `imports` 导入配置，便于维护和更新
2. **环境变量管理**：敏感信息（如 Token）应存储在 CNB 密钥仓库中
3. **分支策略**：为主分支和发布标签使用更严格的扫描级别
4. **缓存优化**：合理使用 volumes 缓存，提升构建速度
5. **报告保存**：使用 artifacts 保存扫描报告，便于查看和分析

## 🔗 相关资源

- [CNB 官方文档](https://docs.cnb.cool/zh/)
- [CNB 配置文档](https://docs.cnb.cool/zh/build/configuration.html)
- [ScanGuard 主文档](../../README.md)
- [镜像扫描说明](../../image-scan/README.md)
- [代码扫描说明](../../code-scan/README.md)

## ❓ 常见问题

### Q: 如何查看扫描报告？

A: 扫描报告会保存在构建产物中，可以在 CNB 平台的构建详情页面下载。

### Q: 如何配置 SonarQube 服务器地址？

A: 在 CNB 密钥仓库中设置 `SONAR_HOST` 环境变量。

### Q: 支持哪些分支触发扫描？

A: 可以在 `.cnb.yml` 中为不同分支配置不同的扫描策略，如 `main`、`develop`、`tag` 等。

### Q: 如何跳过扫描？

A: 可以在脚本中添加条件判断，或临时注释掉 `.cnb.yml` 中的扫描配置。

---

**需要帮助？** 请查看 [CNB 官方文档](https://docs.cnb.cool/zh/) 或提交 Issue。

