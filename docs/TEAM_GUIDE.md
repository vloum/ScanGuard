# ScanGuard 团队使用指南

## 📋 目录

- [简介](#简介)
- [快速开始](#快速开始)
- [团队使用场景](#团队使用场景)
- [配置选择指南](#配置选择指南)
- [不同角色的使用方法](#不同角色的使用方法)
- [团队协作流程](#团队协作流程)
- [常见使用场景](#常见使用场景)
- [最佳实践](#最佳实践)
- [FAQ](#faq)

---

## 简介

ScanGuard 是一个团队级的代码质量和安全扫描工具，支持：

✅ **多语言支持**：Python、Java、JavaScript/TypeScript、Go、C#、PHP 等  
✅ **灵活配置**：严格、标准、宽松三种模式  
✅ **团队协作**：统一的配置管理和质量标准  
✅ **CI/CD 集成**：无缝接入 GitLab/Jenkins/GitHub Actions  
✅ **企微通知**：扫描结果自动推送到企业微信

---

## 快速开始

### 第一步：克隆项目

```bash
git clone <repo-url> ScanGuard
cd ScanGuard
```

### 第二步：选择配置

根据你的项目选择合适的配置模板：

```bash
# Python 项目
cp configs/python.conf sonar-rules.conf
cp configs/exclusions-python.txt exclusions.txt

# Java 项目
cp configs/java.conf sonar-rules.conf
cp configs/exclusions-java.txt exclusions.txt

# JavaScript/TypeScript 项目
cp configs/javascript.conf sonar-rules.conf
cp configs/exclusions-javascript.txt exclusions.txt
```

### 第三步：运行扫描

```bash
# 镜像扫描
cd image-scan
./scan.sh <image-name> [SEVERITY]

# 代码扫描
cd code-scan
./scan.sh <sonar-token> [project-key]
```

---

## 团队使用场景

### 场景 1：后端团队（Python/Django）

**团队规模**：5-10 人  
**项目特点**：Web API、数据处理、定时任务

**推荐配置**：
```bash
cp configs/python.conf sonar-rules.conf
cp configs/exclusions-python.txt exclusions.txt

# 根据需要调整
vim sonar-rules.conf
# SONAR_PYTHON_COGNITIVE_COMPLEXITY=25
# SONAR_PYTHON_MAX_PARAMS=8
```

**排除配置调整**：
```text
# exclusions.txt 中保留
**/migrations/**      # Django migrations
**/tests/**           # 测试代码
**/manage.py          # Django 管理脚本
```

### 场景 2：前端团队（React/Vue）

**团队规模**：3-8 人  
**项目特点**：SPA 应用、组件化开发

**推荐配置**：
```bash
cp configs/javascript.conf sonar-rules.conf
cp configs/exclusions-javascript.txt exclusions.txt

# 调整配置
vim sonar-rules.conf
# SONAR_JS_COGNITIVE_COMPLEXITY=20
# SONAR_JS_MAX_FUNCTION_LINES=80
```

**排除配置调整**：
```text
# exclusions.txt 中保留
**/node_modules/**
**/*.spec.js          # Jest 测试
**/*.test.tsx         # 测试文件
**/dist/**           # 构建输出
```

### 场景 3：Java 团队（Spring Boot）

**团队规模**：8-15 人  
**项目特点**：微服务架构、企业应用

**推荐配置**：
```bash
cp configs/java.conf sonar-rules.conf
cp configs/exclusions-java.txt exclusions.txt

# 调整配置
vim sonar-rules.conf
# SONAR_JAVA_COGNITIVE_COMPLEXITY=25
# SONAR_JAVA_MAX_PARAMS=10
```

**排除配置调整**：
```text
# exclusions.txt 中可选排除
# **/entity/**        # 简单实体类可以不扫描
# **/dto/**           # DTO 类
**/target/**          # Maven 构建产物
```

### 场景 4：全栈团队（混合项目）

**团队规模**：10-20 人  
**项目特点**：前后端分离，多种语言

**推荐配置**：
```bash
# 使用标准配置作为基础
cp configs/standard.conf sonar-rules.conf

# 同时配置多语言规则
vim sonar-rules.conf
# Python 规则
# Java 规则
# JavaScript 规则
```

**目录结构**：
```
project/
├── backend/           # 后端代码（Python/Java）
├── frontend/          # 前端代码（React/Vue）
├── sonar-rules.conf   # 统一规则配置
└── exclusions.txt     # 统一排除配置
```

---

## 配置选择指南

### 按项目阶段选择

| 项目阶段 | 推荐配置 | 理由 |
|---------|---------|------|
| **初创阶段**（0-3 个月） | `relaxed.conf` | 快速开发，减少阻碍 |
| **成长阶段**（3-12 个月） | `standard.conf` | 平衡质量和效率 |
| **成熟阶段**（12 个月+） | `strict.conf` | 高质量标准 |
| **维护阶段**（遗留代码） | `relaxed.conf` | 逐步改进 |

### 按团队成熟度选择

| 团队成熟度 | 推荐配置 | 说明 |
|-----------|---------|------|
| **初级团队** | `relaxed.conf` | 减少学习曲线 |
| **中级团队** | `standard.conf` | 实用平衡 ⭐ |
| **高级团队** | `strict.conf` | 追求卓越 |

### 按行业选择

| 行业 | 推荐配置 | 关注点 |
|------|---------|--------|
| **金融** | `strict.conf` | 安全性、稳定性 |
| **医疗** | `strict.conf` | 合规性、可靠性 |
| **互联网** | `standard.conf` | 平衡效率和质量 |
| **游戏** | `relaxed.conf` | 快速迭代 |
| **工具软件** | `standard.conf` | 通用标准 |

---

## 不同角色的使用方法

### 开发人员

**日常开发流程**：

1. **提交前本地扫描**：
   ```bash
   cd code-scan
   ./scan.sh <token> <project>
   ```

2. **查看扫描结果**：
   - 查看终端输出
   - 访问 SonarQube Web UI
   - 查看企微通知

3. **修复问题**：
   - 优先修复 Blocker/Critical
   - Major 问题需要评估
   - Minor 问题可以延后

**IDE 集成**：

安装 SonarLint 插件，实时查看代码问题：

```bash
# VS Code
ext install SonarSource.sonarlint-vscode

# IntelliJ IDEA
# Settings > Plugins > 搜索 SonarLint
```

### 项目负责人

**配置管理**：

1. **初始化项目配置**：
   ```bash
   # 选择合适的配置模板
   cp configs/standard.conf sonar-rules.conf
   cp configs/exclusions-python.txt exclusions.txt
   
   # 提交到版本库
   git add sonar-rules.conf exclusions.txt
   git commit -m "chore: 添加代码扫描配置"
   ```

2. **定期审查配置**：
   - 每季度审查一次配置
   - 根据团队反馈调整阈值
   - 逐步提升质量标准

3. **监控团队质量指标**：
   - 登录 SonarQube 查看项目 Dashboard
   - 关注技术债务趋势
   - 跟踪代码覆盖率

### 技术经理

**质量管理**：

1. **设定质量目标**：
   ```conf
   # 在 sonar-rules.conf 中设定目标
   SONAR_NEW_CODE_COVERAGE=75        # 新代码覆盖率目标
   SONAR_MAX_MAJOR_ISSUES=10         # 允许的 Major 问题数
   ```

2. **跨项目质量对比**：
   - 使用 SonarQube Portfolio 功能
   - 定期生成质量报告
   - 识别需要改进的项目

3. **推动质量改进**：
   - 组织代码审查会议
   - 分享最佳实践
   - 设置质量改进 OKR

### DevOps 工程师

**CI/CD 集成**：

1. **GitLab CI 配置**：
   ```yaml
   # .gitlab-ci.yml
   stages:
     - build
     - test
     - scan
   
   code-scan:
     stage: scan
     image: sonarsource/sonar-scanner-cli:latest
     script:
       - cd code-scan
       - ./scan.sh $SONAR_TOKEN $CI_PROJECT_NAME
     allow_failure: false  # 扫描失败则构建失败
     only:
       - merge_requests
       - main
   ```

2. **Jenkins Pipeline**：
   ```groovy
   stage('Code Scan') {
       steps {
           sh '''
               cd code-scan
               ./scan.sh $SONAR_TOKEN $PROJECT_KEY
           '''
       }
   }
   ```

3. **GitHub Actions**：
   ```yaml
   name: Code Scan
   on: [push, pull_request]
   jobs:
     scan:
       runs-on: ubuntu-latest
       steps:
         - uses: actions/checkout@v2
         - name: Run SonarQube Scan
           run: |
             cd code-scan
             ./scan.sh ${{ secrets.SONAR_TOKEN }} ${{ github.repository }}
   ```

---

## 团队协作流程

### 流程 1：功能开发流程

```
1. 开发人员 → 创建功能分支
   ├─ git checkout -b feature/new-feature
   └─ 开发功能

2. 开发人员 → 本地测试（可选）
   ├─ cd code-scan
   └─ ./scan.sh <token> <project>

3. 开发人员 → 提交代码
   ├─ git add .
   ├─ git commit -m "feat: 添加新功能"
   └─ git push origin feature/new-feature

4. CI/CD → 自动扫描
   ├─ 运行代码扫描
   ├─ 运行单元测试
   └─ 生成扫描报告

5. 代码审查 → 查看扫描结果
   ├─ 查看 SonarQube 报告
   ├─ 审查新增问题
   └─ 决定是否合并

6. 合并代码 → 完成
```

### 流程 2：Bug 修复流程

```
1. 发现 Bug → 创建 Issue

2. 开发人员 → 修复 Bug
   ├─ git checkout -b bugfix/fix-xxx
   └─ 修复代码

3. 本地验证 → 运行扫描
   ├─ 确保没有引入新问题
   └─ 验证修复效果

4. 提交和合并 → 完成流程
```

### 流程 3：代码重构流程

```
1. 识别重构目标
   ├─ SonarQube 中发现高复杂度代码
   └─ 技术债务较高的模块

2. 制定重构计划
   ├─ 评估重构范围
   └─ 制定分步计划

3. 执行重构
   ├─ 保持功能不变
   ├─ 增加测试覆盖
   └─ 运行扫描验证改进

4. 验证效果
   ├─ 对比重构前后指标
   └─ 确认技术债务下降
```

---

## 常见使用场景

### 场景 A：首次引入代码扫描

**步骤**：

1. **使用宽松配置建立基线**：
   ```bash
   cp configs/relaxed.conf sonar-rules.conf
   ./scan.sh <token> <project>
   ```

2. **导出基线报告**：
   - 记录当前问题数量
   - 识别高优先级问题

3. **制定改进计划**：
   - 优先修复 Blocker/Critical
   - 逐步降低 Major 问题

4. **逐步收紧规则**：
   - 1 个月后切换到 `standard.conf`
   - 3 个月后考虑 `strict.conf`

### 场景 B：处理遗留代码

**策略**：

1. **双轨制管理**：
   ```bash
   # 遗留代码目录（宽松）
   **/legacy/**
   
   # 新代码（严格）
   **/new-feature/**
   ```

2. **设置排除规则**：
   ```text
   # exclusions.txt
   **/legacy/**          # 暂时排除遗留代码
   ```

3. **渐进式改进**：
   - 每个迭代修复一部分遗留问题
   - 逐步将遗留代码移出排除列表

### 场景 C：多团队协作

**方案 1：统一配置**

```bash
# 所有团队使用相同配置
cp configs/standard.conf sonar-rules.conf
```

**优点**：统一标准，易于管理  
**缺点**：可能不适合所有团队

**方案 2：分层配置**

```
configs/
├── common.conf           # 公共配置
├── backend-team.conf     # 后端团队
├── frontend-team.conf    # 前端团队
└── mobile-team.conf      # 移动端团队
```

**优点**：灵活适配各团队  
**缺点**：需要维护多份配置

### 场景 D：紧急修复（跳过扫描）

**不推荐但必要时**：

```bash
# 环境变量方式跳过扫描
SKIP_SCAN=true git push

# 或在 CI 配置中
code-scan:
  script: ./scan.sh <token>
  allow_failure: true  # 允许扫描失败
  only:
    - main
  except:
    variables:
      - $HOTFIX == "true"
```

**注意**：事后必须补充扫描和修复

---

## 最佳实践

### ✅ DO（推荐做法）

1. **配置纳入版本控制**：
   ```bash
   git add sonar-rules.conf exclusions.txt
   ```

2. **定期审查和更新配置**：
   - 每季度审查一次
   - 根据团队反馈调整

3. **在 IDE 中安装 SonarLint**：
   - 实时反馈代码问题
   - 开发阶段就修复问题

4. **设置合理的质量门禁**：
   - 不允许 Blocker/Critical
   - Major 问题数量限制

5. **关注新增代码质量**：
   - 新代码使用更严格标准
   - 技术债务不增加原则

### ❌ DON'T（不推荐做法）

1. **不要频繁调整配置**：
   - 避免每周修改阈值
   - 保持配置稳定性

2. **不要过度排除代码**：
   - 排除应有充分理由
   - 定期审查排除列表

3. **不要忽略安全问题**：
   - 安全漏洞必须立即修复
   - 不要降低安全标准

4. **不要盲目追求 100% 覆盖率**：
   - 关注测试质量而非数量
   - 80% 覆盖率是合理目标

5. **不要因扫描阻碍开发**：
   - 配置过于严格会降低效率
   - 平衡质量和速度

---

## FAQ

### Q1: 扫描需要多长时间？

**答案**：取决于项目大小

- 小项目（< 10k 行）：1-2 分钟
- 中型项目（10k-50k 行）：3-5 分钟
- 大型项目（50k-200k 行）：5-15 分钟
- 超大项目（> 200k 行）：15-30 分钟

**优化建议**：
- 合理配置排除文件
- 使用增量扫描
- 仅扫描变更代码（MR 时）

### Q2: 如何处理扫描失败？

**失败类型 1：配置错误**

```bash
# 检查 token 是否正确
echo $SONAR_TOKEN

# 检查配置文件格式
cat sonar-rules.conf
```

**失败类型 2：超过问题阈值**

```bash
# 查看扫描报告
cat code-scan-report.md

# 修复问题或调整阈值
vim sonar-rules.conf
```

**失败类型 3：网络问题**

```bash
# 测试 SonarQube 连接
curl -u $SONAR_TOKEN: $SONAR_HOST/api/system/status
```

### Q3: 不同语言可以共存吗？

**答案**：可以！

```conf
# sonar-rules.conf 中配置所有语言
SONAR_PYTHON_COGNITIVE_COMPLEXITY=25
SONAR_JAVA_COGNITIVE_COMPLEXITY=25
SONAR_JS_COGNITIVE_COMPLEXITY=20
```

SonarQube 会自动识别项目中的语言并应用相应规则。

### Q4: 如何在团队中推广？

**建议步骤**：

1. **小范围试点**（1-2 周）
   - 选择 1-2 个项目试用
   - 收集反馈和问题

2. **培训和宣讲**（1 周）
   - 演示工具使用
   - 讲解配置方法
   - 分享最佳实践

3. **逐步推广**（1-2 月）
   - 每周接入 2-3 个项目
   - 提供技术支持
   - 解决遇到的问题

4. **制度化**（长期）
   - 纳入开发流程
   - 设置质量要求
   - 定期审查和改进

### Q5: 团队成员不认可怎么办？

**常见反对意见及应对**：

| 反对意见 | 应对方法 |
|---------|---------|
| "扫描太慢" | 优化配置，增量扫描 |
| "误报太多" | 调整规则，合理排除 |
| "阻碍开发" | 使用宽松配置，逐步提升 |
| "看不懂报告" | 培训和文档支持 |
| "没有时间修复" | 设置合理阈值，允许技术债务 |

**关键**：
- 展示价值（发现的真实 Bug）
- 提供支持（培训和文档）
- 灵活配置（适应团队节奏）

---

## 联系和支持

**技术支持**：<your-email@company.com>  
**项目地址**：<repo-url>  
**文档地址**：<docs-url>

**相关文档**：
- [项目 README](README.md)
- [配置指南](code-scan/CONFIG_GUIDE.md)
- [代码扫描文档](code-scan/README.md)
- [镜像扫描文档](image-scan/README.md)

---

**ScanGuard 团队** | 让代码质量成为团队的竞争力

