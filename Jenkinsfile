pipeline {
    agent any

    tools {
        nodejs 'node24'
    }

    parameters {
        string(name: 'AWS_REGION', defaultValue: 'ap-south-1', description: 'AWS region')
        string(name: 'EKS_CLUSTER_NAME', defaultValue: 'YOUR_EKS_CLUSTER', description: 'Existing EKS cluster')
        string(name: 'DOCKERHUB_REPOSITORY', defaultValue: 'YOUR_DOCKERHUB_USERNAME/netflix-clone', description: 'Docker image repository')
    }

    environment {
        SONAR_SERVER = 'sonar-server'
        SONAR_TOKEN_CREDENTIALS = 'sonar-token'
        DOCKER_CREDENTIALS = 'dockerhub-creds'
        IMAGE_TAG = "${BUILD_NUMBER}"
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Validate project files') {
            steps {
                sh '''
                    test -f package.json
                    test -f package-lock.json
                    test -f Dockerfile
                '''
            }
        }

        stage('Install dependencies') {
            steps {
                sh 'npm ci'
            }
        }

        stage('Build and test') {
            steps {
                sh 'npm run build'
                sh 'npm test -- --watch=false'
            }
        }

        stage('SonarQube analysis') {
            steps {
                withSonarQubeEnv("${SONAR_SERVER}") {
                    sh '''
                        sonar-scanner \
                          -Dsonar.projectKey=netflix-clone \
                          -Dsonar.projectName="Netflix Clone"
                    '''
                }
            }
        }

        stage('Dependency audit') {
            steps {
                sh 'npm audit --audit-level=high'
            }
        }

        stage('Trivy filesystem scan') {
            steps {
                sh 'trivy fs --scanners vuln,secret,misconfig --exit-code 1 --severity HIGH,CRITICAL .'
            }
        }

        stage('Build container image') {
            steps {
                sh '''
                    docker build \
                      --label "org.opencontainers.image.revision=${GIT_COMMIT}" \
                      -t "${DOCKERHUB_REPOSITORY}:${IMAGE_TAG}" \
                      -t "${DOCKERHUB_REPOSITORY}:latest" .
                '''
            }
        }

        stage('Trivy image scan') {
            steps {
                sh 'trivy image --exit-code 1 --severity HIGH,CRITICAL "${DOCKERHUB_REPOSITORY}:${IMAGE_TAG}"'
            }
        }

        stage('Push image') {
            steps {
                withCredentials([usernamePassword(
                    credentialsId: "${DOCKER_CREDENTIALS}",
                    usernameVariable: 'DOCKER_USER',
                    passwordVariable: 'DOCKER_PASSWORD'
                )]) {
                    sh '''
                        set +x
                        echo "$DOCKER_PASSWORD" | docker login -u "$DOCKER_USER" --password-stdin
                        docker push "${DOCKERHUB_REPOSITORY}:${IMAGE_TAG}"
                        docker push "${DOCKERHUB_REPOSITORY}:latest"
                        docker logout
                    '''
                }
            }
        }

        stage('Deploy to EKS') {
            steps {
                sh '''
                    aws eks update-kubeconfig \
                      --region "${AWS_REGION}" \
                      --name "${EKS_CLUSTER_NAME}"
                    sed "s|IMAGE_PLACEHOLDER|${DOCKERHUB_REPOSITORY}:${IMAGE_TAG}|g" \
                      kubernetes/deployment.yaml | kubectl apply -f -
                    kubectl apply -f kubernetes/service.yaml
                    kubectl rollout status deployment/netflix-clone --timeout=180s
                '''
            }
        }
    }

    post {
        always {
            sh 'docker logout || true'
            echo "Build ${BUILD_NUMBER} finished with status: ${currentBuild.currentResult}"
        }
    }
}
