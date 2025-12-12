# 代码测试项目

本目录包含多个测试项目，用于验证 ScanGuard 的多语言扫描功能。

## 📁 项目结构

```
code-test/
├── README.md              # 本文件
├── python-demo/           # Python 测试项目
│   └── app.py
├── java-demo/             # Java 测试项目
│   └── UserService.java
├── javascript-demo/       # JavaScript 测试项目
│   └── app.js
├── go-demo/               # Go 测试项目
│   └── main.go
└── mixed-demo/            # 混合语言项目
    ├── app.py
    └── utils.js
```

## 🎯 测试目的

每个测试项目都包含一些**故意的代码质量问题**，用于验证 ScanGuard 的扫描功能：

### 常见问题类型

1. **参数过多**：函数/方法参数超过建议数量
2. **高认知复杂度**：嵌套过深、分支过多的复杂逻辑
3. **函数过长**：函数/方法行数过多
4. **嵌套过深**：多层 if/for 嵌套

## 🚀 使用方法

### 1. 准备配置

为每个测试项目选择合适的配置：

```bash
# Python 项目
cd python-demo
cp ../../configs/python.conf sonar-rules.conf
cp ../../configs/exclusions-python.txt exclusions.txt

# Java 项目
cd ../java-demo
cp ../../configs/java.conf sonar-rules.conf
cp ../../configs/exclusions-java.txt exclusions.txt

# JavaScript 项目
cd ../javascript-demo
cp ../../configs/javascript.conf sonar-rules.conf
cp ../../configs/exclusions-javascript.txt exclusions.txt

# 混合项目
cd ../mixed-demo
cp ../../configs/standard.conf sonar-rules.conf
```

### 2. 运行扫描

```bash
# 扫描 Python 项目
cd ../../code-scan
./scan.sh <SONAR_TOKEN> python-demo ../code-test/python-demo

# 扫描 Java 项目
./scan.sh <SONAR_TOKEN> java-demo ../code-test/java-demo

# 扫描 JavaScript 项目
./scan.sh <SONAR_TOKEN> javascript-demo ../code-test/javascript-demo

# 扫描 Go 项目
./scan.sh <SONAR_TOKEN> go-demo ../code-test/go-demo

# 扫描混合项目
./scan.sh <SONAR_TOKEN> mixed-demo ../code-test/mixed-demo
```

### 3. 查看结果

扫描完成后，你应该能看到：

- ✅ 检测到的代码质量问题
- ✅ 问题的严重级别（Blocker、Critical、Major 等）
- ✅ 具体的问题位置和说明
- ✅ 应用的规则配置信息

## 📊 预期扫描结果

### Python Demo

**预期问题**：
- `complex_function`: 参数过多（8 个参数）
- `complex_function`: 高认知复杂度（嵌套过深）
- `high_cognitive_complexity`: 高认知复杂度

### Java Demo

**预期问题**：
- `processUser`: 参数过多（9 个参数）
- `calculatePrice`: 高认知复杂度
- 可能的代码重复问题

### JavaScript Demo

**预期问题**：
- `complexFunction`: 参数过多（9 个参数）
- `complexFunction`: 高认知复杂度
- `calculateDiscount`: 高认知复杂度
- `processData`: 嵌套过深

### Go Demo

**预期问题**：
- `ComplexFunction`: 参数过多（10 个参数）
- `ComplexFunction`: 高认知复杂度
- `CalculatePrice`: 高认知复杂度

### Mixed Demo

**预期问题**：
- Python 和 JavaScript 的混合问题
- 测试多语言配置的应用

## 🔧 配置调整测试

### 测试 1：严格模式

```bash
cd python-demo
cp ../../configs/strict.conf sonar-rules.conf
# 运行扫描，应该检测到更多问题
```

### 测试 2：宽松模式

```bash
cd python-demo
cp ../../configs/relaxed.conf sonar-rules.conf
# 运行扫描，应该检测到较少问题
```

### 测试 3：自定义阈值

编辑 `sonar-rules.conf`：

```conf
# 提高复杂度阈值
SONAR_PYTHON_COGNITIVE_COMPLEXITY=100

# 允许更多参数
SONAR_PYTHON_MAX_PARAMS=15
```

运行扫描，验证配置是否生效。

## 📝 验证清单

运行测试后，请验证以下功能：

- [ ] 能够检测到参数过多的问题
- [ ] 能够检测到高认知复杂度的问题
- [ ] 配置文件被正确读取
- [ ] 规则配置被正确应用
- [ ] 不同语言的规则独立生效
- [ ] 扫描报告包含详细信息
- [ ] 企微通知功能正常（如果配置）

## 💡 提示

1. **首次扫描**：第一次扫描可能需要较长时间，因为需要下载依赖
2. **SonarQube 服务**：确保 SonarQube 服务已启动（`docker-compose up -d`）
3. **Token 配置**：确保 SONAR_TOKEN 已正确配置
4. **查看详情**：登录 SonarQube Web UI (http://localhost:9000) 查看详细报告

## 🎓 学习建议

1. **对比不同配置**：使用 strict、standard、relaxed 配置扫描同一项目，对比结果
2. **调整阈值**：尝试调整 Cognitive Complexity 阈值，观察检测结果变化
3. **多语言项目**：扫描 mixed-demo，了解多语言配置如何协同工作
4. **排除规则**：尝试在 exclusions.txt 中排除某些文件，验证排除功能

## 🐛 故障排查

### 问题：扫描失败

**解决方法**：
1. 检查 SonarQube 服务是否运行：`docker ps`
2. 检查 Token 是否正确：`echo $SONAR_TOKEN`
3. 查看扫描日志中的错误信息

### 问题：没有检测到问题

**解决方法**：
1. 检查配置文件是否在项目根目录
2. 检查阈值是否设置过高
3. 查看 SonarQube Web UI 中的规则配置

### 问题：配置未生效

**解决方法**：
1. 查看扫描日志中的 `[CONFIG]` 部分
2. 确认配置文件格式正确（无语法错误）
3. 检查环境变量是否被正确读取

---

**提示**：这些测试项目仅用于验证扫描功能，代码质量问题是故意设计的，请勿用于生产环境。

