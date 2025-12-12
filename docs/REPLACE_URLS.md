# URL 替换说明

## 📝 需要替换的占位符

在开源项目发布后，需要将以下占位符替换为实际的 GitHub 仓库地址：

### 1. GitHub Raw URL 占位符

在所有文件中查找并替换：
```
https://cnb.cool/fagougou/ScanGuard/-/git/raw/main/
```

**替换为：**
```
https://raw.githubusercontent.com/YOUR_ORG/YOUR_REPO/main/
```

### 2. 涉及的文件

- `integrations/scripts/image-scan.sh`
- `integrations/scripts/code-scan.sh`
- `integrations/image-scan/gitlab-ci.yml`
- `integrations/image-scan/github-actions.yml`
- `integrations/image-scan/jenkins-pipeline.groovy`
- `integrations/code-scan/gitlab-ci.yml`
- `integrations/code-scan/github-actions.yml`
- `integrations/code-scan/jenkins-pipeline.groovy`
- `integrations/README.md`
- `integrations/QUICK_START.md`
- `README.md`
- `code-scan/scan.sh` (注释中的示例 URL)

### 3. 快速替换命令

```bash
# 设置你的仓库地址
REPO_URL="https://raw.githubusercontent.com/YOUR_ORG/YOUR_REPO/main"

# 批量替换
find . -type f \( -name "*.sh" -o -name "*.yml" -o -name "*.groovy" -o -name "*.md" \) \
  -not -path "./.git/*" \
  -not -path "*/__pycache__/*" \
  -exec sed -i '' "s|https://cnb.cool/fagougou/ScanGuard/-/git/raw/main|${REPO_URL}|g" {} \;
```

## ✅ 已移除的敏感地址

以下敏感地址已被移除或替换为占位符：

1. ✅ `https://coco-front-1254426977.cos.ap-guangzhou.myqcloud.com` - 已移除
2. ✅ `https://sonar.fagougou.com` - 已替换为 `http://localhost:9000`（用户需自行配置）

## 🔍 验证

替换后，运行以下命令验证：

```bash
# 检查是否还有占位符
grep -r "your-org/ScanGuard" --include="*.sh" --include="*.md" --include="*.yml" --include="*.groovy" .

# 检查是否还有敏感地址
grep -r "coco-front\|sonar\.fagougou" --include="*.sh" --include="*.md" --include="*.yml" --include="*.groovy" .
```

