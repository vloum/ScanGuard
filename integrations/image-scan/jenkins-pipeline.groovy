// ScanGuard 镜像扫描 - Jenkins Pipeline
// 使用方法：将此内容添加到你的 Jenkinsfile 中

pipeline {
    agent any
    
    environment {
        TRIVY_VERSION = 'latest'
        BLOCK_LEVEL = 'HIGH'  // CRITICAL, HIGH, MEDIUM, LOW, NONE
        // 在 Jenkins Credentials 中配置：
        // WECHAT_KEY: 企业微信 webhook key（可选）
    }
    
    stages {
        stage('Build') {
            steps {
                script {
                    env.IMAGE_NAME = "${env.JOB_NAME}:${env.BUILD_NUMBER}"
                    sh "docker build -t ${env.IMAGE_NAME} ."
                }
            }
        }
        
        stage('Security Scan') {
            steps {
                script {
                    sh """
                        curl -sL https://raw.githubusercontent.com/your-org/ScanGuard/main/integrations/scripts/image-scan.sh | \
                        bash -s -- ${env.IMAGE_NAME} ${env.BLOCK_LEVEL} \${WECHAT_KEY}
                    """
                }
            }
            post {
                always {
                    archiveArtifacts artifacts: 'security-reports/*.md', allowEmptyArchive: true
                    publishHTML([
                        reportDir: 'security-reports',
                        reportFiles: '*.md',
                        reportName: 'Security Scan Report'
                    ])
                }
            }
        }
    }
    
    post {
        success {
            echo '✅ 镜像扫描通过'
        }
        failure {
            echo '❌ 镜像扫描失败'
        }
    }
}

