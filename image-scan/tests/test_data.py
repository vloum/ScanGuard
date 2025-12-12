"""
测试数据：模拟 Trivy JSON 报告
"""

SAMPLE_TRIVY_JSON = {
    "SchemaVersion": 2,
    "ArtifactName": "nginx:latest",
    "ArtifactType": "container_image",
    "Results": [
        {
            "Target": "nginx:latest (debian 12.2)",
            "Class": "os-pkgs",
            "Type": "debian",
            "Vulnerabilities": [
                {
                    "VulnerabilityID": "CVE-2023-12345",
                    "PkgName": "libssl1.1",
                    "PkgPath": "libssl1.1",
                    "InstalledVersion": "1.1.1n-0+deb11u4",
                    "FixedVersion": "1.1.1n-0+deb11u5",
                    "Severity": "CRITICAL",
                    "Title": "OpenSSL Security Update",
                    "Description": "A critical security vulnerability in OpenSSL",
                    "PrimaryURL": "https://avd.aquasec.com/nvd/cve-2023-12345"
                },
                {
                    "VulnerabilityID": "CVE-2023-23456",
                    "PkgName": "curl",
                    "PkgPath": "curl",
                    "InstalledVersion": "7.74.0-1.3+deb11u7",
                    "FixedVersion": "7.74.0-1.3+deb11u8",
                    "Severity": "HIGH",
                    "Title": "curl Security Update",
                    "Description": "A high severity vulnerability in curl",
                    "PrimaryURL": "https://avd.aquasec.com/nvd/cve-2023-23456"
                },
                {
                    "VulnerabilityID": "CVE-2023-34567",
                    "PkgName": "bash",
                    "PkgPath": "bash",
                    "InstalledVersion": "5.1-2+deb11u1",
                    "FixedVersion": "5.1-2+deb11u2",
                    "Severity": "MEDIUM",
                    "Title": "bash Security Update",
                    "Description": "A medium severity vulnerability in bash",
                    "PrimaryURL": "https://avd.aquasec.com/nvd/cve-2023-34567"
                },
                {
                    "VulnerabilityID": "CVE-2023-45678",
                    "PkgName": "vim",
                    "PkgPath": "vim",
                    "InstalledVersion": "2:8.2.2434-3+deb11u1",
                    "FixedVersion": "",
                    "Severity": "LOW",
                    "Title": "vim Security Update",
                    "Description": "A low severity vulnerability in vim",
                    "PrimaryURL": "https://avd.aquasec.com/nvd/cve-2023-45678"
                }
            ]
        },
        {
            "Target": "nginx:latest (alpine 3.18)",
            "Class": "os-pkgs",
            "Type": "alpine",
            "Vulnerabilities": [
                {
                    "VulnerabilityID": "CVE-2023-56789",
                    "PkgName": "openssl",
                    "PkgPath": "openssl",
                    "InstalledVersion": "3.0.8-r3",
                    "FixedVersion": "3.0.8-r4",
                    "Severity": "CRITICAL",
                    "Title": "OpenSSL Critical Update",
                    "Description": "Another critical OpenSSL vulnerability",
                    "PrimaryURL": "https://avd.aquasec.com/nvd/cve-2023-56789"
                }
            ]
        }
    ]
}

EMPTY_TRIVY_JSON = {
    "SchemaVersion": 2,
    "ArtifactName": "nginx:latest",
    "ArtifactType": "container_image",
    "Results": []
}

SINGLE_VULN_JSON = {
    "SchemaVersion": 2,
    "ArtifactName": "nginx:latest",
    "ArtifactType": "container_image",
    "Results": [
        {
            "Target": "nginx:latest (debian 12.2)",
            "Class": "os-pkgs",
            "Type": "debian",
            "Vulnerabilities": [
                {
                    "VulnerabilityID": "CVE-2023-12345",
                    "PkgName": "libssl1.1",
                    "PkgPath": "libssl1.1",
                    "InstalledVersion": "1.1.1n-0+deb11u4",
                    "FixedVersion": "1.1.1n-0+deb11u5",
                    "Severity": "CRITICAL",
                    "Title": "OpenSSL Security Update",
                    "Description": "A critical security vulnerability in OpenSSL",
                    "PrimaryURL": "https://avd.aquasec.com/nvd/cve-2023-12345"
                }
            ]
        }
    ]
}

