#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
镜像扫描报告生成工具的单元测试
"""

import unittest
import json
import tempfile
import shutil
from pathlib import Path
from unittest.mock import Mock, patch, MagicMock, call
import sys
import os

# 添加父目录到路径，以便导入 generate_report
sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..'))
from generate_report import ImageScanReporter, SEVERITY_ORDER, SEVERITY_EMOJI, SEVERITY_CN
from test_data import SAMPLE_TRIVY_JSON, EMPTY_TRIVY_JSON, SINGLE_VULN_JSON


class TestImageScanReporter(unittest.TestCase):
    """ImageScanReporter 类的单元测试"""
    
    def setUp(self):
        """测试前的准备工作"""
        self.temp_dir = tempfile.mkdtemp()
        self.test_image_name = "nginx:latest"
        self.test_webhook_url = "https://qyapi.weixin.qq.com/cgi-bin/webhook/send?key=test_key_12345"
        
    def tearDown(self):
        """测试后的清理工作"""
        shutil.rmtree(self.temp_dir, ignore_errors=True)
    
    def _create_test_json_file(self, data):
        """创建测试用的 JSON 文件"""
        json_file = Path(self.temp_dir) / "test_report.json"
        json_file.write_text(json.dumps(data), encoding='utf-8')
        return str(json_file)
    
    def test_init(self):
        """测试初始化"""
        json_file = self._create_test_json_file(SAMPLE_TRIVY_JSON)
        reporter = ImageScanReporter(json_file, self.test_image_name, self.test_webhook_url)
        
        self.assertEqual(reporter.image_name, self.test_image_name)
        self.assertEqual(reporter.webhook_url, self.test_webhook_url)
        self.assertIsNone(reporter.report_data)
    
    def test_load_report_success(self):
        """测试成功加载报告"""
        json_file = self._create_test_json_file(SAMPLE_TRIVY_JSON)
        reporter = ImageScanReporter(json_file, self.test_image_name)
        
        result = reporter.load_report()
        
        self.assertTrue(result)
        self.assertIsNotNone(reporter.report_data)
        self.assertEqual(reporter.report_data["ArtifactName"], "nginx:latest")
    
    def test_load_report_file_not_found(self):
        """测试加载不存在的文件"""
        json_file = Path(self.temp_dir) / "nonexistent.json"
        reporter = ImageScanReporter(str(json_file), self.test_image_name)
        
        result = reporter.load_report()
        
        self.assertFalse(result)
        self.assertIsNone(reporter.report_data)
    
    def test_load_report_invalid_json(self):
        """测试加载无效的 JSON 文件"""
        json_file = Path(self.temp_dir) / "invalid.json"
        json_file.write_text("invalid json content", encoding='utf-8')
        reporter = ImageScanReporter(str(json_file), self.test_image_name)
        
        result = reporter.load_report()
        
        self.assertFalse(result)
    
    def test_analyze_vulnerabilities_with_vulns(self):
        """测试分析包含漏洞的报告"""
        json_file = self._create_test_json_file(SAMPLE_TRIVY_JSON)
        reporter = ImageScanReporter(json_file, self.test_image_name)
        reporter.load_report()
        
        vuln_counts, vuln_details = reporter.analyze_vulnerabilities()
        
        # 检查统计
        self.assertEqual(vuln_counts["CRITICAL"], 2)
        self.assertEqual(vuln_counts["HIGH"], 1)
        self.assertEqual(vuln_counts["MEDIUM"], 1)
        self.assertEqual(vuln_counts["LOW"], 1)
        self.assertEqual(vuln_counts["UNKNOWN"], 0)
        
        # 检查详情
        self.assertEqual(len(vuln_details), 5)
        
        # 检查排序（应该按严重程度从高到低）
        self.assertEqual(vuln_details[0]["severity"], "CRITICAL")
        self.assertEqual(vuln_details[1]["severity"], "CRITICAL")
        self.assertEqual(vuln_details[2]["severity"], "HIGH")
        self.assertEqual(vuln_details[3]["severity"], "MEDIUM")
        self.assertEqual(vuln_details[4]["severity"], "LOW")
    
    def test_analyze_vulnerabilities_empty(self):
        """测试分析空报告"""
        json_file = self._create_test_json_file(EMPTY_TRIVY_JSON)
        reporter = ImageScanReporter(json_file, self.test_image_name)
        reporter.load_report()
        
        vuln_counts, vuln_details = reporter.analyze_vulnerabilities()
        
        # 所有严重程度都应该是 0
        for severity in SEVERITY_ORDER:
            self.assertEqual(vuln_counts.get(severity, 0), 0)
        
        self.assertEqual(len(vuln_details), 0)
    
    def test_analyze_vulnerabilities_no_data(self):
        """测试在没有加载数据时分析"""
        json_file = self._create_test_json_file(SAMPLE_TRIVY_JSON)
        reporter = ImageScanReporter(json_file, self.test_image_name)
        # 不调用 load_report()
        
        vuln_counts, vuln_details = reporter.analyze_vulnerabilities()
        
        self.assertEqual(vuln_counts, {})
        self.assertEqual(vuln_details, [])
    
    def test_generate_markdown_report_with_vulns(self):
        """测试生成包含漏洞的 Markdown 报告"""
        json_file = self._create_test_json_file(SAMPLE_TRIVY_JSON)
        reporter = ImageScanReporter(json_file, self.test_image_name)
        reporter.load_report()
        
        output_file = Path(self.temp_dir) / "test_report.md"
        report_path = reporter.generate_markdown_report(str(output_file))
        
        # 检查文件是否生成
        self.assertIsNotNone(report_path)
        self.assertTrue(output_file.exists())
        
        # 检查报告内容
        content = output_file.read_text(encoding='utf-8')
        
        # 检查标题
        self.assertIn("# 🛡️ 镜像安全扫描报告", content)
        self.assertIn(f"**镜像名称**: `{self.test_image_name}`", content)
        
        # 检查统计表格
        self.assertIn("## 📊 概览统计", content)
        self.assertIn("| 严重程度 | 数量 | 占比 |", content)
        self.assertIn("🔴 危急", content)
        self.assertIn("🟠 高危", content)
        
        # 检查详细列表
        self.assertIn("## 📝 详细漏洞列表", content)
        self.assertIn("CVE-2023-12345", content)
        self.assertIn("libssl1.1", content)
        
        # 检查修复建议
        self.assertIn("## 🔧 修复建议", content)
    
    def test_generate_markdown_report_empty(self):
        """测试生成空报告的 Markdown"""
        json_file = self._create_test_json_file(EMPTY_TRIVY_JSON)
        reporter = ImageScanReporter(json_file, self.test_image_name)
        reporter.load_report()
        
        output_file = Path(self.temp_dir) / "empty_report.md"
        report_path = reporter.generate_markdown_report(str(output_file))
        
        self.assertIsNotNone(report_path)
        self.assertTrue(output_file.exists())
        
        content = output_file.read_text(encoding='utf-8')
        
        # 检查应该包含成功消息
        self.assertIn("## ✅ 扫描结果", content)
        self.assertIn("🎉 **恭喜！未发现任何安全漏洞！**", content)
    
    def test_generate_markdown_report_no_data(self):
        """测试在没有数据时生成报告"""
        json_file = self._create_test_json_file(SAMPLE_TRIVY_JSON)
        reporter = ImageScanReporter(json_file, self.test_image_name)
        # 不调用 load_report()
        
        output_file = Path(self.temp_dir) / "no_data_report.md"
        report_path = reporter.generate_markdown_report(str(output_file))
        
        self.assertIsNone(report_path)
    
    def test_generate_markdown_report_default_path(self):
        """测试使用默认路径生成报告"""
        json_file = self._create_test_json_file(SAMPLE_TRIVY_JSON)
        
        # 切换到临时目录
        original_cwd = os.getcwd()
        try:
            os.chdir(self.temp_dir)
            
            reporter = ImageScanReporter(json_file, self.test_image_name)
            reporter.load_report()
            
            report_path = reporter.generate_markdown_report()
            
            self.assertIsNotNone(report_path)
            self.assertTrue(report_path.exists())
            self.assertEqual(report_path.parent.name, "security-reports")
            self.assertIn("nginx_latest", report_path.name)
            self.assertTrue(report_path.name.endswith(".md"))
        finally:
            os.chdir(original_cwd)
    
    def test_generate_markdown_report_image_name_sanitization(self):
        """测试镜像名称的清理（替换特殊字符）"""
        json_file = self._create_test_json_file(SAMPLE_TRIVY_JSON)
        special_image_name = "my-registry.com:5000/my-image:tag-1.0"
        
        original_cwd = os.getcwd()
        try:
            os.chdir(self.temp_dir)
            
            reporter = ImageScanReporter(json_file, special_image_name)
            reporter.load_report()
            
            report_path = reporter.generate_markdown_report()
            
            self.assertIsNotNone(report_path)
            # 检查文件名中不包含特殊字符
            self.assertNotIn("/", report_path.name)
            self.assertNotIn(":", report_path.name)
        finally:
            os.chdir(original_cwd)
    
    @patch('generate_report.urlopen')
    def test_upload_report_to_wechat_success(self, mock_urlopen):
        """测试成功上传报告到企业微信"""
        json_file = self._create_test_json_file(SAMPLE_TRIVY_JSON)
        reporter = ImageScanReporter(json_file, self.test_image_name, self.test_webhook_url)
        reporter.load_report()
        
        # 生成报告
        output_file = Path(self.temp_dir) / "test_report.md"
        report_path = reporter.generate_markdown_report(str(output_file))
        
        # 模拟上传响应（支持上下文管理器）
        upload_response = MagicMock()
        upload_response.__enter__ = Mock(return_value=upload_response)
        upload_response.__exit__ = Mock(return_value=None)
        upload_response.getcode.return_value = 200
        upload_response.read.return_value = json.dumps({
            "errcode": 0,
            "errmsg": "ok",
            "media_id": "test_media_id_12345"
        }).encode('utf-8')
        
        send_response = MagicMock()
        send_response.__enter__ = Mock(return_value=send_response)
        send_response.__exit__ = Mock(return_value=None)
        send_response.getcode.return_value = 200
        send_response.read.return_value = json.dumps({
            "errcode": 0,
            "errmsg": "ok"
        }).encode('utf-8')
        
        summary_response = MagicMock()
        summary_response.__enter__ = Mock(return_value=summary_response)
        summary_response.__exit__ = Mock(return_value=None)
        summary_response.getcode.return_value = 200
        
        # 设置 urlopen 的返回值（会被调用3次：上传、发送文件、发送摘要）
        mock_urlopen.side_effect = [upload_response, send_response, summary_response]
        
        # 执行上传
        media_id = reporter.upload_report_to_wechat(report_path)
        
        # 验证结果
        self.assertEqual(media_id, "test_media_id_12345")
        # 验证 urlopen 被调用了3次
        self.assertEqual(mock_urlopen.call_count, 3)
    
    def test_upload_report_to_wechat_no_webhook(self):
        """测试没有配置 webhook 时不上传"""
        json_file = self._create_test_json_file(SAMPLE_TRIVY_JSON)
        reporter = ImageScanReporter(json_file, self.test_image_name, None)
        reporter.load_report()
        
        output_file = Path(self.temp_dir) / "test_report.md"
        report_path = reporter.generate_markdown_report(str(output_file))
        
        media_id = reporter.upload_report_to_wechat(report_path)
        
        self.assertIsNone(media_id)
    
    def test_upload_report_to_wechat_invalid_key(self):
        """测试无效的 webhook key"""
        json_file = self._create_test_json_file(SAMPLE_TRIVY_JSON)
        invalid_webhook = "https://qyapi.weixin.qq.com/cgi-bin/webhook/send"
        reporter = ImageScanReporter(json_file, self.test_image_name, invalid_webhook)
        reporter.load_report()
        
        output_file = Path(self.temp_dir) / "test_report.md"
        report_path = reporter.generate_markdown_report(str(output_file))
        
        media_id = reporter.upload_report_to_wechat(report_path)
        
        self.assertIsNone(media_id)
    
    @patch('generate_report.urlopen')
    def test_upload_report_to_wechat_upload_failure(self, mock_urlopen):
        """测试上传失败的情况"""
        json_file = self._create_test_json_file(SAMPLE_TRIVY_JSON)
        reporter = ImageScanReporter(json_file, self.test_image_name, self.test_webhook_url)
        reporter.load_report()
        
        output_file = Path(self.temp_dir) / "test_report.md"
        report_path = reporter.generate_markdown_report(str(output_file))
        
        # 模拟上传失败（支持上下文管理器）
        upload_response = MagicMock()
        upload_response.__enter__ = Mock(return_value=upload_response)
        upload_response.__exit__ = Mock(return_value=None)
        upload_response.getcode.return_value = 400
        upload_response.read.return_value = json.dumps({
            "errcode": 40001,
            "errmsg": "invalid key"
        }).encode('utf-8')
        
        mock_urlopen.return_value = upload_response
        
        media_id = reporter.upload_report_to_wechat(report_path)
        
        self.assertIsNone(media_id)
    
    def test_build_multipart_form_data(self):
        """测试构建 multipart/form-data"""
        json_file = self._create_test_json_file(SAMPLE_TRIVY_JSON)
        reporter = ImageScanReporter(json_file, self.test_image_name)
        
        filename = "test.md"
        content = b"test content"
        
        body, content_type = reporter._build_multipart_form_data(filename, content)
        
        # 检查返回类型
        self.assertIsInstance(body, bytes)
        self.assertIsInstance(content_type, str)
        
        # 检查内容类型
        self.assertIn("multipart/form-data", content_type)
        self.assertIn("boundary=", content_type)
        
        # 检查 body 包含文件名和内容
        body_str = body.decode('utf-8', errors='ignore')
        self.assertIn(filename, body_str)
        self.assertIn("test content", body_str)


class TestMainFunction(unittest.TestCase):
    """测试 main 函数"""
    
    def setUp(self):
        """测试前的准备工作"""
        self.temp_dir = tempfile.mkdtemp()
    
    def tearDown(self):
        """测试后的清理工作"""
        shutil.rmtree(self.temp_dir, ignore_errors=True)
    
    def _create_test_json_file(self, data):
        """创建测试用的 JSON 文件"""
        json_file = Path(self.temp_dir) / "test_report.json"
        json_file.write_text(json.dumps(data), encoding='utf-8')
        return str(json_file)
    
    @patch('sys.argv', ['generate_report.py', 'test.json', 'nginx:latest'])
    @patch('generate_report.ImageScanReporter')
    def test_main_without_webhook(self, mock_reporter_class):
        """测试不带 webhook 的 main 函数调用"""
        json_file = self._create_test_json_file(SAMPLE_TRIVY_JSON)
        
        mock_reporter = Mock()
        mock_reporter.load_report.return_value = True
        mock_reporter.generate_markdown_report.return_value = Path("test.md")
        mock_reporter_class.return_value = mock_reporter
        
        # 导入并调用 main
        from generate_report import main
        
        try:
            main()
        except SystemExit:
            pass
        
        # 验证调用
        mock_reporter_class.assert_called_once()
        mock_reporter.load_report.assert_called_once()
        mock_reporter.generate_markdown_report.assert_called_once()
        # 不应该调用 upload_report_to_wechat
        mock_reporter.upload_report_to_wechat.assert_not_called()
    
    @patch('sys.argv', ['generate_report.py', 'test.json', 'nginx:latest', 'webhook_url'])
    @patch('generate_report.ImageScanReporter')
    def test_main_with_webhook(self, mock_reporter_class):
        """测试带 webhook 的 main 函数调用"""
        json_file = self._create_test_json_file(SAMPLE_TRIVY_JSON)
        
        mock_reporter = Mock()
        mock_reporter.load_report.return_value = True
        mock_reporter.generate_markdown_report.return_value = Path("test.md")
        mock_reporter.upload_report_to_wechat.return_value = "media_id_123"
        mock_reporter_class.return_value = mock_reporter
        
        # 导入并调用 main
        from generate_report import main
        
        try:
            main()
        except SystemExit:
            pass
        
        # 验证调用
        mock_reporter.upload_report_to_wechat.assert_called_once()


if __name__ == '__main__':
    unittest.main()

