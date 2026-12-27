
pipeline {
    agent any

    parameters {
    string(
        name: 'APP_HOST',
        defaultValue: '10.0.11.112',
        description: 'Private IP address of the Application EC2 server'
    )

    string(
        name: 'APP_URL',
        defaultValue: 'shortlink-alb-1032021923.us-east-1.elb.amazonaws.com',
        description: 'shortlink AWS ALB DNS address that points to the Application EC2 server'
    )

    string(
        name: 'DB_HOST',
        defaultValue: 'shortlink-postgres.crusk0kkiyhx.us-east-1.rds.amazonaws.com',
        description: 'Database RDS endpoint address that points to the Postgres RDS server'
    )
}

    environment {
        BACKEND_IMAGE  = 'rookie241099/shortlink-backend'
        FRONTEND_IMAGE = 'rookie241099/shortlink-frontend'
        APP_USER       = 'deploy'
        DEPLOY_DIR     = '/opt/shortlink'

        // Explicitly expose build parameters
        APP_HOST       = "${params.APP_HOST}"
        APP_URL        = "${params.APP_URL}"
        DB_HOST        = "${params.DB_HOST}"

    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Backend Quality Checks') {
            steps {
                sh '''
                    docker run --rm \
                        --user "$(id -u):$(id -g)" \
                        -v "$WORKSPACE/backend:/app" \
                        -w /app \
                        python:3.12-slim \
                        sh -c '
                            python -m venv /tmp/ci-venv &&
                            export PATH="/tmp/ci-venv/bin:$PATH" &&
                            python -m pip install --no-cache-dir -e ".[test]" &&
                            ruff check . &&
                            pytest
                        '
                '''
            }
        }

        stage('Frontend Quality Checks') {
            steps {
                sh '''
                    docker run --rm \
                        --user "$(id -u):$(id -g)" \
                        -e npm_config_cache=/tmp/npm-cache \
                        -v "$WORKSPACE/frontend:/app" \
                        -w /app \
                        node:22-alpine \
                        sh -c '
                            npm ci &&
                            npm run lint &&
                            npm run test &&
                            npm run build
                        '
                '''
            }
        }

        stage('Build Docker Images') {
            steps {
                script {
                    env.IMAGE_TAG = sh(
                        script: 'git rev-parse --short=7 HEAD',
                        returnStdout: true
                    ).trim()
                }

                sh '''
                    docker build \
                        -t ${BACKEND_IMAGE}:${IMAGE_TAG} \
                        -t ${BACKEND_IMAGE}:latest \
                        -f backend/Dockerfile backend

                    docker build \
                        --build-arg VITE_API_BASE_URL=http://${APP_URL}:8000/api/v1 \
                        -t ${FRONTEND_IMAGE}:${IMAGE_TAG} \
                        -t ${FRONTEND_IMAGE}:latest \
                        -f frontend/Dockerfile frontend
                '''
            }
        }

        stage('Push to Docker Hub') {
            steps {
                withCredentials([
                    usernamePassword(
                        credentialsId: 'dockerhub-creds',
                        usernameVariable: 'DOCKER_USER',
                        passwordVariable: 'DOCKER_TOKEN'
                    )
                ]) {
                    sh '''
                        set +x
                        echo "$DOCKER_TOKEN" | docker login \
                            -u "$DOCKER_USER" --password-stdin

                        docker push ${BACKEND_IMAGE}:${IMAGE_TAG}
                        docker push ${BACKEND_IMAGE}:latest

                        docker push ${FRONTEND_IMAGE}:${IMAGE_TAG}
                        docker push ${FRONTEND_IMAGE}:latest

                        docker logout
                    '''
                }
            }
        }

        stage('Deploy to App EC2') {
            steps {
                sshagent(credentials: ['shortlink-ssh-key']) {
                    withCredentials([
                        file(
                            credentialsId: 'shortlink-env',
                            variable: 'ENV_FILE'
                        )
                    ]) {
                        sh '''
                            set -eu

                            echo "Creating deployment directory..."

                            ssh ${APP_USER}@${APP_HOST} \
                                "sudo mkdir -p ${DEPLOY_DIR} && sudo chown ${APP_USER}:${APP_USER} ${DEPLOY_DIR}"

                            echo "Transferring Docker Compose file..."

                            scp docker-compose.yml \
                                ${APP_USER}@${APP_HOST}:${DEPLOY_DIR}/docker-compose.aws.yml

                            echo "Transferring complete environment file..."

                            scp "$ENV_FILE" \
                                ${APP_USER}@${APP_HOST}:${DEPLOY_DIR}/.env.aws

                            ssh ${APP_USER}@${APP_HOST} \
                                "chmod 600 ${DEPLOY_DIR}/.env.aws"

                            echo "Transferring environment update script..."

                            scp update_env.py \
                                ${APP_USER}@${APP_HOST}:${DEPLOY_DIR}/update_env.py

                            echo "Updating public IP configuration..."

                            ssh ${APP_USER}@${APP_HOST} \
                                "python3 ${DEPLOY_DIR}/update_env.py '${APP_URL}' '${DB_HOST}'"

                            echo "Validating Docker Compose configuration..."

                            ssh ${APP_USER}@${APP_HOST} \
                                "cd ${DEPLOY_DIR} && docker compose -f docker-compose.aws.yml config --quiet"

                            echo "Stopping and removing previous containers..."

                            ssh ${APP_USER}@${APP_HOST} \
                                "cd ${DEPLOY_DIR} && docker compose stop frontend api worker && docker compose rm -f frontend api worker"

                            echo "Pulling versioned Docker images..."

                            ssh ${APP_USER}@${APP_HOST} \
                                "cd ${DEPLOY_DIR} && IMAGE_TAG=${IMAGE_TAG} docker compose pull"

                            echo "Starting new application containers..."

                            ssh ${APP_USER}@${APP_HOST} \
                                "cd ${DEPLOY_DIR} && IMAGE_TAG=${IMAGE_TAG} docker compose up -d --remove-orphans --wait --wait-timeout 120"

                            echo "Verifying deployment..."

                            ssh ${APP_USER}@${APP_HOST} \
                                "cd ${DEPLOY_DIR} && docker compose ps"

                            echo "Deployment completed."
                        '''
                    }
                }
            }
        }
    }

    post {
        always {
            sh 'docker logout >/dev/null 2>&1 || true'
        }
    }
}

