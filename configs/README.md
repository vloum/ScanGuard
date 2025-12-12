# 配置文件说明

本目录包含各种预设的扫描配置模板，方便不同团队快速开始使用 ScanGuard。

## 📁 目录结构

```
configs/
├── README.md                      # 本文件
├── strict.conf                    # 严格模式配置
├── standard.conf                  # 标准模式配置
├── relaxed.conf                   # 宽松模式配置
├── python.conf                    # Python 项目专用
├── java.conf                      # Java 项目专用
├── javascript.conf                # JavaScript/TypeScript 项目专用
├── exclusions-python.txt          # Python 排除文件模板
├── exclusions-java.txt            # Java 排除文件模板
└── exclusions-javascript.txt      # JavaScript 排除文件模板
```

---

## 📋 配置文件说明

### 按严格程度分类

#### 1. `strict.conf` - 严格模式

**适用场景**：
- ✅ 新项目从零开始
- ✅ 金融、医疗等安全性要求高的行业
- ✅ 核心基础设施代码
- ✅ 对代码质量要求极高的项目

**特点**：
- Cognitive Complexity: 15
- 函数参数最多: 5
- 测试覆盖率要求: 80%
- 不允许任何 Blocker/Critical 问题

**使用方法**：
```bash
cp configs/strict.conf sonar-rules.conf
```

---

#### 2. `standard.conf` - 标准模式 ⭐ 推荐

**适用场景**：
- ✅ 大多数商业项目
- ✅ 团队协作开发项目
- ✅ 中等规模的应用
- ✅ 平衡质量和开发效率的项目

**特点**：
- Cognitive Complexity: 25
- 函数参数最多: 8
- 测试覆盖率要求: 70%
- 实用平衡的质量标准

**使用方法**：
```bash
cp configs/standard.conf sonar-rules.conf
```

---

#### 3. `relaxed.conf` - 宽松模式

**适用场景**：
- ✅ 遗留代码系统
- ✅ 初次引入代码扫描的项目
- ✅ 快速原型开发
- ✅ 复杂业务逻辑较多的项目

**特点**：
- Cognitive Complexity: 50
- 函数参数最多: 12
- 测试覆盖率要求: 50%
- 重点关注严重安全漏洞

**使用方法**：
```bash
cp configs/relaxed.conf sonar-rules.conf
```

---

### 按语言分类

#### 4. `python.conf` - Python 项目

**适用场景**：
- 纯 Python 项目
- Django/Flask/FastAPI Web 应用
- 数据科学/机器学习项目
- Python 微服务

**特点**：
- 针对 Python 特性优化
- 考虑 PEP8 编码规范
- 适配主流 Python 框架

**使用方法**：
```bash
cp configs/python.conf sonar-rules.conf
cp configs/exclusions-python.txt exclusions.txt
```

---

#### 5. `java.conf` - Java 项目

**适用场景**：
- Spring Boot/Spring Cloud 应用
- Java EE 企业应用
- Android 应用
- Java 微服务

**特点**：
- 针对 Java 企业级开发优化
- 考虑 Spring 框架特性
- 关注继承层次和类设计

**使用方法**：
```bash
cp configs/java.conf sonar-rules.conf
cp configs/exclusions-java.txt exclusions.txt
```

---

#### 6. `javascript.conf` - JavaScript/TypeScript 项目

**适用场景**：
- React/Vue/Angular 前端应用
- Node.js 后端服务
- TypeScript 项目
- 全栈 JavaScript 应用

**特点**：
- 针对现代 JavaScript/TypeScript 优化
- 考虑前端框架特性
- 适配异步编程模式

**使用方法**：
```bash
cp configs/javascript.conf sonar-rules.conf
cp configs/exclusions-javascript.txt exclusions.txt
```

---

## 📄 排除文件模板

### `exclusions-python.txt`

Python 项目的扫描排除配置，包括：
- Python 编译缓存（`__pycache__`、`*.pyc`）
- 虚拟环境（`venv/`、`.venv/`）
- Django/Flask 特定文件
- 测试文件和覆盖率报告
- IDE 配置文件

### `exclusions-java.txt`

Java 项目的扫描排除配置，包括：
- Maven/Gradle 构建输出（`target/`、`build/`）
- IDE 输出目录（`out/`、`bin/`）
- 生成的代码（`generated/`）
- 测试文件
- 静态资源

### `exclusions-javascript.txt`

JavaScript/TypeScript 项目的扫描排除配置，包括：
- 依赖包（`node_modules/`）
- 构建输出（`dist/`、`build/`）
- 框架特定目录（`.next/`、`.nuxt/`）
- 测试文件和覆盖率报告
- 配置文件

---

## 🚀 快速开始

### 场景 1：Python 后端项目

```bash
# 1. 复制配置
cp configs/python.conf /path/to/your/project/sonar-rules.conf
cp configs/exclusions-python.txt /path/to/your/project/exclusions.txt

# 2. 根据需要调整配置
cd /path/to/your/project
vim sonar-rules.conf

# 3. 运行扫描
cd /path/to/ScanGuard/code-scan
./scan.sh <SONAR_TOKEN> <PROJECT_KEY>
```

### 场景 2：React 前端项目

```bash
# 1. 复制配置
cp configs/javascript.conf /path/to/your/project/sonar-rules.conf
cp configs/exclusions-javascript.txt /path/to/your/project/exclusions.txt

# 2. 调整配置（可选）
cd /path/to/your/project
vim sonar-rules.conf

# 3. 运行扫描
cd /path/to/ScanGuard/code-scan
./scan.sh <SONAR_TOKEN> <PROJECT_KEY>
```

### 场景 3：Spring Boot 项目

```bash
# 1. 复制配置
cp configs/java.conf /path/to/your/project/sonar-rules.conf
cp configs/exclusions-java.txt /path/to/your/project/exclusions.txt

# 2. 调整配置
cd /path/to/your/project
vim sonar-rules.conf

# 3. 运行扫描
cd /path/to/ScanGuard/code-scan
./scan.sh <SONAR_TOKEN> <PROJECT_KEY>
```

---

## 🔧 自定义配置

### 基于现有模板自定义

```bash
# 1. 复制最接近的模板
cp configs/standard.conf my-custom.conf

# 2. 修改配置
vim my-custom.conf
# 调整各项参数

# 3. 使用自定义配置
cp my-custom.conf /path/to/your/project/sonar-rules.conf
```

### 混合配置

对于多语言项目，可以混合多个配置：

```bash
# 1. 从标准配置开始
cp configs/standard.conf sonar-rules.conf

# 2. 添加 Python 规则
cat configs/python.conf | grep "SONAR_PYTHON_" >> sonar-rules.conf

# 3. 添加 Java 规则
cat configs/java.conf | grep "SONAR_JAVA_" >> sonar-rules.conf

# 4. 手动调整和去重
vim sonar-rules.conf
```

---

## 📊 配置对比表

### 严格程度对比

| 配置项 | Strict | Standard | Relaxed |
|-------|--------|----------|---------|
| Cognitive Complexity | 15 | 25 | 50 |
| 函数参数数量 | 5 | 8 | 12 |
| 函数行数 | 50 | 100 | 200 |
| 文件行数 | 500 | 800 | 1500 |
| 测试覆盖率 | 80% | 70% | 50% |
| 允许 Major 问题 | 5 | 10 | 50 |

### 语言配置对比

| 配置项 | Python | Java | JavaScript |
|-------|--------|------|------------|
| Cognitive Complexity | 20 | 25 | 20 |
| 函数参数数量 | 8 | 8 | 7 |
| 函数行数 | 80 | 100 | 80 |
| 文件行数 | 800 | 1000 | 600 |
| 特殊规则 | 类属性数量 | 继承深度 | 嵌套深度 |

---

## 💡 选择建议

### 如何选择配置？

回答以下问题帮助你选择：

1. **项目阶段**：
   - 新项目 → `strict.conf` 或 `standard.conf`
   - 成熟项目 → `standard.conf`
   - 遗留代码 → `relaxed.conf`

2. **主要语言**：
   - 纯 Python → `python.conf`
   - 纯 Java → `java.conf`
   - 纯 JS/TS → `javascript.conf`
   - 多语言 → `standard.conf` + 自定义

3. **团队经验**：
   - 高级团队 → `strict.conf`
   - 中级团队 → `standard.conf` ⭐
   - 初级团队 → `relaxed.conf`

4. **行业要求**：
   - 金融/医疗 → `strict.conf`
   - 互联网 → `standard.conf`
   - 游戏/原型 → `relaxed.conf`

### 配置演进路径

```
遗留代码项目：
relaxed.conf (1 月) → standard.conf (3 月) → strict.conf (6 月+)

新项目：
standard.conf (初期) → strict.conf (成熟期)

快速迭代项目：
relaxed.conf (持续) → 逐步收紧规则
```

---

## 📚 更多资源

- [配置详细指南](../code-scan/CONFIG_GUIDE.md)
- [团队使用指南](../docs/TEAM_GUIDE.md)
- [项目 README](../README.md)
- [代码扫描文档](../code-scan/README.md)

---

## ❓ 常见问题

**Q: 可以同时使用多个配置文件吗？**  
A: 不建议。建议选择一个基础配置，然后根据需要自定义调整。

**Q: 配置文件可以放在项目子目录吗？**  
A: 不可以。`sonar-rules.conf` 和 `exclusions.txt` 必须放在项目根目录。

**Q: 如何知道配置是否生效？**  
A: 运行扫描时，查看输出中的 `[CONFIG]` 部分，会显示加载的配置信息。

**Q: 配置文件支持注释吗？**  
A: 支持。以 `#` 开头的行会被忽略。

**Q: 可以只配置某一种语言的规则吗？**  
A: 可以。只配置需要的语言规则，其他语言会使用 SonarQube 默认配置。

---

**维护团队**：ScanGuard 项目组  
**最后更新**：2024年12月

