# 镜像扫描模块 🐳

使用 Trivy 工具扫描 Docker 镜像的安全漏洞。

## 📋 功能说明

- 使用 Trivy 扫描 Docker 镜像的安全漏洞
- 支持 Docker 容器模式和本地二进制模式
- 可配置阻断级别（CRITICAL, HIGH, MEDIUM, LOW, NONE）
- 自动生成 JSON 格式扫描报告（原始数据）
- **生成完整的 Markdown 格式报告**（包含详细漏洞信息和修复建议）
- **支持企业微信报告文件上传**（上传完整报告文件到企业微信群）
- 支持企业微信 Markdown 格式摘要通知
- 环境自适应（自动检测 Docker 或本地 Trivy/Python）

## 🚀 使用方法

### 基本用法

```bash
./scan.sh <镜像名称> [阻断级别] [企业微信Webhook Key]
```

### 参数说明

- `镜像名称`（必需）：要扫描的 Docker 镜像名称，例如 `nginx:latest`
- `阻断级别`（可选）：默认 `HIGH`，可选值：
  - `CRITICAL` - 仅阻断严重漏洞
  - `HIGH` - 阻断高危及以上漏洞（默认）
  - `MEDIUM` - 阻断中危及以上漏洞
  - `LOW` - 阻断所有漏洞
  - `NONE` - 不阻断，仅报告
- `企业微信Webhook Key`（可选）：企业微信 webhook 的 key 值（仅 key，不是完整 URL）

### 使用示例

#### 1. 基本扫描（仅扫描，不阻断）

```bash
./scan.sh nginx:latest NONE
```

#### 2. 扫描并阻断高危及以上漏洞（默认）

```bash
./scan.sh nginx:latest HIGH
# 或者直接使用默认值
./scan.sh nginx:latest
```

#### 3. 扫描并发送企业微信通知（使用 key）

```bash
./scan.sh nginx:latest CRITICAL "your-webhook-key-here"
```

#### 4. 使用环境变量配置 Webhook Key

```bash
# 方式1：使用 WECHAT_KEY 环境变量（推荐）
export WECHAT_KEY="your-webhook-key-here"
./scan.sh nginx:latest HIGH

# 方式2：使用 WECHAT_WEBHOOK 环境变量（完整 URL，向后兼容）
export WECHAT_WEBHOOK="https://qyapi.weixin.qq.com/cgi-bin/webhook/send?key=your-webhook-key-here"
./scan.sh nginx:latest HIGH
```

### 安全提示

⚠️ **重要**：不要在脚本中硬编码 webhook key，建议使用环境变量或命令行参数传入。

## 📊 输出说明

### 扫描报告

扫描完成后，会生成以下报告：

1. **JSON 报告**：`security-reports/scan-result.json` - 包含详细的扫描结果（原始数据）
2. **Markdown 报告**：`security-reports/{镜像名称}_{时间戳}.md` - 包含完整的格式化报告

### Markdown 报告内容

生成的 Markdown 报告包含：

- **概览统计**：按严重程度分类的漏洞统计和占比
- **详细漏洞列表**：
  - 按目标（Target）分组
  - 按严重程度排序
  - 包含包名、版本、漏洞ID、标题、描述、修复版本
  - 包含漏洞详情链接
- **修复建议**：针对发现漏洞的修复建议

### 企业微信通知

如果配置了 Webhook 地址，会：

1. **上传报告文件**：将完整的 Markdown 报告文件上传到企业微信群
2. **发送摘要消息**：发送包含以下信息的 Markdown 格式摘要：
   - 镜像名称
   - 扫描时间
   - 总漏洞数
   - 按严重程度分类的漏洞统计（危急、高危、中危、低危）
   - 报告文件名称

## 🔧 环境要求

### 必需
- Docker（推荐）或 Trivy 二进制文件

### 可选
- Python 3（用于企业微信通知，如果宿主机没有 Python，会自动使用 Docker 容器）

## 📝 工作原理

1. **检测环境**：自动检测是否安装了 Docker
2. **执行扫描**：
   - 如果检测到 Docker：使用 `aquasec/trivy:latest` 镜像进行扫描
   - 如果没有 Docker：尝试使用本地 Trivy 二进制（如果没有则自动安装）
3. **生成报告**：
   - 生成 JSON 格式的详细扫描报告（原始数据）
   - 使用 `generate_report.py` 生成 Markdown 格式的完整报告
4. **上传和通知**（如果配置了 Webhook）：
   - 将 Markdown 报告文件上传到企业微信群
   - 发送包含统计信息的摘要消息
   - 优先使用宿主机 Python 3
   - 如果宿主机没有 Python，使用 Docker 容器运行 Python 脚本
5. **返回结果**：根据阻断级别决定是否返回错误码

## ⚙️ 配置说明

### 默认 Webhook

脚本内置了默认的企业微信 Webhook 地址，如需修改，可以：

1. 通过命令行参数传递
2. 通过环境变量 `WECHAT_WEBHOOK` 设置
3. 直接修改脚本中的 `DEFAULT_WEBHOOK` 变量

## 🐛 故障排除

### 问题：无法连接到 Docker

**解决方案**：确保 Docker 服务正在运行，或使用本地 Trivy 二进制文件。

### 问题：镜像拉取失败

**解决方案**：检查网络连接，确保可以访问 Docker Hub 或私有镜像仓库。

### 问题：企业微信通知发送失败

**解决方案**：
1. 检查 Webhook 地址是否正确
2. 检查网络连接
3. 查看脚本输出的错误信息

## 📚 相关资源

- [Trivy 官方文档](https://aquasecurity.github.io/trivy/)
- [Trivy GitHub](https://github.com/aquasecurity/trivy)

