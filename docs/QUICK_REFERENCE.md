# ScanGuard 快速参考卡片

## 🚀 5 分钟快速开始

### 步骤 1：选择配置（3 选 1）

```bash
# 选项 A：按语言选择（推荐）
cp configs/python.conf sonar-rules.conf           # Python 项目
cp configs/java.conf sonar-rules.conf             # Java 项目
cp configs/javascript.conf sonar-rules.conf       # JS/TS 项目

# 选项 B：按严格程度选择
cp configs/standard.conf sonar-rules.conf         # 标准模式（推荐）
cp configs/strict.conf sonar-rules.conf           # 严格模式
cp configs/relaxed.conf sonar-rules.conf          # 宽松模式

# 选项 C：不选择（使用 SonarQube 默认配置）
# 跳过此步骤
```

### 步骤 2：配置排除文件（可选）

```bash
cp configs/exclusions-python.txt exclusions.txt   # Python
cp configs/exclusions-java.txt exclusions.txt     # Java
cp configs/exclusions-javascript.txt exclusions.txt # JS/TS
```

### 步骤 3：运行扫描

```bash
# 镜像扫描
cd image-scan
./scan.sh nginx:latest HIGH

# 代码扫描
cd code-scan
./scan.sh <SONAR_TOKEN> <PROJECT_KEY>
```

---

## 📊 配置模板速查表

| 配置文件 | 适用场景 | Complexity | 参数限制 | 覆盖率 |
|---------|---------|------------|----------|--------|
| **strict.conf** | 新项目、高要求 | 15 | 5 | 80% |
| **standard.conf** ⭐ | 大多数项目 | 25 | 8 | 70% |
| **relaxed.conf** | 遗留代码 | 50 | 12 | 50% |
| **python.conf** | Python 项目 | 20 | 8 | 75% |
| **java.conf** | Java 项目 | 25 | 8 | 75% |
| **javascript.conf** | JS/TS 项目 | 20 | 7 | 70% |

---

## 🎯 常用命令

### 镜像扫描

```bash
# 基本扫描
./scan.sh <IMAGE_NAME>

# 指定阻断级别
./scan.sh <IMAGE_NAME> HIGH

# 发送企微通知
./scan.sh <IMAGE_NAME> HIGH <WECHAT_WEBHOOK>

# 不阻断（只扫描）
./scan.sh <IMAGE_NAME> NONE
```

### 代码扫描

```bash
# 基本扫描（使用环境变量）
export SONAR_TOKEN=sqa_xxxxx
export SONAR_PROJECT=my-project
./scan.sh

# 完整参数
./scan.sh <TOKEN> <PROJECT> <OUTPUT> <WECHAT_KEY>

# 自定义输出
./scan.sh <TOKEN> <PROJECT> my-report.md

# 发送企微通知
./scan.sh <TOKEN> <PROJECT> report.md <WECHAT_KEY>
```

### 测试

```bash
# 镜像扫描单元测试
cd image-scan/tests
python3 -m unittest discover -v

# 或使用脚本
./run_tests.sh
```

---

## ⚙️ 配置文件位置

```
项目根目录/
├── sonar-rules.conf    # 规则配置（从 configs/ 复制）
└── exclusions.txt      # 排除规则（从 configs/ 复制）
```

**重要**：配置文件必须放在**项目根目录**（被扫描项目的根目录）

---

## 🔧 配置调整速查

### 调整 Cognitive Complexity

```conf
# 在 sonar-rules.conf 中修改
SONAR_PYTHON_COGNITIVE_COMPLEXITY=50   # Python
SONAR_JAVA_COGNITIVE_COMPLEXITY=50     # Java
SONAR_JS_COGNITIVE_COMPLEXITY=50       # JavaScript
```

### 调整函数参数限制

```conf
SONAR_PYTHON_MAX_PARAMS=10   # 允许最多 10 个参数
SONAR_JAVA_MAX_PARAMS=10
SONAR_JS_MAX_PARAMS=10
```

### 调整质量门禁

```conf
SONAR_NEW_CODE_COVERAGE=70        # 新代码覆盖率 70%
SONAR_MAX_MAJOR_ISSUES=20         # 允许 20 个 Major 问题
SONAR_FAIL_ON_SEVERITY=CRITICAL   # 只有 Critical 才阻断
```

### 常见排除规则

```text
# exclusions.txt

# 测试代码
**/tests/**
**/*_test.py
**/*.spec.js

# 生成的代码
**/generated/**
**/dist/**
**/build/**

# 第三方代码
**/node_modules/**
**/venv/**
```

---

## 📝 问题级别

| 级别 | 说明 | 建议处理 |
|------|------|----------|
| **BLOCKER** | 阻塞性问题 | 必须立即修复 |
| **CRITICAL** | 严重问题 | 应尽快修复 |
| **MAJOR** | 主要问题 | 需要修复 |
| **MINOR** | 次要问题 | 建议修复 |
| **INFO** | 信息提示 | 可选修复 |

---

## 🔍 常见问题快速解决

### Q: 扫描失败？

```bash
# 检查 token
echo $SONAR_TOKEN

# 检查网络
curl -u $SONAR_TOKEN: $SONAR_HOST/api/system/status

# 查看配置
cat sonar-rules.conf
```

### Q: 误报太多？

```bash
# 使用宽松配置
cp configs/relaxed.conf sonar-rules.conf

# 或排除特定文件
echo "**/problematic-file.py" >> exclusions.txt
```

### Q: 如何跳过某个规则？

在代码中添加注释：

```python
# Python
def complex_function():  # NOSONAR
    pass

# Java
@SuppressWarnings("squid:S3776")
public void complexMethod() {}

// JavaScript
function complexFunction() { // NOSONAR
}
```

### Q: 如何提高扫描速度？

1. 增加排除规则（排除测试、第三方代码）
2. 只扫描变更代码（在 CI/CD 中）
3. 优化 SonarQube 服务器配置

---

## 📚 文档链接

| 文档 | 用途 |
|------|------|
| [README.md](README.md) | 项目总览 |
| [TEAM_GUIDE.md](TEAM_GUIDE.md) | 团队使用详细指南（当前目录）
| [configs/README.md](configs/README.md) | 配置模板说明 |
| [CONFIG_GUIDE.md](code-scan/CONFIG_GUIDE.md) | 配置详细文档 |
| [QUICK_REFERENCE.md](QUICK_REFERENCE.md) | 本文档 |

---

## 💡 最佳实践一句话

| 场景 | 建议 |
|------|------|
| **新项目** | 用 `standard.conf` 或 `strict.conf` |
| **遗留代码** | 用 `relaxed.conf`，逐步收紧 |
| **快速开发** | 用 `relaxed.conf`，关注安全问题 |
| **团队协作** | 配置纳入版本控制 |
| **CI/CD** | 扫描失败则构建失败 |
| **误报** | 用排除规则，不要盲目降低标准 |

---

## 🆘 紧急情况

### 临时跳过扫描（不推荐）

```yaml
# CI 配置中
code-scan:
  script: ./scan.sh
  allow_failure: true  # 允许失败
```

**⚠️ 注意**：事后必须补充扫描和修复！

---

**ScanGuard 项目组** | 让代码质量成为团队的竞争力

