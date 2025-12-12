// ScanGuard 代码扫描 - Jenkins Pipeline
// 使用方法：将此内容添加到你的 Jenkinsfile 中

pipeline {
    agent any
    
    environment {
        SONAR_HOST = 'https://sonar.fagougou.com'  // 修改为你的 SonarQube 地址
        // 在 Jenkins Credentials 中配置：
        // SONAR_TOKEN: SonarQube Token（必需）
        // SONAR_PROJECT: 项目 Key（可选，默认使用 JOB_NAME）
        // WECHAT_KEY: 企业微信 webhook key（可选）
    }
    
    stages {
        stage('Code Quality Scan') {
            steps {
                script {
                    def projectKey = env.SONAR_PROJECT ?: env.JOB_NAME
                    sh """
                        curl -sL https://raw.githubusercontent.com/your-org/ScanGuard/main/integrations/scripts/code-scan.sh | \
                        bash -s -- \
                          \${SONAR_TOKEN} \
                          ${projectKey} \
                          "代码审查报告.md" \
                          \${WECHAT_KEY} \
                          \${WORKSPACE}
                    """
                }
            }
            post {
                always {
                    archiveArtifacts artifacts: '代码审查报告.md,reports/*.md', allowEmptyArchive: true
                    publishHTML([
                        reportDir: '.',
                        reportFiles: '代码审查报告.md',
                        reportName: 'Code Quality Report'
                    ])
                }
            }
        }
    }
    
    post {
        success {
            echo '✅ 代码扫描完成'
        }
        failure {
            echo '❌ 代码扫描失败'
        }
    }
}

