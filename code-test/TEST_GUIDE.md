# 测试执行指南

## 📋 测试前准备

### 1. 启动 SonarQube 服务

```bash
cd code-scan
docker-compose up -d
```

等待约 1-2 分钟，服务启动完成。

### 2. 访问 SonarQube Web UI

打开浏览器访问：http://localhost:9000

- **默认账号**：admin
- **默认密码**：admin
- 首次登录会要求修改密码

### 3. 生成 SonarQube Token

1. 登录后，点击右上角头像
2. 选择 **My Account** > **Security**
3. 在 **Generate Tokens** 部分：
   - Name: `ScanGuard-Test`
   - Type: `User Token`
   - Expires in: `30 days`
4. 点击 **Generate**
5. 复制生成的 Token（格式：`sqp_xxxxxxxxxxxxxx` 或 `sqa_xxxxxxxxxxxxxx`）

### 4. 设置环境变量

```bash
export SONAR_TOKEN="你的_Token_值"
```

---

## 🚀 运行测试

### 方式 1：批量测试所有项目（推荐）

```bash
cd code-test
./run_all_tests.sh $SONAR_TOKEN
```

这将自动扫描所有测试项目：
- python-demo
- java-demo
- javascript-demo
- go-demo
- mixed-demo

### 方式 2：单独测试每个项目

```bash
cd code-scan

# 测试 Python 项目
./scan.sh $SONAR_TOKEN python-demo "" "" ../code-test/python-demo

# 测试 Java 项目
./scan.sh $SONAR_TOKEN java-demo "" "" ../code-test/java-demo

# 测试 JavaScript 项目
./scan.sh $SONAR_TOKEN javascript-demo "" "" ../code-test/javascript-demo

# 测试 Go 项目
./scan.sh $SONAR_TOKEN go-demo "" "" ../code-test/go-demo

# 测试混合项目
./scan.sh $SONAR_TOKEN mixed-demo "" "" ../code-test/mixed-demo
```

---

## ✅ 验证测试结果

### 1. 查看终端输出

扫描完成后，终端会显示：

```
[CONFIG] 规则配置信息：
  ✓ Python Cognitive Complexity: 25 (python:S3776)
  ✓ Python 最大参数数量: 8 (python:S107)

扫描结果：
  问题数量: X 个
  - Blocker: 0
  - Critical: 0
  - Major: X
  - Minor: X
```

### 2. 查看 SonarQube Web UI

访问 http://localhost:9000

- 点击对应的项目（如 `python-demo`）
- 查看 **Issues** 标签页
- 验证检测到的问题：
  - 参数过多
  - 认知复杂度过高
  - 其他代码质量问题

### 3. 查看生成的报告

扫描完成后会生成 Markdown 报告：

```bash
# 查看报告列表
ls -la code-scan/reports/

# 查看最新报告
cat code-scan/reports/code-scan-report-python-demo-*.md
```

---

## 📊 预期测试结果

### Python Demo 预期问题

**应检测到**：
- ❌ `complex_function` - 参数过多（8 个参数）
- ❌ `complex_function` - 认知复杂度过高
- ❌ `high_cognitive_complexity` - 认知复杂度过高

**配置应用**：
- ✅ 显示 "Python Cognitive Complexity: 25"
- ✅ 显示 "Python 最大参数数量: 8"

### Java Demo 预期问题

**应检测到**：
- ❌ `processUser` - 参数过多（9 个参数）
- ❌ `calculatePrice` - 认知复杂度过高

**配置应用**：
- ✅ 显示 "Java Cognitive Complexity: 25"
- ✅ 显示 "Java 最大参数数量: 8"

### JavaScript Demo 预期问题

**应检测到**：
- ❌ `complexFunction` - 参数过多（9 个参数）
- ❌ `complexFunction` - 认知复杂度过高
- ❌ `calculateDiscount` - 认知复杂度过高
- ❌ `processData` - 嵌套过深

**配置应用**：
- ✅ 显示 "JavaScript Cognitive Complexity: 20"
- ✅ 显示 "JavaScript 最大参数数量: 7"

### Go Demo 预期问题

**应检测到**：
- ❌ `ComplexFunction` - 参数过多（10 个参数）
- ❌ `ComplexFunction` - 认知复杂度过高
- ❌ `CalculatePrice` - 认知复杂度过高

**配置应用**：
- ✅ 显示 "Go Cognitive Complexity: 25"

### Mixed Demo 预期问题

**应检测到**：
- ❌ Python 文件的问题
- ❌ JavaScript 文件的问题
- ✅ 验证多语言配置同时生效

---

## 🔧 测试不同配置

### 测试 1：严格模式

```bash
# 备份当前配置
cp code-test/python-demo/sonar-rules.conf code-test/python-demo/sonar-rules.conf.bak

# 使用严格配置
cp configs/strict.conf code-test/python-demo/sonar-rules.conf

# 运行扫描
cd code-scan
./scan.sh $SONAR_TOKEN python-demo-strict "" "" ../code-test/python-demo

# 恢复配置
mv code-test/python-demo/sonar-rules.conf.bak code-test/python-demo/sonar-rules.conf
```

**预期**：检测到更多问题（因为阈值更严格）

### 测试 2：宽松模式

```bash
# 使用宽松配置
cp configs/relaxed.conf code-test/python-demo/sonar-rules.conf

# 运行扫描
cd code-scan
./scan.sh $SONAR_TOKEN python-demo-relaxed "" "" ../code-test/python-demo
```

**预期**：检测到较少问题（因为阈值更宽松）

### 测试 3：自定义阈值

编辑 `code-test/python-demo/sonar-rules.conf`：

```conf
SONAR_PYTHON_COGNITIVE_COMPLEXITY=100
SONAR_PYTHON_MAX_PARAMS=20
```

**预期**：几乎不检测到问题

---

## 📝 验证清单

完成测试后，请验证以下内容：

### 基本功能
- [ ] SonarQube 服务正常启动
- [ ] Token 生成成功
- [ ] 扫描脚本正常运行
- [ ] 所有测试项目扫描完成

### 配置功能
- [ ] 配置文件被正确读取
- [ ] 规则配置显示在日志中
- [ ] 规则成功应用到 SonarQube
- [ ] 不同语言的规则独立生效

### 问题检测
- [ ] Python 问题正确检测
- [ ] Java 问题正确检测
- [ ] JavaScript 问题正确检测
- [ ] Go 问题正确检测
- [ ] 混合项目的多语言问题都被检测

### 报告生成
- [ ] Markdown 报告生成成功
- [ ] 报告包含详细的问题信息
- [ ] 报告格式正确、可读性好

### 不同配置测试
- [ ] 严格模式检测到更多问题
- [ ] 宽松模式检测到较少问题
- [ ] 自定义阈值正确生效

---

## 🐛 常见问题

### Q1: SonarQube 启动失败

**症状**：`docker-compose up -d` 失败

**解决**：
```bash
# 检查端口占用
lsof -i :9000

# 如果端口被占用，修改 docker-compose.yml 中的端口
# 或停止占用端口的服务

# 查看日志
docker-compose logs -f
```

### Q2: Token 无效

**症状**：扫描时提示 "Unauthorized"

**解决**：
1. 确认 Token 复制完整（没有多余空格）
2. 重新生成 Token
3. 确认 Token 没有过期

### Q3: 扫描失败

**症状**：扫描过程中出错

**解决**：
```bash
# 查看详细日志
cd code-scan
./scan.sh $SONAR_TOKEN python-demo 2>&1 | tee scan.log

# 检查配置文件格式
cat code-test/python-demo/sonar-rules.conf

# 检查 SonarQube 服务状态
docker-compose ps
```

### Q4: 没有检测到问题

**症状**：扫描完成但问题数为 0

**可能原因**：
1. 阈值设置过高
2. 规则未正确应用
3. 代码文件未被扫描

**解决**：
```bash
# 检查配置
cat sonar-rules.conf

# 查看 SonarQube Web UI 中的规则配置
# Quality Profiles > 选择对应语言 > 查看规则

# 确认文件被扫描
# 在 SonarQube Web UI 中查看 Code 标签页
```

### Q5: 多语言配置冲突

**症状**：混合项目中某种语言的规则不生效

**解决**：
```bash
# 确认配置文件包含所有语言的规则
cat code-test/mixed-demo/sonar-rules.conf

# 查看日志中的配置加载信息
# 应该看到多种语言的配置信息
```

---

## 📊 测试报告模板

完成测试后，可以填写以下报告：

```
测试日期：____年__月__日
测试人：______
环境：macOS / Linux / Windows

测试结果：
1. Python Demo: ✅ / ❌
   - 检测到问题数：____
   - 配置应用：✅ / ❌
   
2. Java Demo: ✅ / ❌
   - 检测到问题数：____
   - 配置应用：✅ / ❌
   
3. JavaScript Demo: ✅ / ❌
   - 检测到问题数：____
   - 配置应用：✅ / ❌
   
4. Go Demo: ✅ / ❌
   - 检测到问题数：____
   - 配置应用：✅ / ❌
   
5. Mixed Demo: ✅ / ❌
   - 检测到问题数：____
   - 多语言配置：✅ / ❌

配置测试：
- 严格模式：✅ / ❌
- 宽松模式：✅ / ❌
- 自定义阈值：✅ / ❌

问题记录：
- 问题 1：____________
- 问题 2：____________
- 问题 3：____________

总体评价：✅ 通过 / ❌ 失败
```

---

## 💡 下一步

测试通过后：

1. **团队分享**：将测试结果和配置分享给团队
2. **实际项目应用**：在真实项目中应用 ScanGuard
3. **持续优化**：根据团队反馈调整配置
4. **定期审查**：每季度审查和更新配置

---

**提示**：如果遇到任何问题，请查看：
- [项目 README](../README.md)
- [团队使用指南](../docs/TEAM_GUIDE.md)
- [配置详细指南](../code-scan/CONFIG_GUIDE.md)
- [测试项目说明](README.md)

