# ScanGuard CI/CD 集成指南 🚀

本目录提供 ScanGuard 与各种 CI/CD 平台的集成方案，支持**无需下载项目**即可使用。

## 📋 目录结构

```
integrations/
├── README.md                    # 本文件 - 集成指南
├── image-scan/                  # 镜像扫描集成
│   ├── gitlab-ci.yml           # GitLab CI 配置
│   ├── github-actions.yml      # GitHub Actions 配置
│   ├── jenkins-pipeline.groovy # Jenkins Pipeline
│   ├── cnb.yml                 # CNB 平台配置 ⭐
│   └── docker-compose.yml      # Docker Compose 示例
├── code-scan/                   # 代码扫描集成
│   ├── gitlab-ci.yml           # GitLab CI 配置
│   ├── github-actions.yml      # GitHub Actions 配置
│   ├── jenkins-pipeline.groovy # Jenkins Pipeline
│   ├── cnb.yml                 # CNB 平台配置 ⭐
│   └── docker-compose.yml      # Docker Compose 示例
└── scripts/                     # 可执行脚本
    ├── image-scan.sh           # 镜像扫描一键脚本
    └── code-scan.sh            # 代码扫描一键脚本
```

## 🎯 快速开始

### 方式一：使用远程脚本（推荐）⭐

**镜像扫描：**
```bash
curl -sL https://cnb.cool/fagougou/ScanGuard/-/git/raw/main/integrations/scripts/image-scan.sh | \
bash -s -- <镜像名称> [阻断级别] [webhook_key]
```

**代码扫描：**
```bash
curl -sL https://cnb.cool/fagougou/ScanGuard/-/git/raw/main/integrations/scripts/code-scan.sh | \
bash -s -- <token> <project> [output] [wechat_key] [scan_dir]
```

### 方式二：使用 CI/CD 配置文件

直接复制对应平台的配置文件到你的项目中，并根据需要修改。

## 📦 镜像扫描集成

### GitLab CI

将 `image-scan/gitlab-ci.yml` 的内容添加到你的 `.gitlab-ci.yml`：

```yaml
include:
  # 注意：CNB 平台不支持 remote include，请直接复制配置内容
  # 或使用 curl 下载：
  # curl -sL https://cnb.cool/fagougou/ScanGuard/-/git/raw/main/integrations/image-scan/gitlab-ci.yml -o .gitlab-ci-scan.yml
```

或直接复制配置到你的 `.gitlab-ci.yml`。

### GitHub Actions

将 `image-scan/github-actions.yml` 的内容添加到 `.github/workflows/scan.yml`。

### Jenkins

在 Jenkinsfile 中引用 `image-scan/jenkins-pipeline.groovy` 或复制其内容。

### CNB 平台 ⭐

**方式一：直接使用配置文件（推荐）**

1. 在项目根目录创建或编辑 `.cnb.yml` 文件
2. 将 `image-scan/cnb.yml` 的内容复制到 `.cnb.yml` 中
3. 在 CNB 平台的密钥仓库中配置环境变量：
   - `WECHAT_KEY`: 企业微信 webhook key（可选）
   - `BLOCK_LEVEL`: 阻断级别（可选，默认：HIGH）

**方式二：使用 imports 导入**

```yaml
main:
  push:
    - imports: https://cnb.cool/fagougou/ScanGuard/-/git/raw/main/integrations/image-scan/cnb.yml
```

更多 CNB 配置说明请参考：[CNB 官方文档](https://docs.cnb.cool/zh/build/configuration.html)

## 💻 代码扫描集成

### GitLab CI

将 `code-scan/gitlab-ci.yml` 的内容添加到你的 `.gitlab-ci.yml`。

### GitHub Actions

将 `code-scan/github-actions.yml` 的内容添加到 `.github/workflows/scan.yml`。

### Jenkins

在 Jenkinsfile 中引用 `code-scan/jenkins-pipeline.groovy` 或复制其内容。

### CNB 平台 ⭐

**方式一：直接使用配置文件（推荐）**

1. 在项目根目录创建或编辑 `.cnb.yml` 文件
2. 将 `code-scan/cnb.yml` 的内容复制到 `.cnb.yml` 中
3. 在 CNB 平台的密钥仓库中配置环境变量：
   - `SONAR_TOKEN`: SonarQube Token（必需）
   - `SONAR_HOST`: SonarQube 服务器地址（默认: http://localhost:9000）
   - `SONAR_PROJECT`: 项目 Key（可选，默认使用项目名）
   - `WECHAT_KEY`: 企业微信 webhook key（可选）

**方式二：使用 imports 导入**

```yaml
main:
  push:
    - imports: https://cnb.cool/fagougou/ScanGuard/-/git/raw/main/integrations/code-scan/cnb.yml
```

更多 CNB 配置说明请参考：[CNB 官方文档](https://docs.cnb.cool/zh/build/configuration.html)

## 🔐 环境变量配置

### 镜像扫描

- `WECHAT_KEY`: 企业微信 webhook key（可选）
- `WECHAT_WEBHOOK`: 企业微信完整 webhook URL（可选，向后兼容）

### 代码扫描

- `SONAR_TOKEN`: SonarQube Token（必需）
- `SONAR_HOST`: SonarQube 服务器地址（默认: http://localhost:9000）
- `SONAR_PROJECT`: 项目 Key（可选，默认使用项目名）
- `WECHAT_KEY`: 企业微信 webhook key（可选）

## 📖 详细文档

- [镜像扫描集成示例](image-scan/)
- [代码扫描集成示例](code-scan/)
- [脚本使用说明](scripts/)
- [CNB 平台集成指南](CNB_GUIDE.md) ⭐

## 🔗 相关链接

- [ScanGuard 主文档](../README.md)
- [镜像扫描使用说明](../image-scan/README.md)
- [代码扫描使用说明](../code-scan/README.md)
- [CNB 官方文档](https://docs.cnb.cool/zh/)

