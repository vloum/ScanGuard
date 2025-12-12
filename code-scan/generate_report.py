#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
SonarQube 问题报告生成工具
从 SonarQube API 获取所有问题并生成详细的 Markdown 报告
"""

import json
import sys
import os
import base64
from datetime import datetime
from pathlib import Path
from typing import Dict, List, Optional, Tuple
from collections import defaultdict
from urllib.request import Request, urlopen, HTTPBasicAuthHandler, build_opener, install_opener
from urllib.parse import urlencode, urlparse, urlunparse
from urllib.error import HTTPError, URLError

# 颜色代码（用于终端输出）
class Colors:
    BLOCKER = '\033[91m'  # 红色
    CRITICAL = '\033[91m'  # 红色
    MAJOR = '\033[93m'    # 黄色
    MINOR = '\033[94m'    # 蓝色
    INFO = '\033[96m'     # 青色
    RESET = '\033[0m'     # 重置
    BOLD = '\033[1m'      # 粗体

SEVERITY_ORDER = ['BLOCKER', 'CRITICAL', 'MAJOR', 'MINOR', 'INFO']
SEVERITY_EMOJI = {
    'BLOCKER': '🔴',
    'CRITICAL': '🔴',
    'MAJOR': '🟡',
    'MINOR': '🔵',
    'INFO': '⚪'
}

# 常量定义
CONTENT_TYPE_JSON = 'application/json'
MARKDOWN_SEPARATOR = "---\n\n"

class SonarQubeReporter:
    def __init__(self, host_url: str, token: str, project_key: str, 
                 wechat_key: Optional[str] = None):
        self.host_url = host_url.rstrip('/')
        self.token = token
        self.project_key = project_key
        self.wechat_key = wechat_key
    
    def _make_request(self, url: str, method: str = 'GET', params: Optional[Dict] = None, 
                     data: Optional[bytes] = None, headers: Optional[Dict] = None,
                     timeout: int = 30) -> Dict:
        """发送 HTTP 请求并返回 JSON 响应"""
        # 构建 URL
        if params:
            parsed = urlparse(url)
            query = urlencode(params)
            url = urlunparse((
                parsed.scheme, parsed.netloc, parsed.path,
                parsed.params, query, parsed.fragment
            ))
        
        # 设置请求头（包含 Basic Auth）
        req_headers = {
            'User-Agent': 'SonarQube-Reporter/1.0',
            'Accept': CONTENT_TYPE_JSON
        }
        
        # 添加 Basic Auth header（SonarQube Token 认证方式）
        # Token 作为用户名，密码为空
        auth_string = f"{self.token}:"
        auth_bytes = auth_string.encode('utf-8')
        auth_b64 = base64.b64encode(auth_bytes).decode('utf-8')
        req_headers['Authorization'] = f'Basic {auth_b64}'
        
        if headers:
            req_headers.update(headers)
        
        # 创建请求
        req = Request(url, data=data, headers=req_headers, method=method)
        
        try:
            with urlopen(req, timeout=timeout) as response:
                status_code = response.getcode()
                if status_code >= 400:
                    raise HTTPError(url, status_code, response.reason, response.headers, None)
                
                response_data = response.read()
                return json.loads(response_data.decode('utf-8'))
        except HTTPError as e:
            # 对于 403 错误，可能是权限不足，但不影响主要功能，静默处理
            if e.code == 403:
                # 403 错误通常是因为 Token 权限不足，某些 API 需要更高权限
                # 但不影响获取问题和生成报告的主要功能
                pass
            else:
                print(f"错误: HTTP {e.code}: {e.reason}")
                if e.code == 401:
                    print("   认证失败，请检查 Token 是否正确")
                elif e.code == 404:
                    print("   资源未找到，请检查 URL 和项目 Key 是否正确")
            raise
        except URLError as e:
            print(f"错误: 无法连接到服务器: {e.reason}")
            raise
        
    def get_issues(self, page_size: int = 500, include_resolved: bool = False) -> Tuple[List[Dict], Dict]:
        """获取所有问题
        
        Args:
            page_size: 每页大小
            include_resolved: 是否包含已修复的问题（用于统计）
            
        Returns:
            (未修复的问题列表, 已修复问题统计)
        """
        all_issues = []
        resolved_stats = defaultdict(int)  # 已修复问题的统计
        page = 1
        
        print("正在从 SonarQube 获取问题...")
        
        # 首先获取未修复的问题
        while True:
            url = f"{self.host_url}/api/issues/search"
            params = {
                'componentKeys': self.project_key,
                'resolved': 'false',  # 只获取未解决的问题
                'ps': page_size,
                'p': page
            }
            
            try:
                data = self._make_request(url, params=params, timeout=30)
                
                issues = data.get('issues', [])
                if not issues:
                    break
                
                # 过滤掉状态为已修复的问题（即使 API 返回了）
                unresolved_issues = []
                for issue in issues:
                    status = issue.get('status', '').upper()
                    # 过滤掉已修复的状态
                    if status in ['CLOSED', 'FIXED', 'RESOLVED']:
                        # 统计已修复的问题
                        severity = issue.get('severity', 'INFO')
                        resolved_stats[severity] += 1
                    else:
                        unresolved_issues.append(issue)
                
                all_issues.extend(unresolved_issues)
                print(f"  已获取 {len(all_issues)} 个未修复问题...")
                
                # 检查是否还有更多页面
                paging = data.get('paging', {})
                if paging.get('pageIndex', 0) * paging.get('pageSize', 0) >= paging.get('total', 0):
                    break
                    
                page += 1
                
            except (HTTPError, URLError) as e:
                print(f"错误: 无法连接到 SonarQube API: {e}")
                sys.exit(1)
        
        # 如果需要，获取已修复的问题用于统计
        if include_resolved:
            page = 1
            print("正在获取已修复问题的统计信息...")
            
            while True:
                url = f"{self.host_url}/api/issues/search"
                params = {
                    'componentKeys': self.project_key,
                    'resolved': 'true',  # 获取已解决的问题
                    'ps': page_size,
                    'p': page
                }
                
                try:
                    data = self._make_request(url, params=params, timeout=30)
                    
                    issues = data.get('issues', [])
                    if not issues:
                        break
                    
                    # 只统计已修复的问题
                    for issue in issues:
                        status = issue.get('status', '').upper()
                        if status in ['CLOSED', 'FIXED', 'RESOLVED']:
                            severity = issue.get('severity', 'INFO')
                            resolved_stats[severity] += 1
                    
                    print(f"  已统计 {sum(resolved_stats.values())} 个已修复问题...")
                    
                    # 检查是否还有更多页面
                    paging = data.get('paging', {})
                    if paging.get('pageIndex', 0) * paging.get('pageSize', 0) >= paging.get('total', 0):
                        break
                        
                    page += 1
                    
                except URLError as e:
                    # 如果无法获取已修复的问题，不影响主流程
                    print(f"  警告: 无法获取已修复问题统计: {e}")
                    break
        
        return all_issues, dict(resolved_stats)
    
    def get_rule_info(self, rule_key: str) -> Optional[Dict]:
        """获取规则详情"""
        url = f"{self.host_url}/api/rules/show"
        params = {'key': rule_key}
        
        try:
            data = self._make_request(url, params=params, timeout=10)
            return data.get('rule', {})
        except SystemExit:
            raise
        except Exception:
            pass
        return None
    
    def get_latest_analysis(self) -> Optional[Dict]:
        """获取最新的分析任务信息"""
        url = f"{self.host_url}/api/ce/activity"
        params = {
            'component': self.project_key,
            'status': 'SUCCESS',
            'ps': 1  # 只获取最新的一个
        }
        
        try:
            data = self._make_request(url, params=params, timeout=10)
            tasks = data.get('tasks', [])
            if tasks:
                return tasks[0]  # 返回最新的任务
        except HTTPError as e:
            # 403 错误可能是因为 Token 权限不足，无法访问 CE API
            # 这是可选的，不影响主要功能
            if e.code != 403:
                # 其他错误才打印
                pass
        except SystemExit:
            raise
        except Exception:
            pass
        return None
    
    def get_project_measures(self) -> Dict:
        """获取项目度量信息"""
        url = f"{self.host_url}/api/measures/component"
        params = {
            'component': self.project_key,
            'metricKeys': 'bugs,vulnerabilities,code_smells,coverage,duplicated_lines_density'
        }
        
        try:
            data = self._make_request(url, params=params, timeout=10)
            measures = {}
            for measure in data.get('component', {}).get('measures', []):
                measures[measure['metric']] = measure.get('value', 'N/A')
            return measures
        except HTTPError as e:
            # 403 错误可能是因为 Token 权限不足，无法访问 measures API
            # 这是可选的，不影响主要功能
            if e.code != 403:
                # 其他错误才打印
                pass
        except SystemExit:
            raise
        except Exception:
            pass
        return {}
    
    def organize_issues(self, issues: List[Dict]) -> Dict:
        """按文件和严重程度组织问题"""
        organized = defaultdict(lambda: defaultdict(list))
        
        for issue in issues:
            file_path = issue.get('component', '').replace(f"{self.project_key}:", '')
            severity = issue.get('severity', 'INFO')
            organized[file_path][severity].append(issue)
        
        return organized
    
    def generate_markdown_report(self, issues: List[Dict], resolved_stats: Dict = None, output_file: str = 'sonar-report.md'):
        """生成 Markdown 报告
        
        Args:
            issues: 未修复的问题列表
            resolved_stats: 已修复问题的统计（按严重程度）
            output_file: 输出文件路径
        """
        # 修复：如果输出文件是目录，使用默认文件名
        if not output_file or output_file == '.' or output_file == '':
            timestamp = datetime.now().strftime('%Y%m%d_%H%M%S')
            output_file = f'code-scan-report-{self.project_key}-{timestamp}.md'
        
        measures = self.get_project_measures()
        organized = self.organize_issues(issues)
        latest_analysis = self.get_latest_analysis()
        
        # 统计未修复的问题
        stats = defaultdict(int)
        for issue in issues:
            stats[issue.get('severity', 'INFO')] += 1
        
        # 如果没有传入已修复统计，初始化为空字典
        if resolved_stats is None:
            resolved_stats = {}
        
        report_lines = []
        
        # 报告头部
        report_lines.append("# SonarQube 代码扫描报告\n")
        report_time = datetime.now()
        report_lines.append(f"**生成时间**: {report_time.strftime('%Y-%m-%d %H:%M:%S')}\n")
        report_lines.append(f"**项目**: {self.project_key}\n")
        report_lines.append(f"**SonarQube 服务器**: {self.host_url}\n")
        
        # 添加分析任务信息
        if latest_analysis:
            analysis_id = latest_analysis.get('id', 'N/A')
            analysis_time = latest_analysis.get('executedAt', 'N/A')
            analysis_status = latest_analysis.get('status', 'N/A')
            report_lines.append(f"**分析任务ID**: `{analysis_id}`\n")
            report_lines.append(f"**分析时间**: {analysis_time}\n")
            report_lines.append(f"**分析状态**: {analysis_status}\n")
            report_lines.append(f"**查看分析详情**: [{self.host_url}/api/ce/task?id={analysis_id}]({self.host_url}/api/ce/task?id={analysis_id})\n")
        
        report_lines.append("\n---\n")
        
        # 概览统计
        report_lines.append("## 📊 概览统计\n")
        report_lines.append("| 指标 | 数量 |")
        report_lines.append("|------|------|")
        report_lines.append(f"| 🐛 Bugs | {measures.get('bugs', 'N/A')} |")
        report_lines.append(f"| 🔒 安全漏洞 | {measures.get('vulnerabilities', 'N/A')} |")
        report_lines.append(f"| 💡 代码异味 | {measures.get('code_smells', 'N/A')} |")
        report_lines.append(f"| 📈 测试覆盖率 | {measures.get('coverage', 'N/A')}% |")
        report_lines.append(f"| 📋 重复代码 | {measures.get('duplicated_lines_density', 'N/A')}% |")
        report_lines.append("\n")
        
        # 按严重程度统计（区分已修复和未修复）
        report_lines.append("### 按严重程度统计\n")
        report_lines.append("| 严重程度 | 未修复 | 已修复 | 总计 |")
        report_lines.append("|---------|--------|--------|------|")
        for severity in SEVERITY_ORDER:
            unresolved_count = stats.get(severity, 0)
            resolved_count = resolved_stats.get(severity, 0)
            total_count = unresolved_count + resolved_count
            if total_count > 0:
                emoji = SEVERITY_EMOJI.get(severity, '⚪')
                report_lines.append(f"| {emoji} {severity} | {unresolved_count} | {resolved_count} | {total_count} |")
        report_lines.append("\n")
        
        # 总体统计
        total_unresolved = sum(stats.values())
        total_resolved = sum(resolved_stats.values())
        total_all = total_unresolved + total_resolved
        if total_resolved > 0:
            report_lines.append(f"**总计**: 未修复 {total_unresolved} 个，已修复 {total_resolved} 个，共 {total_all} 个问题\n")
        else:
            report_lines.append(f"**总计**: {total_unresolved} 个未修复问题\n")
        report_lines.append("\n")
        
        report_lines.append("---\n")
        
        # 判断是否有问题（基于 measures 或 issues）
        has_any_issues = (
            int(measures.get('bugs', 0) or 0) > 0 or
            int(measures.get('vulnerabilities', 0) or 0) > 0 or
            int(measures.get('code_smells', 0) or 0) > 0 or
            len(issues) > 0
        )
        
        # 详细问题列表（只显示未修复的问题）
        if issues:
            report_lines.append("## 📝 详细问题列表（仅显示未修复的问题）\n")
            if total_resolved > 0:
                report_lines.append(f"> ✅ **已修复 {total_resolved} 个问题，已从列表中移除**\n")
            report_lines.append("> 💡 **提示**: 点击文件路径可在 SonarQube 中查看详情\n\n")
            
            # 按文件分组
            sorted_files = sorted(organized.keys())
            
            for file_path in sorted_files:
                file_issues = organized[file_path]
                total_count = sum(len(issues) for issues in file_issues.values())
                
                report_lines.append(f"### 📄 {file_path}\n")
                report_lines.append(f"**问题总数**: {total_count}\n\n")
                
                # 按严重程度排序
                for severity in SEVERITY_ORDER:
                    if severity not in file_issues:
                        continue
                        
                    issues_list = file_issues[severity]
                    emoji = SEVERITY_EMOJI.get(severity, '⚪')
                    
                    report_lines.append(f"#### {emoji} {severity} ({len(issues_list)} 个)\n\n")
                    
                    for issue in issues_list:
                        line = issue.get('line', 'N/A')
                        message = issue.get('message', '无描述')
                        rule = issue.get('rule', '')
                        issue_key = issue.get('key', '')
                        
                        # 获取规则详情
                        rule_info = self.get_rule_info(rule)
                        rule_name = rule_info.get('name', rule) if rule_info else rule
                        
                        report_lines.append(f"**行 {line}**: {message}\n")
                        report_lines.append(f"- **规则**: {rule_name} (`{rule}`)\n")
                        
                        # 添加修复建议（如果有）
                        if rule_info and rule_info.get('htmlDescription'):
                            desc = rule_info.get('htmlDescription', '')
                            # 简单清理 HTML
                            desc = desc.replace('<p>', '').replace('</p>', '\n').strip()
                            if desc:
                                report_lines.append(f"- **说明**: {desc[:200]}...\n")
                        
                        # SonarQube 链接
                        issue_url = f"{self.host_url}/project/issues?id={self.project_key}&open={issue_key}"
                        report_lines.append(f"- **查看详情**: [SonarQube 链接]({issue_url})\n")
                        report_lines.append("\n")
                    
                    report_lines.append("\n")
                
                report_lines.append(MARKDOWN_SEPARATOR)
            
            # 修复建议（仅在有问题时显示）
            report_lines.append("## 🔧 修复建议\n\n")
            report_lines.append("1. **优先处理 BLOCKER 和 CRITICAL 级别的问题**，这些通常是安全漏洞或严重缺陷\n")
            report_lines.append("2. **逐步修复 MAJOR 级别的问题**，这些会影响代码质量\n")
            report_lines.append("3. **定期运行扫描**，确保问题数量持续下降\n")
            report_lines.append("4. **在 SonarQube 中查看详细说明**，每个问题都有具体的修复建议\n\n")
        elif has_any_issues and total_unresolved == 0:
            # 有问题但都已修复的情况
            report_lines.append("## ✅ 代码质量检查结果\n\n")
            report_lines.append("🎉 **恭喜！所有问题已修复！**\n\n")
            report_lines.append(f"本次扫描共发现 {total_all} 个问题，已全部修复。\n\n")
            if total_resolved > 0:
                report_lines.append("### 已修复问题统计\n\n")
                for severity in SEVERITY_ORDER:
                    count = resolved_stats.get(severity, 0)
                    if count > 0:
                        emoji = SEVERITY_EMOJI.get(severity, '⚪')
                        report_lines.append(f"- {emoji} **{severity}**: {count} 个\n")
                report_lines.append("\n")
            report_lines.append("代码质量良好，继续保持！\n\n")
            report_lines.append(MARKDOWN_SEPARATOR)
        else:
            # 完全没有问题的情况
            report_lines.append("## ✅ 代码质量检查结果\n\n")
            report_lines.append("🎉 **恭喜！代码扫描未发现任何问题！**\n\n")
            report_lines.append("代码质量良好，继续保持！\n\n")
            report_lines.append(MARKDOWN_SEPARATOR)
        
        report_lines.append(MARKDOWN_SEPARATOR)
        report_lines.append("*报告由 SonarQube Reporter 自动生成*\n")
        
        # 写入文件
        report_content = '\n'.join(report_lines)
        output_path = Path(output_file)
        output_path.write_text(report_content, encoding='utf-8')
        
        # 保存到 reports 目录并创建索引
        reports_dir = Path('reports')
        reports_dir.mkdir(exist_ok=True)
        
        # 生成带项目名称和时间戳的文件名
        timestamp = report_time.strftime('%Y%m%d_%H%M%S')
        if latest_analysis:
            analysis_id = latest_analysis.get('id', 'unknown')
            report_filename = f"{self.project_key}_{timestamp}_{analysis_id[:8]}.md"
        else:
            report_filename = f"{self.project_key}_{timestamp}.md"
        
        report_path = reports_dir / report_filename
        report_path.write_text(report_content, encoding='utf-8')
        
        # 更新报告索引
        self.update_report_index(report_path, latest_analysis, stats, report_time)
        
        # 上传报告到企业微信
        media_id = self.upload_report_to_wechat(report_path, latest_analysis)
        
        print("\n✅ 报告已生成:")
        print(f"   - 当前目录: {output_path.absolute()}")
        print(f"   - 历史报告: {report_path.absolute()}")
        if media_id:
            print(f"   - 企业微信 media_id: {media_id}")
        
        return output_path
    
    def _build_multipart_form_data(self, filename: str, file_content: bytes) -> tuple:
        """构建 multipart/form-data 请求体（企业微信官方格式）
        返回: (body_bytes, content_type_header)
        """
        # 生成边界字符串（简单随机字符串）
        boundary = os.urandom(16).hex()
        crlf = b'\r\n'
        data_list = []
        
        # 确保文件内容是 bytes
        if isinstance(file_content, str):
            file_content = file_content.encode('utf-8')
        
        file_length = len(file_content)
        
        # 开始边界
        data_list.append(('--' + boundary).encode('utf-8'))
        
        disposition = f'Content-Disposition: form-data; name="media";filename="{filename}"; filelength={file_length}'
        data_list.append(disposition.encode('utf-8'))
        
        # Content-Type
        data_list.append(b'Content-Type: application/octet-stream')
        
        # 空行（分隔头部和内容）
        data_list.append(b'')
        
        # 文件内容
        data_list.append(file_content)
        
        # 结束边界
        data_list.append(('--' + boundary + '--').encode('utf-8'))
        
        # 最后添加一个空行（官方示例中有）
        data_list.append(b'')
        
        # 用 \r\n 连接
        body = crlf.join(data_list)
        content_type_header = f'multipart/form-data; boundary={boundary}'
        
        return body, content_type_header
    
    def upload_report_to_wechat(self, report_path: Path, analysis: Optional[Dict]) -> Optional[str]:
        """上传报告到企业微信"""
        if not self.wechat_key:
            print("\n⚠️  未配置企业微信 webhook，跳过上传")
            return None
        
        try:
            if not report_path.exists():
                print(f"⚠️  警告: 报告文件不存在: {report_path}")
                return None
            
            print("\n📤 正在上传报告到企业微信...")
            
            # 步骤1: 上传文件
            upload_url = "https://qyapi.weixin.qq.com/cgi-bin/webhook/upload_media"
            
            # 读取文件内容
            if not report_path.exists():
                print(f"⚠️  警告: 报告文件不存在: {report_path}")
                return None
            
            file_size = report_path.stat().st_size
            if file_size == 0:
                print(f"⚠️  警告: 报告文件为空: {report_path}")
                return None
            
            print(f"   文件大小: {file_size} 字节")
            print(f"   文件路径: {report_path}")
            
            with open(report_path, 'rb') as f:
                file_content = f.read()
            
            if len(file_content) == 0:
                print("⚠️  警告: 读取的文件内容为空")
                return None
            
            print(f"   读取内容大小: {len(file_content)} 字节")
            
            # 构建 multipart/form-data（企业微信格式，简化版）
            try:
                body, content_type = self._build_multipart_form_data(report_path.name, file_content)
                print(f"   请求体大小: {len(body)} 字节")
                print(f"   Content-Type: {content_type}")
            except Exception as e:
                print(f"❌ 构建 multipart/form-data 失败: {e}")
                import traceback
                traceback.print_exc()
                return None
            
            # 将 key 和 type 作为 URL 参数
            upload_params = {
                'key': self.wechat_key,
                'type': 'file'
            }
            parsed = urlparse(upload_url)
            query = urlencode(upload_params)
            full_url = urlunparse((
                parsed.scheme, parsed.netloc, parsed.path,
                parsed.params, query, parsed.fragment
            ))
            
            # 发送请求
            req = Request(full_url, data=body, method='POST')
            req.add_header('Content-Type', content_type)
            
            with urlopen(req, timeout=60) as response:
                if response.getcode() != 200:
                    response_text = response.read().decode('utf-8')
                    print(f"❌ 上传文件失败: HTTP {response.getcode()}")
                    print(f"   响应: {response_text}")
                    return None
                
                upload_result = json.loads(response.read().decode('utf-8'))
            
            if upload_result.get('errcode') != 0:
                print(f"❌ 上传文件失败: {upload_result.get('errmsg', '未知错误')}")
                return None
            
            media_id = upload_result.get('media_id')
            print(f"✅ 文件上传成功，media_id: {media_id}")
            
            # 步骤2: 发送消息到群
            send_url = "https://qyapi.weixin.qq.com/cgi-bin/webhook/send"
            send_params = {'key': self.wechat_key}
            
            # 构建消息内容
            analysis_info = ""
            if analysis:
                analysis_id = analysis.get('id', 'N/A')
                analysis_time = analysis.get('executedAt', 'N/A')
                analysis_info = f"\n**分析任务ID**: `{analysis_id}`\n**分析时间**: {analysis_time}"
            
            message_body = {
                "msgtype": "file",
                "file": {
                    "media_id": media_id
                }
            }
            
            # 先发送文件
            parsed = urlparse(send_url)
            query = urlencode(send_params)
            full_url = urlunparse((
                parsed.scheme, parsed.netloc, parsed.path,
                parsed.params, query, parsed.fragment
            ))
            
            body_data = json.dumps(message_body).encode('utf-8')
            req = Request(full_url, data=body_data, method='POST')
            req.add_header('Content-Type', CONTENT_TYPE_JSON)
            
            with urlopen(req, timeout=30) as response:
                if response.getcode() != 200:
                    print(f"❌ 发送消息失败: HTTP {response.getcode()}")
                    return None
                
                send_result = json.loads(response.read().decode('utf-8'))
            
            if send_result.get('errcode') != 0:
                print(f"❌ 发送消息失败: {send_result.get('errmsg', '未知错误')}")
                return None
            
            print("✅ 报告已发送到企业微信群")
            
            # 可选：发送一条文本消息说明
            dashboard_url = f"{self.host_url}/dashboard?id={self.project_key}"
            issues_url = f"{self.host_url}/project/issues?id={self.project_key}"
            
            text_message = {
                "msgtype": "markdown",
                "markdown": {
                    "content": "## 📊 SonarQube 代码扫描报告\n\n"
                              f"**项目**: `{self.project_key}`\n"
                              f"**报告文件**: `{report_path.name}`\n"
                              f"**生成时间**: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}"
                              f"{analysis_info}\n\n"
                              "📎 请查看上方文件获取完整报告。\n\n"
                              "🔗 **SonarQube 链接**:\n"
                              f"- [项目仪表板]({dashboard_url})\n"
                              f"- [问题列表]({issues_url})"
                }
            }
            
            body_data = json.dumps(text_message).encode('utf-8')
            req = Request(full_url, data=body_data, method='POST')
            req.add_header('Content-Type', CONTENT_TYPE_JSON)
            urlopen(req, timeout=30)
            
            return media_id
            
        except Exception as e:
            print(f"⚠️  警告: 上传到企业微信失败: {e}")
            import traceback
            traceback.print_exc()
            return None
    
    def update_report_index(self, report_path: Path, analysis: Optional[Dict], stats: Dict, report_time: datetime):
        """更新报告索引文件"""
        index_file = Path('reports') / 'index.json'
        
        # 读取现有索引
        index_data = []
        if index_file.exists():
            try:
                index_data = json.loads(index_file.read_text(encoding='utf-8'))
            except SystemExit:
                raise
            except Exception:
                index_data = []
        
        # 添加新报告信息
        report_info = {
            'timestamp': report_time.strftime('%Y-%m-%d %H:%M:%S'),
            'filename': report_path.name,
            'path': str(report_path),
            'analysis_id': analysis.get('id', 'N/A') if analysis else 'N/A',
            'analysis_time': analysis.get('executedAt', 'N/A') if analysis else 'N/A',
            'stats': dict(stats),
            'total_issues': sum(stats.values()),
            'sonarqube_url': f"{self.host_url}/dashboard?id={self.project_key}"
        }
        
        index_data.append(report_info)
        
        # 只保留最近 50 个报告
        # index_data = index_data[-50:]
        
        # 写入索引文件
        index_file.write_text(json.dumps(index_data, indent=2, ensure_ascii=False), encoding='utf-8')
        
        # 生成 Markdown 格式的索引
        index_md = Path('reports') / 'README.md'
        md_lines = ["# SonarQube 扫描报告索引\n", f"**最后更新**: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}\n", f"\n{MARKDOWN_SEPARATOR}"]
        md_lines.append("## 报告列表\n\n")
        md_lines.append("| 时间 | 分析任务ID | 问题总数 | 报告文件 |\n")
        md_lines.append("|------|-----------|---------|---------|\n")
        
        for report in reversed(index_data):  # 最新的在前
            analysis_id_short = report['analysis_id'][:8] if report['analysis_id'] != 'N/A' else 'N/A'
            md_lines.append(f"| {report['timestamp']} | `{analysis_id_short}` | {report['total_issues']} | [{report['filename']}](./{report['filename']}) |\n")
        
        md_lines.append(f"\n{MARKDOWN_SEPARATOR}")
        md_lines.append("## 使用说明\n\n")
        md_lines.append("1. 每个报告文件包含完整的扫描结果和问题详情\n")
        md_lines.append("2. 报告文件名格式: `项目名称_YYYYMMDD_HHMMSS_任务ID.md`\n")
        md_lines.append("3. 可以通过分析任务ID在 SonarQube 中查找对应的分析记录\n")
        md_lines.append("4. 查看最新报告: 按时间倒序排列，最新的在最上面\n")
        
        index_md.write_text(''.join(md_lines), encoding='utf-8')


def main():
    import argparse
    
    parser = argparse.ArgumentParser(description='生成 SonarQube 代码扫描报告')
    parser.add_argument('--host', default=os.getenv('SONAR_HOST', 'http://localhost:9000'), help='SonarQube 服务器地址（可通过 SONAR_HOST 环境变量设置）')
    parser.add_argument('--token', required=True, help='SonarQube Token')
    parser.add_argument('--project', default=os.getenv('SONAR_PROJECT', 'audit-backend'), help='项目 Key（可通过 SONAR_PROJECT 环境变量设置）')
    parser.add_argument('--output', default='sonar-report.md', help='输出文件路径')
    parser.add_argument('--wechat-key', help='企业微信 webhook key（用于上传和发送）')
    
    args = parser.parse_args()
    
    # 从环境变量读取（如果命令行未提供）
    wechat_key = args.wechat_key or os.getenv('WECHAT_KEY')
    
    print("=" * 60)
    print("SonarQube 代码扫描报告生成工具")
    print("=" * 60)
    
    reporter = SonarQubeReporter(
        args.host, 
        args.token, 
        args.project,
        wechat_key=wechat_key
    )
    
    # 获取问题（包含已修复的统计）
    issues, resolved_stats = reporter.get_issues(include_resolved=True)
    
    total_unresolved = len(issues)
    total_resolved = sum(resolved_stats.values())
    
    if total_unresolved == 0 and total_resolved == 0:
        print("✅ 没有发现任何问题！代码质量很好！")
        print("\n正在生成报告...")
        # 创建一个空的问题列表用于生成报告
        output_path = reporter.generate_markdown_report([], {}, args.output)
        print(f"\n💡 查看完整报告: {output_path.absolute()}")
        return
    
    if total_unresolved == 0:
        print(f"🎉 所有问题已修复！共修复了 {total_resolved} 个问题")
    else:
        print(f"\n共发现 {total_unresolved} 个未修复问题")
        if total_resolved > 0:
            print(f"✅ 已修复 {total_resolved} 个问题（已从报告中排除）")
    
    # 生成报告
    output_path = reporter.generate_markdown_report(issues, resolved_stats, args.output)
    
    print("\n📊 报告统计:")
    stats = defaultdict(int)
    for issue in issues:
        stats[issue.get('severity', 'INFO')] += 1
    
    print("  未修复问题:")
    for severity in SEVERITY_ORDER:
        count = stats.get(severity, 0)
        if count > 0:
            emoji = SEVERITY_EMOJI.get(severity, '⚪')
            print(f"    {emoji} {severity}: {count}")
    
    if total_resolved > 0:
        print("  已修复问题:")
        for severity in SEVERITY_ORDER:
            count = resolved_stats.get(severity, 0)
            if count > 0:
                emoji = SEVERITY_EMOJI.get(severity, '⚪')
                print(f"    {emoji} {severity}: {count}")
    
    print(f"\n💡 查看完整报告: {output_path.absolute()}")


if __name__ == '__main__':
    main()

