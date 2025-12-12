#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
镜像安全扫描报告生成工具
从 Trivy JSON 报告生成详细的 Markdown 报告并上传到企业微信
"""

import json
import sys
import os
from datetime import datetime
from pathlib import Path
from typing import Dict, List, Optional
from collections import defaultdict
from urllib.request import Request, urlopen
from urllib.parse import urlencode, urlparse, urlunparse, parse_qs
import ssl

# 常量定义
CONTENT_TYPE_JSON = 'application/json'
SEVERITY_ORDER = ['CRITICAL', 'HIGH', 'MEDIUM', 'LOW', 'UNKNOWN']
SEVERITY_EMOJI = {
    'CRITICAL': '🔴',
    'HIGH': '🟠',
    'MEDIUM': '🟡',
    'LOW': '🔵',
    'UNKNOWN': '⚪'
}
SEVERITY_CN = {
    'CRITICAL': '危急',
    'HIGH': '高危',
    'MEDIUM': '中危',
    'LOW': '低危',
    'UNKNOWN': '未知'
}


class ImageScanReporter:
    def __init__(self, json_report_path: str, image_name: str, webhook_url: str = None):
        self.json_report_path = Path(json_report_path)
        self.image_name = image_name
        self.webhook_url = webhook_url
        self.report_data = None
        
    def load_report(self) -> bool:
        """加载 JSON 报告"""
        try:
            with open(self.json_report_path, 'r', encoding='utf-8') as f:
                self.report_data = json.load(f)
            return True
        except Exception as e:
            print(f"❌ 错误: 无法加载报告文件: {e}")
            return False
    
    def analyze_vulnerabilities(self) -> tuple:
        """分析漏洞数据
        返回: (漏洞统计字典, 漏洞详情列表)
        """
        if not self.report_data:
            return {}, []
        
        vuln_counts = {
            severity: 0 for severity in SEVERITY_ORDER}
        vuln_details = []
        severity_weight = {"CRITICAL": 4, "HIGH": 3, "MEDIUM": 2, "LOW": 1, "UNKNOWN": 0}
        
        if "Results" in self.report_data:
            for result in self.report_data["Results"]:
                target = result.get("Target", "Unknown")
                if "Vulnerabilities" in result:
                    for vuln in result["Vulnerabilities"]:
                        severity = vuln.get("Severity", "UNKNOWN")
                        if severity in vuln_counts:
                            vuln_counts[severity] += 1
                        
                        # 收集所有漏洞详情
                        vuln_details.append({
                            "target": target,
                            "pkg": vuln.get("PkgName", "N/A"),
                            "version": vuln.get("InstalledVersion", "N/A"),
                            "fixed_in": vuln.get("FixedVersion", "N/A"),
                            "severity": severity,
                            "id": vuln.get("VulnerabilityID", "N/A"),
                            "title": vuln.get("Title", ""),
                            "description": vuln.get("Description", ""),
                            "primary_url": vuln.get("PrimaryURL", ""),
                            "weight": severity_weight.get(severity, 0)
                        })
        
        # 按严重程度排序
        vuln_details.sort(key=lambda x: (x['weight'], x['severity']), reverse=True)
        
        return vuln_counts, vuln_details
    
    def generate_markdown_report(self, output_file: str = None) -> Path:
        """生成 Markdown 报告"""
        if not self.report_data:
            print("❌ 错误: 报告数据未加载")
            return None
        
        vuln_counts, vuln_details = self.analyze_vulnerabilities()
        total_vulns = sum(vuln_counts.values())
        
        # 确定输出文件路径
        if output_file:
            output_path = Path(output_file)
        else:
            # 生成带时间戳的文件名
            timestamp = datetime.now().strftime('%Y%m%d_%H%M%S')
            safe_image_name = self.image_name.replace('/', '_').replace(':', '_')
            output_path = Path(f"security-reports/{safe_image_name}_{timestamp}.md")
        
        # 确保目录存在
        output_path.parent.mkdir(parents=True, exist_ok=True)
        
        report_lines = []
        
        # 报告头部
        report_lines.append("# 🛡️ 镜像安全扫描报告\n")
        report_time = datetime.now()
        report_lines.append(f"**生成时间**: {report_time.strftime('%Y-%m-%d %H:%M:%S')}\n")
        report_lines.append(f"**镜像名称**: `{self.image_name}`\n")
        report_lines.append("**扫描工具**: Trivy\n")
        report_lines.append("\n---\n\n")
        
        # 概览统计
        report_lines.append("## 📊 概览统计\n\n")
        report_lines.append("| 严重程度 | 数量 | 占比 |")
        report_lines.append("|---------|------|------|")
        
        for severity in SEVERITY_ORDER:
            count = vuln_counts.get(severity, 0)
            if total_vulns > 0:
                percentage = (count / total_vulns * 100)
                report_lines.append(f"| {SEVERITY_EMOJI.get(severity, '⚪')} {SEVERITY_CN.get(severity, severity)} | {count} | {percentage:.1f}% |")
            else:
                report_lines.append(f"| {SEVERITY_EMOJI.get(severity, '⚪')} {SEVERITY_CN.get(severity, severity)} | {count} | 0% |")
        
        report_lines.append(f"\n**总计**: {total_vulns} 个漏洞\n")
        report_lines.append("\n---\n\n")
        
        # 详细漏洞列表
        if vuln_details:
            report_lines.append("## 📝 详细漏洞列表\n\n")
            report_lines.append("> 💡 **提示**: 点击漏洞ID链接可查看详细信息\n\n")
            
            # 按目标分组
            by_target = defaultdict(list)
            for vuln in vuln_details:
                by_target[vuln['target']].append(vuln)
            
            for target in sorted(by_target.keys()):
                target_vulns = by_target[target]
                report_lines.append(f"### 📦 {target}\n\n")
                report_lines.append(f"**漏洞数量**: {len(target_vulns)}\n\n")
                
                # 按严重程度分组显示
                for severity in SEVERITY_ORDER:
                    severity_vulns = [v for v in target_vulns if v['severity'] == severity]
                    if not severity_vulns:
                        continue
                    
                    emoji = SEVERITY_EMOJI.get(severity, '⚪')
                    report_lines.append(f"#### {emoji} {SEVERITY_CN.get(severity, severity)} ({len(severity_vulns)} 个)\n\n")
                    
                    for vuln in severity_vulns:
                        report_lines.append(f"**{vuln['pkg']}** `{vuln['version']}`\n")
                        # 构建漏洞URL，避免f-string嵌套问题
                        vuln_url = vuln['primary_url'] or f"https://avd.aquasec.com/nvd/{vuln['id']}"
                        report_lines.append(f"- **漏洞ID**: [{vuln['id']}]({vuln_url})\n")
                        if vuln['title']:
                            report_lines.append(f"- **标题**: {vuln['title']}\n")
                        if vuln['fixed_in'] and vuln['fixed_in'] != 'N/A':
                            report_lines.append(f"- **修复版本**: `{vuln['fixed_in']}`\n")
                        if vuln['description']:
                            # 截取描述的前200个字符
                            desc = vuln['description'][:200]
                            if len(vuln['description']) > 200:
                                desc += "..."
                            report_lines.append(f"- **描述**: {desc}\n")
                        report_lines.append("\n")
                    
                    report_lines.append("\n")
                
                report_lines.append("---\n\n")
        else:
            report_lines.append("## ✅ 扫描结果\n\n")
            report_lines.append("🎉 **恭喜！未发现任何安全漏洞！**\n\n")
            report_lines.append("镜像安全性良好，可以放心使用。\n\n")
        
        # 修复建议
        if total_vulns > 0:
            report_lines.append("## 🔧 修复建议\n\n")
            report_lines.append("1. **优先修复 CRITICAL 和 HIGH 级别漏洞**，这些漏洞可能被恶意利用\n")
            report_lines.append("2. **及时更新依赖包**，使用修复版本替换存在漏洞的版本\n")
            report_lines.append("3. **定期扫描镜像**，确保新发现的漏洞能够及时处理\n")
            report_lines.append("4. **使用最小化镜像**，减少攻击面\n")
            report_lines.append("5. **查看漏洞详情**，点击漏洞ID链接了解具体修复方法\n\n")
        
        report_lines.append("---\n\n")
        report_lines.append("*报告由 Trivy 扫描工具自动生成*\n")
        
        # 写入文件
        report_content = '\n'.join(report_lines)
        output_path.write_text(report_content, encoding='utf-8')
        
        print(f"✅ 报告已生成: {output_path.absolute()}")
        return output_path
    
    def _build_multipart_form_data(self, filename: str, file_content: bytes) -> tuple:
        """构建 multipart/form-data 请求体（企业微信官方格式）"""
        boundary = os.urandom(16).hex()
        crlf = b'\r\n'
        data_list = []
        
        if isinstance(file_content, str):
            file_content = file_content.encode('utf-8')
        
        file_length = len(file_content)
        
        # 开始边界
        data_list.append(('--' + boundary).encode('utf-8'))
        
        # Content-Disposition
        disposition = f'Content-Disposition: form-data; name="media";filename="{filename}"; filelength={file_length}'
        data_list.append(disposition.encode('utf-8'))
        
        # Content-Type
        data_list.append(b'Content-Type: application/octet-stream')
        
        # 空行
        data_list.append(b'')
        
        # 文件内容
        data_list.append(file_content)
        
        # 结束边界
        data_list.append(('--' + boundary + '--').encode('utf-8'))
        data_list.append(b'')
        
        # 用 \r\n 连接
        body = crlf.join(data_list)
        content_type_header = f'multipart/form-data; boundary={boundary}'
        
        return body, content_type_header
    
    def upload_report_to_wechat(self, report_path: Path) -> Optional[str]:
        """上传报告到企业微信"""
        if not self.webhook_url:
            print("⚠️  未配置企业微信 webhook，跳过上传")
            return None
        
        try:
            # 从 webhook URL 中提取 key
            parsed_url = urlparse(self.webhook_url)
            # 使用 urllib.parse.parse_qs 更安全地解析查询参数
            query_params = parse_qs(parsed_url.query)
            wechat_key = query_params.get('key', [None])[0]
            
            if not wechat_key:
                print("⚠️  无法从 webhook URL 中提取 key")
                return None
            
            if not report_path.exists():
                print(f"⚠️  警告: 报告文件不存在: {report_path}")
                return None
            
            print("\n📤 正在上传报告到企业微信...")
            
            # 步骤1: 上传文件
            upload_url = "https://qyapi.weixin.qq.com/cgi-bin/webhook/upload_media"
            
            file_size = report_path.stat().st_size
            if file_size == 0:
                print(f"⚠️  警告: 报告文件为空: {report_path}")
                return None
            
            print(f"   文件大小: {file_size} 字节")
            
            with open(report_path, 'rb') as f:
                file_content = f.read()
            
            if len(file_content) == 0:
                print("⚠️  警告: 读取的文件内容为空")
                return None
            
            # 构建 multipart/form-data
            body, content_type = self._build_multipart_form_data(report_path.name, file_content)
            
            # 将 key 和 type 作为 URL 参数
            upload_params = {
                'key': wechat_key,
                'type': 'file'
            }
            parsed = urlparse(upload_url)
            query = urlencode(upload_params)
            full_upload_url = urlunparse((
                parsed.scheme, parsed.netloc, parsed.path,
                parsed.params, query, parsed.fragment
            ))
            
            # 发送上传请求
            ctx = ssl.create_default_context()
            ctx.check_hostname = False
            ctx.verify_mode = ssl.CERT_NONE
            
            req = Request(full_upload_url, data=body, method='POST')
            req.add_header('Content-Type', content_type)
            
            with urlopen(req, context=ctx, timeout=60) as response:
                response_data = response.read().decode('utf-8')
                if response.getcode() != 200:
                    print(f"❌ 上传文件失败: HTTP {response.getcode()}")
                    print(f"   响应: {response_data}")
                    return None
                
                upload_result = json.loads(response_data)
            
            if upload_result.get('errcode') != 0:
                print(f"❌ 上传文件失败: {upload_result.get('errmsg', '未知错误')}")
                return None
            
            media_id = upload_result.get('media_id')
            print(f"✅ 文件上传成功，media_id: {media_id}")
            
            # 步骤2: 发送文件消息
            send_url = "https://qyapi.weixin.qq.com/cgi-bin/webhook/send"
            send_params = {'key': wechat_key}
            
            message_body = {
                "msgtype": "file",
                "file": {
                    "media_id": media_id
                }
            }
            
            parsed = urlparse(send_url)
            query = urlencode(send_params)
            full_send_url = urlunparse((
                parsed.scheme, parsed.netloc, parsed.path,
                parsed.params, query, parsed.fragment
            ))
            
            body_data = json.dumps(message_body).encode('utf-8')
            req = Request(full_send_url, data=body_data, method='POST')
            req.add_header('Content-Type', CONTENT_TYPE_JSON)
            
            with urlopen(req, context=ctx, timeout=30) as response:
                response_data = response.read().decode('utf-8')
                if response.getcode() != 200:
                    print(f"❌ 发送消息失败: HTTP {response.getcode()}")
                    print(f"   响应: {response_data}")
                    return None
                
                send_result = json.loads(response_data)
            
            if send_result.get('errcode') != 0:
                print(f"❌ 发送消息失败: {send_result.get('errmsg', '未知错误')}")
                return None
            
            print("✅ 报告已发送到企业微信群")
            
            # 步骤3: 发送摘要消息
            vuln_counts, _ = self.analyze_vulnerabilities()
            total_vulns = sum(vuln_counts.values())
            
            title_color = "green"
            if vuln_counts.get("CRITICAL", 0) > 0:
                title_color = "red"
            elif vuln_counts.get("HIGH", 0) > 0:
                title_color = "orange"
            elif vuln_counts.get("MEDIUM", 0) > 0:
                title_color = "yellow"
            
            summary_msg = f"## 🛡️ 镜像安全扫描报告\n\n"
            summary_msg += f"**镜像名称**: <font color=\"{title_color}\">{self.image_name}</font>\n"
            summary_msg += f"**扫描时间**: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}\n"
            summary_msg += f"**总漏洞数**: {total_vulns}\n\n"
            summary_msg += "**漏洞统计**:\n"
            for severity in SEVERITY_ORDER:
                count = vuln_counts.get(severity, 0)
                if count > 0:
                    emoji = SEVERITY_EMOJI.get(severity, '⚪')
                    summary_msg += f"- {emoji} {SEVERITY_CN.get(severity, severity)}: {count}\n"
            summary_msg += f"\n📎 **完整报告**: 请查看上方文件\n"
            summary_msg += f"📄 **报告文件**: `{report_path.name}`\n"
            
            text_message = {
                "msgtype": "markdown",
                "markdown": {
                    "content": summary_msg
                }
            }
            
            body_data = json.dumps(text_message).encode('utf-8')
            req = Request(full_send_url, data=body_data, method='POST')
            req.add_header('Content-Type', CONTENT_TYPE_JSON)
            urlopen(req, context=ctx, timeout=30)
            
            return media_id
            
        except Exception as e:
            print(f"⚠️  警告: 上传到企业微信失败: {e}")
            import traceback
            traceback.print_exc()
            return None


def main():
    if len(sys.argv) < 3:
        print("用法: python3 generate_report.py <json_report_path> <image_name> [webhook_url] [output_file]")
        sys.exit(1)
    
    json_report_path = sys.argv[1]
    image_name = sys.argv[2]
    webhook_url = sys.argv[3] if len(sys.argv) > 3 else None
    output_file = sys.argv[4] if len(sys.argv) > 4 else None
    
    print("=" * 60)
    print("镜像安全扫描报告生成工具")
    print("=" * 60)
    
    reporter = ImageScanReporter(json_report_path, image_name, webhook_url)
    
    # 加载报告
    if not reporter.load_report():
        sys.exit(1)
    
    # 生成 Markdown 报告
    report_path = reporter.generate_markdown_report(output_file)
    if not report_path:
        sys.exit(1)
    
    # 上传到企业微信（如果配置了）
    if webhook_url:
        reporter.upload_report_to_wechat(report_path)
    
    print(f"\n💡 查看完整报告: {report_path.absolute()}")


if __name__ == '__main__':
    main()

