# 代码扫描模块 📝

使用 SonarQube 进行代码质量分析和安全漏洞检测。

## 📋 功能说明

- 使用 SonarQube 进行代码质量分析
- 支持多种编程语言（Java, Python, JavaScript, Go, TypeScript 等）
- 自动检测项目类型和编译目录
- 生成详细的 Markdown 格式报告
- 支持企业微信报告上传和通知
- 历史报告索引和管理
- 可配置扫描排除规则

## 🚀 快速开始

### 1. 启动 SonarQube 服务

```bash
docker-compose up -d
```

等待服务启动后，访问 http://localhost:9000 进行初始配置。

**默认配置：**
- 用户名：`admin`
- 密码：`admin`（首次登录需要修改）
- 数据库：PostgreSQL（自动配置）

### 2. 获取 SonarQube Token

1. 登录 SonarQube
2. 进入 **My Account** > **Security**
3. 生成新的 Token（建议命名为项目名称）

### 3. 执行代码扫描

```bash
./scan.sh <SonarQube_Token> [项目Key] [输出文件] [企业微信Key]
```

## 📖 详细使用说明

### 基本用法

#### 方式1：通过命令行参数

```bash
./scan.sh sqa_xxxxx my-project 代码审查报告.md webhook_key
```

#### 方式2：通过环境变量

```bash
export SONAR_TOKEN=sqa_xxxxx
export SONAR_PROJECT=my-project
export SONAR_HOST=http://localhost:9000
export WECHAT_KEY=webhook_key
./scan.sh
```

### 参数说明

- `SonarQube_Token`（必需）：SonarQube 认证 Token
- `项目Key`（可选）：SonarQube 项目 Key，默认从环境变量 `SONAR_PROJECT` 读取
- `输出文件`（可选）：报告输出文件名，默认 `代码审查报告.md`
- `企业微信Key`（可选）：企业微信 Webhook Key，用于上传报告
- `扫描目录`（可选）：要扫描的目录路径，默认为当前目录
- `SonarQube服务器地址`（可选）：SonarQube 服务器地址，默认从环境变量 `SONAR_HOST` 读取或使用 `http://localhost:9000`

### 环境变量配置

| 变量名 | 说明 | 默认值 |
|--------|------|--------|
| `SONAR_HOST` | SonarQube 服务器地址 | `http://localhost:9000` |
| `SONAR_PROJECT` | 项目 Key | `audit-backend` |
| `SONAR_TOKEN` | SonarQube Token | 无（必须提供） |
| `WECHAT_KEY` | 企业微信 Webhook Key | 无（可选） |
| `OUTPUT_FILE` | 输出文件名 | `代码审查报告.md` |

### 使用示例

#### 1. 基本扫描（仅生成报告）

```bash
export SONAR_TOKEN=sqa_xxxxx
export SONAR_PROJECT=my-project
./scan.sh
```

#### 2. 指定输出文件

```bash
./scan.sh sqa_xxxxx my-project my-report.md
```

#### 3. 发送到企业微信

```bash
./scan.sh sqa_xxxxx my-project 代码审查报告.md webhook_key
```

#### 4. 使用远程 SonarQube 服务器

```bash
export SONAR_HOST=https://sonar.example.com
export SONAR_TOKEN=sqa_xxxxx
export SONAR_PROJECT=my-project
./scan.sh
```

## 📊 报告说明

### 报告内容

生成的报告包含以下内容：

1. **概览统计**
   - Bugs 数量
   - 安全漏洞数量
   - 代码异味数量
   - 测试覆盖率
   - 重复代码比例

2. **按严重程度统计**
   - BLOCKER（阻塞）
   - CRITICAL（严重）
   - MAJOR（主要）
   - MINOR（次要）
   - INFO（信息）

3. **详细问题列表**
   - 按文件分组
   - 按严重程度排序
   - 包含问题描述、规则信息、修复建议
   - 包含 SonarQube 链接

### 报告位置

- **当前目录**：`代码审查报告.md`（或指定的文件名）
- **历史报告**：`reports/` 目录下，文件名格式：`{项目Key}_{时间戳}_{任务ID}.md`
- **报告索引**：`reports/README.md` 和 `reports/index.json`

## 🔧 配置说明

### SonarQube 服务配置

编辑 `docker-compose.yml` 可以修改：

- 数据库密码
- 服务端口
- 数据存储路径

### 扫描排除规则

编辑 `exclusions.txt` 可以配置需要排除的文件和目录。

**格式**：每行一个排除规则，支持通配符

**示例：**
```
**/__pycache__/**
**/node_modules/**
**/tests/**
**/.git/**
```

### SonarQube 规则配置

#### 方式1：使用规则配置文件（推荐）⭐

在项目根目录创建 `sonar-rules.conf` 文件，配置规则阈值。

**步骤：**
1. 复制示例配置文件：
   ```bash
   cp code-scan/sonar-rules.conf ./sonar-rules.conf
   ```

2. 编辑配置文件，修改规则阈值：
   ```bash
   # 修改 Cognitive Complexity 阈值（默认 15）
   SONAR_PYTHON_COGNITIVE_COMPLEXITY=25
   
   # 修改函数参数数量阈值（默认 7）
   SONAR_PYTHON_MAX_PARAMS=10
   ```

3. 运行扫描，脚本会自动读取配置文件并尝试应用规则配置：
   ```bash
   # 使用环境变量（推荐）
   export SONAR_HOST="http://your-sonarqube-server:9000"
   ./scan.sh <token> <project>
   
   # 或使用命令行参数
   ./scan.sh <token> <project> [output] [wechat_key] [scan_dir] [sonar_host]
   ```

**配置文件说明：**
- 文件位置：项目根目录下的 `sonar-rules.conf`
- 格式：`KEY=VALUE`，每行一个配置
- 支持注释：以 `#` 开头的行会被忽略
- 参考 `code-scan/sonar-rules.conf` 查看所有可配置项

**常用配置示例：**
```conf
# Cognitive Complexity 阈值（默认 15）
# 对于复杂业务逻辑，建议设置为 20-30，甚至更高（如 100）
SONAR_PYTHON_COGNITIVE_COMPLEXITY=100

# 函数参数数量阈值（默认 7）
SONAR_PYTHON_MAX_PARAMS=10

# 文件复杂度阈值
SONAR_PYTHON_FILE_COMPLEXITY=200
```

**自动配置：**
扫描脚本会自动尝试将规则配置应用到 SonarQube 服务器：
- 读取 `sonar-rules.conf` 配置文件
- 自动获取项目的 Quality Profile
- 通过 API 配置规则参数（如 Cognitive Complexity 阈值）
- 如果 API 配置失败，会显示提示信息，可手动在 Web UI 中配置

#### 方式2：在 SonarQube 服务器上配置（全局配置）⭐

在 SonarQube 服务器上配置规则，适用于所有项目。

**步骤：**
1. 登录 SonarQube Web UI
2. 进入 **Quality Profiles** > 选择你的 Profile（如 Sonar way）
3. 找到对应的规则：
   - `python:S3776` - Cognitive Complexity
   - `python:S107` - 函数参数数量
4. 点击规则，修改 **Threshold** 参数
5. 保存配置

**修改 Cognitive Complexity 阈值：**
- 默认值：15
- 建议值：20-30（根据项目复杂度调整）
- 对于复杂业务逻辑，可以设置为 30 或更高

#### 方式3：使用 sonar-project.properties 文件

在项目根目录创建 `sonar-project.properties` 文件。

**示例：**
```properties
# 项目配置
sonar.projectKey=my-project
sonar.sources=.

# 排除文件
sonar.exclusions=**/__pycache__/**,**/tests/**

# 注意：规则阈值需要在 SonarQube 服务器上配置
```

参考 `sonar-project.properties.example` 文件获取完整示例。

#### 配置优先级

1. **SonarQube 服务器 Quality Profile**（最高优先级）
2. **项目级别的 sonar-project.properties**
3. **项目级别的 sonar-rules.conf**（脚本会读取并提示）
4. **环境变量**

**推荐做法：**
- 在 SonarQube 服务器上配置全局规则（方式2）
- 使用 `sonar-rules.conf` 记录项目特定的规则配置（方式1）
- 两种方式结合使用，既保证一致性，又支持项目特定调整

### 项目类型检测

脚本会自动检测以下项目类型：

- **Maven 项目**：检测 `pom.xml`，查找 `target/classes`
- **Gradle 项目**：检测 `build.gradle`，查找 `build/classes`
- **Python 项目**：检测 `.py` 文件
- **Node.js 项目**：检测 `package.json`，排除 `node_modules`
- **Go 项目**：检测 `.go` 文件

### 多模块项目支持

对于多模块 Maven 项目，脚本会：

1. 自动检测项目根目录
2. 识别子模块
3. 编译指定模块
4. 扫描指定模块

## 🔐 安全注意事项

1. **Token 安全**：
   - 不要将 Token 提交到代码仓库
   - 使用环境变量或密钥管理工具
   - 定期轮换 Token

2. **报告文件**：
   - 报告可能包含敏感信息
   - 不要将报告提交到公共仓库
   - 妥善保管历史报告

3. **网络访问**：
   - 确保可以访问 SonarQube 服务器
   - 如果使用本地 SonarQube，确保 Docker 网络配置正确

## 🐛 故障排除

### 问题：无法连接到 SonarQube

**解决方案**：
1. 检查 SonarQube 服务是否运行：`docker-compose ps`
2. 检查服务地址是否正确：`curl http://localhost:9000/api/system/status`
3. 检查网络连接和防火墙设置

### 问题：Token 认证失败

**解决方案**：
1. 检查 Token 是否正确
2. 确认 Token 有足够的权限
3. 检查 Token 是否过期

### 问题：扫描失败（Java 项目）

**解决方案**：
1. 确保项目已编译：`mvn compile` 或 `./gradlew compileJava`
2. 检查编译输出目录是否存在
3. 对于多模块项目，确保编译了整个项目

### 问题：报告生成失败

**解决方案**：
1. 检查 Python 脚本是否存在：`ls -la generate_report.py`
2. 检查网络连接（如果需要下载脚本）
3. 查看脚本输出的错误信息

### 问题：企业微信上传失败

**解决方案**：
1. 检查 Webhook Key 是否正确
2. 检查文件大小（企业微信限制文件大小）
3. 检查网络连接

## 📚 相关资源

- [SonarQube 官方文档](https://docs.sonarqube.org/)
- [SonarQube Scanner 文档](https://docs.sonarqube.org/latest/analysis/scan/sonarscanner/)
- [SonarQube GitHub](https://github.com/SonarSource/sonarqube)

## 💡 最佳实践

1. **定期扫描**：建议在 CI/CD 流程中集成代码扫描
2. **修复优先级**：优先修复 BLOCKER 和 CRITICAL 级别的问题
3. **代码审查**：结合代码审查流程，确保问题及时修复
4. **历史追踪**：定期查看历史报告，跟踪代码质量趋势
5. **团队协作**：使用企业微信通知，及时分享扫描结果

