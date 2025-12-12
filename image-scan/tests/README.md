# 镜像扫描模块单元测试

本目录包含镜像扫描报告生成工具的单元测试。

## 运行测试

### 方式1：使用测试脚本（推荐）

```bash
cd image-scan/tests
./run_tests.sh
```

### 方式2：直接使用 unittest

```bash
cd image-scan/tests
python3 -m unittest discover -s . -p "test_*.py" -v
```

### 运行特定测试文件

```bash
python3 -m unittest test_generate_report -v
```

### 运行特定测试用例

```bash
python3 -m unittest test_generate_report.TestImageScanReporter.test_load_report_success -v
```

### 使用 pytest（如果已安装）

```bash
pytest test_generate_report.py -v
```

## 测试覆盖

### 测试的功能模块

1. **ImageScanReporter 类**
   - 初始化
   - 加载 JSON 报告
   - 分析漏洞数据
   - 生成 Markdown 报告
   - 上传报告到企业微信

2. **边界情况**
   - 空报告
   - 无效 JSON
   - 文件不存在
   - 无 webhook 配置
   - 上传失败

3. **数据验证**
   - 漏洞统计准确性
   - 报告内容完整性
   - 文件路径处理
   - 镜像名称清理

## 测试数据

测试数据位于 `test_data.py`，包含：

- `SAMPLE_TRIVY_JSON`: 包含多种严重程度漏洞的完整示例
- `EMPTY_TRIVY_JSON`: 无漏洞的空报告
- `SINGLE_VULN_JSON`: 单个漏洞的简单示例

## 注意事项

- 测试使用 `unittest.mock` 来模拟网络请求，不会实际调用企业微信 API
- 测试会在临时目录中创建和清理文件
- 所有测试都是独立的，可以单独运行

