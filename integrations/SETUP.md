# ScanGuard 集成设置说明 🔧

## 📝 重要提示

在使用集成脚本之前，需要将脚本中的 GitHub URL 替换为你的实际仓库地址。

### 替换 URL

在所有集成配置和脚本中，将以下占位符替换为你的实际 GitHub 仓库地址：

```
https://cnb.cool/fagougou/ScanGuard/-/git/raw/main/
```

**替换为：**
```
https://raw.githubusercontent.com/YOUR_ORG/YOUR_REPO/main/
```

或使用你的 GitLab/Gitee 等平台的 raw 文件地址。

## 🔍 需要替换的文件

### 脚本文件
- `scripts/image-scan.sh` - 第 47 行
- `scripts/code-scan.sh` - 第 52, 58 行

### CI/CD 配置文件
- `image-scan/gitlab-ci.yml` - 第 20 行
- `image-scan/github-actions.yml` - 第 30 行
- `image-scan/jenkins-pipeline.groovy` - 第 20 行
- `code-scan/gitlab-ci.yml` - 第 20 行
- `code-scan/github-actions.yml` - 第 30 行
- `code-scan/jenkins-pipeline.groovy` - 第 20 行

## 🚀 快速替换脚本

你可以使用以下命令批量替换：

```bash
# 替换为你的 GitHub 仓库地址
REPO_URL="https://raw.githubusercontent.com/YOUR_ORG/YOUR_REPO/main"
find integrations/ -type f \( -name "*.sh" -o -name "*.yml" -o -name "*.groovy" \) -exec sed -i '' "s|https://cnb.cool/fagougou/ScanGuard/-/git/raw/main|${REPO_URL}|g" {} \;
```

## ✅ 验证

替换后，可以通过以下方式验证：

```bash
# 测试镜像扫描脚本
curl -sL ${REPO_URL}/integrations/scripts/image-scan.sh | head -5

# 测试代码扫描脚本
curl -sL ${REPO_URL}/integrations/scripts/code-scan.sh | head -5
```

## 📦 发布到 GitHub

1. 将 ScanGuard 项目推送到 GitHub
2. 确保所有文件都在 `main` 分支
3. 验证 raw 文件可以访问：
   - `https://raw.githubusercontent.com/YOUR_ORG/YOUR_REPO/main/integrations/scripts/image-scan.sh`
   - `https://raw.githubusercontent.com/YOUR_ORG/YOUR_REPO/main/integrations/scripts/code-scan.sh`

## 🔐 安全建议

1. **使用私有仓库**：如果包含敏感信息，使用私有仓库
2. **使用 Tag 版本**：建议使用特定版本标签而不是 `main` 分支
3. **内容安全策略**：考虑使用内容安全策略（CSP）限制脚本来源

