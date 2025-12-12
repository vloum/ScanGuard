# ScanGuard 扫描能力说明

## 🎯 核心特性

### 1. 支持指定任意目录扫描 ✅

**无需知道项目语言，只需指定目录即可！**

```bash
# 基本语法
cd code-scan
./scan.sh <SONAR_TOKEN> <项目名称> <报告文件> "" <扫描目录>

# 参数说明：
# 1. SONAR_TOKEN    - SonarQube 认证令牌
# 2. 项目名称       - 在 SonarQube 中显示的项目标识
# 3. 报告文件       - Markdown 报告输出文件名（可选，留空自动生成）
# 4. 企微 Webhook   - 企业微信推送地址（可选，留空跳过）
# 5. 扫描目录       - 要扫描的项目路径（绝对或相对路径）
```

### 2. 自动多语言检测 🔍

**SonarQube 会自动检测并同时扫描项目中的所有语言：**

| 语言类别 | 支持的语言 | 自动检测 | 规则配置 |
|---------|-----------|---------|---------|
| **后端语言** | Python, Java, C#, PHP, Go | ✅ | ✅ |
| **前端语言** | JavaScript, TypeScript | ✅ | ✅ |
| **标记语言** | HTML, XML, JSON, YAML | ✅ | ✅ |
| **配置文件** | Properties, INI, TOML | ✅ | ✅ |
| **脚本语言** | Bash, PowerShell | ✅ | ✅ |
| **样式表** | CSS, SCSS, Less | ✅ | ✅ |
| **其他** | Kotlin, Scala, Ruby, Swift | ✅ | ✅ |

**总计：支持 40+ 种编程语言！**

---

## 📊 扫描程度说明

### A. 代码质量检查

#### 1. 代码复杂度
- ✅ **认知复杂度** (Cognitive Complexity)
  - 衡量代码理解难度
  - 支持所有主流语言
  - 可自定义阈值（默认：25）

- ✅ **圈复杂度** (Cyclomatic Complexity)
  - 衡量代码路径数量
  - 自动检测嵌套和分支

#### 2. 代码规模
- ✅ **函数参数数量** - 检测参数过多
- ✅ **函数行数** - 检测函数过长
- ✅ **类复杂度** - 检测类过于复杂
- ✅ **文件行数** - 检测文件过大
- ✅ **继承深度** - 检测继承层次过深

#### 3. 代码坏味道 (Code Smells)
- ✅ 重复代码检测
- ✅ 命名规范检查
- ✅ 未使用的代码
- ✅ 过时的 API 使用
- ✅ 硬编码值检测

### B. 安全漏洞检测

#### 1. 安全热点 (Security Hotspots)
- ✅ SQL 注入风险
- ✅ XSS 跨站脚本
- ✅ CSRF 攻击风险
- ✅ 不安全的密码学
- ✅ 敏感数据泄露

#### 2. 漏洞 (Vulnerabilities)
- ✅ 已知 CVE 漏洞
- ✅ OWASP Top 10
- ✅ CWE 常见弱点
- ✅ 不安全的依赖

### C. Bug 检测

- ✅ 空指针引用
- ✅ 资源泄露
- ✅ 死代码
- ✅ 逻辑错误
- ✅ 并发问题

### D. 代码覆盖率

- ✅ 单元测试覆盖率
- ✅ 集成测试覆盖率
- ✅ 分支覆盖率
- ✅ 行覆盖率

---

## 🚀 实际使用场景

### 场景 1：扫描未知语言的项目

```bash
# 假设您收到一个项目，不确定是什么语言
cd code-scan
./scan.sh $SONAR_TOKEN unknown-project report.md "" /path/to/project

# SonarQube 会自动：
# 1. 检测所有编程语言
# 2. 应用对应的质量规则
# 3. 生成完整的多语言报告
```

**示例输出：**
```
检测到的语言：
  - Python (45 个文件)
  - JavaScript (23 个文件)
  - HTML (12 个文件)
  - CSS (8 个文件)

应用的规则配置：
  ✓ Python Cognitive Complexity: 25
  ✓ JavaScript Cognitive Complexity: 25
  ✓ ...

扫描结果：
  总问题数: 15
  - Python: 8 个问题
  - JavaScript: 7 个问题
```

### 场景 2：扫描微服务架构的特定服务

```bash
# 只扫描 backend 微服务
./scan.sh $SONAR_TOKEN backend-service "" "" /project/services/backend

# 只扫描 frontend 应用
./scan.sh $SONAR_TOKEN frontend-app "" "" /project/services/frontend

# 只扫描 API Gateway
./scan.sh $SONAR_TOKEN api-gateway "" "" /project/services/gateway
```

### 场景 3：混合语言项目

```bash
# 扫描包含多种语言的全栈项目
./scan.sh $SONAR_TOKEN fullstack-app report.md "" /my-fullstack-project

# 项目结构示例：
# /my-fullstack-project/
#   ├── backend/      (Python/Django)
#   ├── frontend/     (React/TypeScript)
#   ├── mobile/       (Swift/Kotlin)
#   └── scripts/      (Bash/Python)

# 结果：所有语言都会被检测和扫描！
```

### 场景 4：CI/CD 集成

```bash
# 在 CI/CD 管道中使用
./scan.sh $SONAR_TOKEN "${CI_PROJECT_NAME}" "ci-report.md" "" "${CI_PROJECT_DIR}"

# GitLab CI 示例：
scan-code:
  script:
    - cd code-scan
    - ./scan.sh $SONAR_TOKEN $CI_PROJECT_NAME report.md "" $CI_PROJECT_DIR
  artifacts:
    paths:
      - code-scan/reports/
```

### 场景 5：定期扫描特定目录

```bash
# 只扫描核心业务逻辑目录
./scan.sh $SONAR_TOKEN core-logic report.md "" /project/src/core

# 只扫描 API 层
./scan.sh $SONAR_TOKEN api-layer report.md "" /project/src/api

# 只扫描数据库层
./scan.sh $SONAR_TOKEN db-layer report.md "" /project/src/database
```

---

## 🎛️ 灵活配置

### 1. 使用项目特定配置

在要扫描的目录中放置配置文件：

```bash
/your-project/
  ├── sonar-rules.conf    # 规则配置
  ├── exclusions.txt      # 排除规则
  └── src/                # 源代码
```

扫描时会自动使用这些配置：

```bash
./scan.sh $SONAR_TOKEN my-project "" "" /your-project
# ✓ 自动读取 /your-project/sonar-rules.conf
# ✓ 自动读取 /your-project/exclusions.txt
```

### 2. 使用全局配置

如果项目目录没有配置文件，会使用全局配置：

```bash
# 使用 code-scan/ 目录下的配置
./scan.sh $SONAR_TOKEN my-project "" "" /any/project
# ✓ 使用 code-scan/sonar-rules.conf
# ✓ 使用 code-scan/exclusions.txt
```

### 3. 使用配置模板

```bash
# 复制模板到项目
cp configs/python.conf /your-project/sonar-rules.conf
cp configs/exclusions-python.txt /your-project/exclusions.txt

# 扫描项目（自动应用配置）
./scan.sh $SONAR_TOKEN your-project "" "" /your-project
```

---

## 📈 扫描深度说明

### 完整扫描能力矩阵

| 检查类型 | Python | Java | JS/TS | Go | C# | PHP | 其他语言 |
|---------|--------|------|-------|----|----|-----|---------|
| **代码质量** |
| 认知复杂度 | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| 函数长度 | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| 参数数量 | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| 重复代码 | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| **安全性** |
| SQL 注入 | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ⚠️ |
| XSS 检测 | ✅ | ✅ | ✅ | ⚠️ | ✅ | ✅ | ⚠️ |
| 密码学问题 | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| **Bug 检测** |
| 空指针 | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ⚠️ |
| 资源泄露 | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ⚠️ |
| 死代码 | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |

**图例：**
- ✅ 完全支持
- ⚠️ 部分支持
- ❌ 不支持

---

## 💡 最佳实践

### 1. 首次扫描新项目

```bash
# 步骤 1: 先进行一次试探性扫描
./scan.sh $SONAR_TOKEN test-scan report.md "" /new-project

# 步骤 2: 查看报告，了解项目语言组成
cat reports/test-scan_*.md

# 步骤 3: 根据结果调整配置
cp configs/standard.conf /new-project/sonar-rules.conf

# 步骤 4: 正式扫描
./scan.sh $SONAR_TOKEN new-project final-report.md "" /new-project
```

### 2. 处理大型项目

```bash
# 对于超大型项目，可以分模块扫描
./scan.sh $SONAR_TOKEN module1 "" "" /large-project/module1
./scan.sh $SONAR_TOKEN module2 "" "" /large-project/module2
./scan.sh $SONAR_TOKEN module3 "" "" /large-project/module3

# 或者排除测试和文档目录
# 编辑 exclusions.txt 添加：
# **/tests/**
# **/docs/**
# **/node_modules/**
```

### 3. 与版本控制集成

```bash
# 扫描特定分支
git checkout feature-branch
./scan.sh $SONAR_TOKEN feature-branch report.md "" .

# 对比主分支
git checkout main
./scan.sh $SONAR_TOKEN main report.md "" .
```

---

## 🔍 语言检测示例

### 测试：SonarQube 如何检测语言

创建一个测试项目验证：

```bash
# 创建混合语言测试目录
mkdir -p /tmp/test-detection
cd /tmp/test-detection

# 添加不同语言的文件
echo 'print("Hello Python")' > app.py
echo 'console.log("Hello JS");' > app.js
echo 'public class App { }' > App.java
echo 'package main' > main.go
echo '<?php echo "Hello PHP"; ?>' > index.php

# 运行扫描
cd /path/to/ScanGuard/code-scan
./scan.sh $SONAR_TOKEN test-detection report.md "" /tmp/test-detection

# 查看结果 - 会检测到所有 5 种语言！
```

**预期输出：**
```
检测到的语言：
  Quality profile for py: Sonar way      ← Python
  Quality profile for js: Sonar way      ← JavaScript
  Quality profile for java: Sonar way    ← Java
  Quality profile for go: Sonar way      ← Go
  Quality profile for php: Sonar way     ← PHP

✓ 所有语言的规则都已自动应用
```

---

## 📊 扫描结果示例

### 多语言项目的报告

```markdown
# SonarQube 代码扫描报告

## 📊 扫描概况
- **项目名称**: fullstack-app
- **扫描时间**: 2024-12-11 10:30:15
- **检测到的语言**: Python, JavaScript, HTML, CSS, SQL

## 🎯 问题统计
总问题数: 45

### 按严重程度
- 🔴 CRITICAL: 2
- 🟠 MAJOR: 15
- 🟡 MINOR: 28

### 按语言分布
- Python: 18 个问题
- JavaScript: 12 个问题
- HTML: 8 个问题
- CSS: 5 个问题
- SQL: 2 个问题

### 按类型分布
- Bug: 5
- 漏洞: 2
- 代码坏味道: 38
```

---

## ✅ 总结

### ScanGuard 的核心优势

1. **🎯 零配置扫描** - 指定目录即可，无需了解项目语言
2. **🌍 全语言支持** - 自动检测 40+ 种编程语言
3. **🔍 深度分析** - 代码质量、安全漏洞、Bug 全覆盖
4. **📊 详细报告** - 多维度统计和可视化
5. **⚙️ 灵活配置** - 支持全局、项目、模块级配置
6. **🚀 CI/CD 友好** - 易于集成到自动化流程

### 使用公式

```
任意目录 + ScanGuard = 完整的代码质量报告
```

**无论项目是什么语言，ScanGuard 都能帮您找出问题！** 🎉

---

## 🆘 常见问题

**Q: 如果项目包含不支持的语言怎么办？**
A: SonarQube 会跳过不支持的语言，扫描其他支持的语言。不会报错。

**Q: 扫描会修改我的代码吗？**
A: 不会！扫描是只读操作，只分析代码，不会做任何修改。

**Q: 扫描大型项目需要多久？**
A: 取决于项目大小，通常：
- 小型项目（< 1000 文件）: 1-3 分钟
- 中型项目（1000-5000 文件）: 3-10 分钟
- 大型项目（> 5000 文件）: 10-30 分钟

**Q: 可以同时扫描多个项目吗？**
A: 可以！在不同的终端窗口运行多个扫描命令即可。

---

**更多信息请参考：**
- [主文档](README.md)
- [团队指南](TEAM_GUIDE.md)（当前目录）
- [配置指南](code-scan/CONFIG_GUIDE.md)

