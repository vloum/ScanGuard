# 更新日志

## [v2.0.0] - 2024-12

### 🎉 重大更新：团队级配置系统

#### 新增功能

**配置系统**
- ✨ 新增 `configs/` 目录，提供多种预设配置模板
- ✨ 新增严格、标准、宽松三种严格程度模式
- ✨ 新增 Python、Java、JavaScript 等语言专用配置
- ✨ 新增多语言排除文件模板
- ✨ 支持自定义规则配置（Cognitive Complexity、函数参数、行数等）
- ✨ 支持质量门禁配置（覆盖率、重复率、技术债务等）

**文档**
- 📚 新增 `docs/TEAM_GUIDE.md` - 详细的团队使用指南
- 📚 新增 `code-scan/CONFIG_GUIDE.md` - 配置详细说明
- 📚 新增 `configs/README.md` - 配置模板说明
- 📚 更新主 `README.md`，增加配置系统介绍

**配置模板文件**
- 📄 `configs/strict.conf` - 严格模式（金融、医疗等高要求场景）
- 📄 `configs/standard.conf` - 标准模式（大多数项目推荐）
- 📄 `configs/relaxed.conf` - 宽松模式（遗留代码、快速开发）
- 📄 `configs/python.conf` - Python 项目专用配置
- 📄 `configs/java.conf` - Java 项目专用配置
- 📄 `configs/javascript.conf` - JavaScript/TypeScript 项目专用配置

**排除文件模板**
- 📄 `configs/exclusions-python.txt` - Python 项目排除规则
- 📄 `configs/exclusions-java.txt` - Java 项目排除规则
- 📄 `configs/exclusions-javascript.txt` - JavaScript 项目排除规则

#### 改进

**代码扫描**
- 🔧 优化 `scan.sh`，自动读取并应用 `sonar-rules.conf` 配置
- 🔧 移除独立的 `apply_rules.sh`，规则配置直接集成到 `scan.sh`
- 🔧 增强配置加载和应用逻辑，支持多语言规则
- 🔧 改进配置验证和错误提示

**用户体验**
- 💡 提供清晰的配置选择指南
- 💡 增加团队协作最佳实践说明
- 💡 提供多种使用场景示例
- 💡 增加 CI/CD 集成示例

#### 配置规则支持

**支持的语言**
- Python
- Java
- JavaScript/TypeScript
- Go
- C#
- PHP

**支持的规则类型**
- Cognitive Complexity（认知复杂度）
- 函数/方法参数数量
- 函数/方法行数
- 文件行数
- 类复杂度
- 继承深度
- 嵌套深度

**质量门禁指标**
- 代码覆盖率（新增代码、整体）
- 代码重复率
- 技术债务比率
- 问题级别限制
- 问题类型过滤

---

## [v1.2.0] - 2024-12

### 镜像扫描增强

**新增功能**
- ✨ 生成完整的 Markdown 格式报告
- ✨ 支持报告上传到企业微信
- ✨ 增加单元测试覆盖

**改进**
- 🔧 修复 `NONE` 阻断级别问题
- 🔧 默认阻断级别从 `CRITICAL` 改为 `HIGH`
- 🔧 优化报告格式和可读性

---

## [v1.1.0] - 2024-12

### 代码扫描优化

**新增功能**
- ✨ 支持 `sonar-rules.conf` 配置文件
- ✨ 优化 Python 代码质量（修复 linter 错误）

**改进**
- 🔧 修复 `generate_report.py` 中的重复字符串问题
- 🔧 优化规则配置加载逻辑

---

## [v1.0.0] - 2024

### 初始版本

**核心功能**
- ✅ 镜像扫描（Trivy）
- ✅ 代码扫描（SonarQube）
- ✅ 企业微信通知
- ✅ 报告生成
- ✅ 基本配置支持

---

## 升级指南

### 从 v1.x 升级到 v2.0

1. **拉取最新代码**：
   ```bash
   git pull origin main
   ```

2. **选择配置模板**：
   ```bash
   # 根据项目类型选择
   cp configs/python.conf <项目目录>/sonar-rules.conf
   cp configs/exclusions-python.txt <项目目录>/exclusions.txt
   ```

3. **查看新文档**：
   - 阅读 [TEAM_GUIDE.md](../docs/TEAM_GUIDE.md)
   - 查看 [CONFIG_GUIDE.md](code-scan/CONFIG_GUIDE.md)
   - 浏览 [configs/README.md](configs/README.md)

4. **运行扫描**：
   ```bash
   cd code-scan
   ./scan.sh <token> <project>
   ```

### 兼容性说明

- ✅ v2.0 完全兼容 v1.x 的使用方式
- ✅ 如果不使用新的配置系统，原有功能不受影响
- ✅ 建议逐步迁移到新的配置系统，以获得更好的体验

---

**维护团队**：ScanGuard 项目组

