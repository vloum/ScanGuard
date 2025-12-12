# ScanGuard 配置指南

本文档提供详细的扫描配置说明，帮助不同团队根据项目特点定制扫描规则。

## 目录

- [快速开始](#快速开始)
- [配置文件说明](#配置文件说明)
- [严格程度选择](#严格程度选择)
- [语言特定配置](#语言特定配置)
- [排除文件配置](#排除文件配置)
- [规则参数详解](#规则参数详解)
- [质量门禁配置](#质量门禁配置)
- [团队协作最佳实践](#团队协作最佳实践)
- [常见问题](#常见问题)

---

## 快速开始

### 1. 选择配置模板

根据项目类型和团队需求选择合适的配置模板：

```bash
# 方式一：按严格程度选择
cp configs/strict.conf sonar-rules.conf      # 严格模式（新项目推荐）
cp configs/standard.conf sonar-rules.conf    # 标准模式（大多数项目）
cp configs/relaxed.conf sonar-rules.conf     # 宽松模式（遗留代码）

# 方式二：按语言选择
cp configs/python.conf sonar-rules.conf      # Python 项目
cp configs/java.conf sonar-rules.conf        # Java 项目
cp configs/javascript.conf sonar-rules.conf  # JS/TS 项目
```

### 2. 配置排除文件

```bash
# 选择对应语言的排除模板
cp configs/exclusions-python.txt exclusions.txt
# 或
cp configs/exclusions-java.txt exclusions.txt
# 或
cp configs/exclusions-javascript.txt exclusions.txt
```

### 3. 根据需要调整配置

编辑 `sonar-rules.conf` 和 `exclusions.txt`，根据项目实际情况调整参数。

### 4. 运行扫描

```bash
cd code-scan
./scan.sh <SONAR_TOKEN> [PROJECT_KEY] [OUTPUT] [WECHAT_KEY]
```

---

## 配置文件说明

### sonar-rules.conf

规则配置文件，控制扫描规则的阈值和行为。

**文件位置**：项目根目录

**优先级**：
1. 项目根目录的 `sonar-rules.conf`（最高）
2. 环境变量
3. SonarQube 服务器配置
4. 默认值

### exclusions.txt

排除文件配置，指定哪些文件不参与扫描。

**文件位置**：项目根目录

**格式**：每行一个 glob 模式，支持通配符

**示例**：
```text
**/test/**
**/*.spec.js
**/node_modules/**
```

---

## 严格程度选择

### Strict Mode（严格模式）

**适用场景**：
- ✅ 新项目从零开始
- ✅ 对代码质量要求极高的项目
- ✅ 金融、医疗等安全性要求高的行业
- ✅ 核心基础设施代码

**特点**：
- 低复杂度阈值（Cognitive Complexity: 15）
- 严格的函数参数限制（最多 5 个）
- 高测试覆盖率要求（80%）
- 不允许任何 Blocker/Critical 问题

**配置文件**：`configs/strict.conf`

### Standard Mode（标准模式）⭐ 推荐

**适用场景**：
- ✅ 大多数商业项目
- ✅ 团队协作开发项目
- ✅ 中等规模的应用
- ✅ 平衡质量和开发效率

**特点**：
- 合理的复杂度阈值（Cognitive Complexity: 25）
- 实用的函数参数限制（最多 8 个）
- 适度的测试覆盖率要求（70%）
- 重点关注安全漏洞和 Bug

**配置文件**：`configs/standard.conf`

### Relaxed Mode（宽松模式）

**适用场景**：
- ✅ 遗留代码系统
- ✅ 初次引入代码扫描的项目
- ✅ 快速原型开发
- ✅ 复杂业务逻辑较多的项目

**特点**：
- 高复杂度阈值（Cognitive Complexity: 50）
- 宽松的函数参数限制（最多 12 个）
- 低测试覆盖率要求（50%）
- 重点关注严重安全漏洞

**配置文件**：`configs/relaxed.conf`

---

## 语言特定配置

### Python 项目

**配置文件**：`configs/python.conf`

**特点**：
- 遵循 PEP8 编码规范
- 考虑 Python 动态特性
- 适配 Django/Flask/FastAPI 等框架

**关键配置**：
```conf
SONAR_PYTHON_COGNITIVE_COMPLEXITY=20
SONAR_PYTHON_MAX_PARAMS=8
SONAR_PYTHON_MAX_FUNCTION_LINES=80
```

**排除文件**：`configs/exclusions-python.txt`

### Java 项目

**配置文件**：`configs/java.conf`

**特点**：
- 针对 Java 企业级开发优化
- 考虑 Spring 框架特性
- 关注继承层次和类设计

**关键配置**：
```conf
SONAR_JAVA_COGNITIVE_COMPLEXITY=25
SONAR_JAVA_MAX_PARAMS=8
SONAR_JAVA_MAX_INHERITANCE_DEPTH=5
```

**排除文件**：`configs/exclusions-java.txt`

### JavaScript/TypeScript 项目

**配置文件**：`configs/javascript.conf`

**特点**：
- 适配现代前端框架（React/Vue/Angular）
- 考虑异步编程特性
- 支持 Node.js 后端

**关键配置**：
```conf
SONAR_JS_COGNITIVE_COMPLEXITY=20
SONAR_TS_COGNITIVE_COMPLEXITY=20
SONAR_JS_MAX_PARAMS=7
```

**排除文件**：`configs/exclusions-javascript.txt`

---

## 排除文件配置

### 基本语法

```text
# 注释行以 # 开头

# 精确匹配
path/to/file.js

# 通配符
**/*.test.js          # 所有 .test.js 文件
**/node_modules/**    # node_modules 目录
src/**/temp/**        # src 下所有 temp 目录
```

### 常见排除场景

#### 1. 排除测试代码

```text
**/tests/**
**/test/**
**/*_test.py
**/*Test.java
**/*.spec.js
```

#### 2. 排除生成的代码

```text
**/generated/**
**/dist/**
**/build/**
**/target/**
```

#### 3. 排除第三方代码

```text
**/node_modules/**
**/venv/**
**/lib/**
```

#### 4. 排除配置文件

```text
**/*.config.js
**/*.yml
**/Dockerfile
```

#### 5. 排除数据文件

```text
**/*.json
**/*.xml
**/*.csv
**/*.log
```

### 排除策略建议

| 项目类型 | 排除策略 | 说明 |
|---------|---------|------|
| 新项目 | 严格排除 | 只排除必要的第三方代码和构建产物 |
| 成熟项目 | 适度排除 | 平衡扫描覆盖率和误报率 |
| 遗留代码 | 宽松排除 | 先排除大量问题代码，逐步引入 |

---

## 规则参数详解

### Cognitive Complexity（认知复杂度）

**说明**：衡量代码理解难度的指标，比圈复杂度更贴近人的认知。

**规则 ID**：
- Python: `python:S3776`
- Java: `java:S3776`
- JavaScript: `javascript:S3776`
- TypeScript: `typescript:S3776`

**计算方式**：
- +1: if, else, switch, for, while, catch, continue, break
- +1: &&, ||, ? :
- +嵌套层数: 嵌套的控制流语句

**建议值**：

| 场景 | 建议值 | 说明 |
|------|--------|------|
| 工具函数 | 10-15 | 简单逻辑 |
| 业务逻辑 | 20-25 | 中等复杂度 |
| 复杂算法 | 30-50 | 允许较高复杂度 |
| 遗留代码 | 50-100 | 逐步重构 |

**配置示例**：
```conf
SONAR_PYTHON_COGNITIVE_COMPLEXITY=25
```

### 函数参数数量

**说明**：函数参数过多会降低可读性和可维护性。

**规则 ID**：
- Python: `python:S107`
- Java: `java:S107`
- JavaScript: `javascript:S107`

**建议值**：

| 语言 | 建议值 | 说明 |
|------|--------|------|
| Python | 5-8 | 可使用 *args, **kwargs |
| Java | 5-10 | 可使用对象传递 |
| JavaScript | 5-7 | 可使用对象解构 |

**改进方法**：
1. 使用对象/字典传递参数
2. 使用建造者模式
3. 拆分函数职责

### 函数/方法行数

**说明**：函数过长难以理解和维护。

**规则 ID**：
- Python: `python:S138`
- Java: `java:S138`
- JavaScript: `javascript:S138`

**建议值**：

| 场景 | 建议值 | 说明 |
|------|--------|------|
| 工具函数 | 20-50 | 简单功能 |
| 业务逻辑 | 50-100 | 中等复杂度 |
| 特殊场景 | 100-200 | 如状态机、路由等 |

### 文件行数

**说明**：文件过大不利于模块化和维护。

**规则 ID**：
- Python: `python:S104`
- Java: `java:S104`
- JavaScript: `javascript:S104`

**建议值**：

| 语言 | 建议值 | 说明 |
|------|--------|------|
| Python | 500-1000 | 模块化组织 |
| Java | 500-1000 | 单一类文件 |
| JavaScript | 400-800 | 组件化开发 |

---

## 质量门禁配置

### 代码覆盖率

**新增代码覆盖率**：
```conf
SONAR_NEW_CODE_COVERAGE=70
```

- 说明：新增或修改的代码必须达到的测试覆盖率
- 建议值：70-80%
- 适用：增量质量控制

**整体代码覆盖率**：
```conf
SONAR_OVERALL_CODE_COVERAGE=60
```

- 说明：整个项目的测试覆盖率目标
- 建议值：60-70%
- 适用：全局质量目标

### 代码重复率

```conf
SONAR_MAX_DUPLICATED_LINES_DENSITY=3
```

- 说明：允许的代码重复比例（%）
- 建议值：3-5%
- 改进方法：提取公共方法/组件

### 技术债务比率

```conf
SONAR_NEW_TECHNICAL_DEBT_RATIO=5
```

- 说明：新增代码中技术债务占比（%）
- 建议值：5-10%
- 计算：修复问题所需时间 / 开发时间

### 问题级别限制

```conf
SONAR_FAIL_ON_SEVERITY=MAJOR
SONAR_MAX_BLOCKER_ISSUES=0
SONAR_MAX_CRITICAL_ISSUES=0
SONAR_MAX_MAJOR_ISSUES=10
```

**问题级别说明**：

| 级别 | 说明 | 示例 |
|------|------|------|
| BLOCKER | 阻塞性问题，必须立即修复 | 空指针引用、SQL 注入 |
| CRITICAL | 严重问题，应尽快修复 | 资源泄漏、安全漏洞 |
| MAJOR | 主要问题，影响质量 | 代码异味、潜在 Bug |
| MINOR | 次要问题 | 代码风格、命名规范 |
| INFO | 信息提示 | 代码建议 |

---

## 团队协作最佳实践

### 1. 配置文件管理

```bash
# 将配置文件纳入版本控制
git add sonar-rules.conf
git add exclusions.txt
git commit -m "chore: 添加代码扫描配置"
```

### 2. 团队配置统一

**选项 A：统一配置**
- 适用：小团队，单一语言
- 方式：使用同一个 `sonar-rules.conf`

**选项 B：分层配置**
- 适用：大团队，多项目
- 方式：
  ```
  configs/
    ├── team-common.conf      # 团队通用配置
    ├── backend.conf          # 后端配置
    └── frontend.conf         # 前端配置
  ```

**选项 C：项目级配置**
- 适用：多团队，差异大
- 方式：每个项目维护自己的配置

### 3. 渐进式质量提升

**阶段 1：初期引入（1-2 周）**
```bash
# 使用宽松配置，建立基线
cp configs/relaxed.conf sonar-rules.conf
```

**阶段 2：质量改进（1-2 月）**
```bash
# 修复高优先级问题后，切换到标准配置
cp configs/standard.conf sonar-rules.conf
```

**阶段 3：质量卓越（长期）**
```bash
# 新代码使用严格配置
cp configs/strict.conf sonar-rules.conf
```

### 4. CI/CD 集成

```yaml
# .gitlab-ci.yml 示例
code-scan:
  stage: test
  script:
    - cd code-scan
    - ./scan.sh $SONAR_TOKEN $CI_PROJECT_NAME
  only:
    - merge_requests
    - main
```

### 5. 代码审查规范

**扫描结果处理**：
1. ❌ Blocker/Critical：必须修复才能合并
2. ⚠️ Major：需要说明原因或修复
3. ℹ️ Minor/Info：建议修复，不强制

---

## 常见问题

### Q1: 如何处理误报？

**方案 1：排除特定文件**
```text
# 在 exclusions.txt 中添加
**/problematic-file.py
```

**方案 2：代码中添加注释抑制**
```python
# Python
def complex_function():  # NOSONAR

# Java
@SuppressWarnings("squid:S3776")
public void complexMethod() {}

// JavaScript
function complexFunction() { // NOSONAR
```

### Q2: 扫描太慢怎么办？

**优化方法**：
1. 增加排除文件，减少扫描范围
2. 排除测试代码（如果不需要）
3. 使用增量扫描（只扫描变更代码）
4. 优化 SonarQube 服务器配置

### Q3: 如何自定义规则？

**方法 1：在 SonarQube 服务器上**
1. 登录 SonarQube Web UI
2. Quality Profiles > 创建自定义 Profile
3. 激活/停用规则
4. 项目关联该 Profile

**方法 2：使用 sonar-project.properties**
```properties
# 禁用特定规则
sonar.issue.ignore.multicriteria=e1
sonar.issue.ignore.multicriteria.e1.ruleKey=python:S3776
sonar.issue.ignore.multicriteria.e1.resourceKey=**/legacy/**
```

### Q4: 不同分支使用不同配置？

```bash
# feature 分支使用宽松配置
if [ "$CI_COMMIT_BRANCH" = "main" ]; then
    cp configs/standard.conf sonar-rules.conf
else
    cp configs/relaxed.conf sonar-rules.conf
fi
```

### Q5: 如何验证配置是否生效？

```bash
# 运行扫描后查看日志
./scan.sh <token> <project>

# 查看输出中的 [CONFIG] 部分
# ✓ Python Cognitive Complexity: 25 (python:S3776)
```

---

## 更多资源

- [SonarQube 官方文档](https://docs.sonarqube.org/)
- [规则索引](https://rules.sonarsource.com/)
- [质量门禁最佳实践](https://docs.sonarqube.org/latest/user-guide/quality-gates/)
- [项目 README](../README.md)
- [代码扫描 README](./README.md)

---

**维护团队**：ScanGuard 项目组  
**最后更新**：2024年12月

