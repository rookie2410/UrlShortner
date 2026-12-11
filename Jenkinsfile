
pipeline {
    agent any

    parameters {
    string(
        name: 'APP_HOST',
        defaultValue: '172.31.23.48',
        description: 'Private IP address of the Application EC2 server'
    )

    string(
        name: 'APP_PUBLIC_IP',
        defaultValue: '3.87.133.143',
        description: 'Public IP address of the Application EC2 server'
    )
}

    environment {
        BACKEND_IMAGE  = 'rookie241099/shortlink-backend'
        FRONTEND_IMAGE = 'rookie241099/shortlink-frontend'
        APP_USER       = 'ubuntu'
        DEPLOY_DIR     = '/opt/shortlink'
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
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
                        --build-arg VITE_API_BASE_URL=http://${APP_PUBLIC_IP}:8000/api/v1 \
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
                            "mkdir -p ${DEPLOY_DIR}"

                        echo "Transferring Compose configuration..."

                        scp docker-compose.yml \
                            ${APP_USER}@${APP_HOST}:${DEPLOY_DIR}/docker-compose.yml

                        echo "Transferring complete environment file..."

                        scp "$ENV_FILE" \
                            ${APP_USER}@${APP_HOST}:${DEPLOY_DIR}/.env

                        echo "Setting environment file permissions..."

                        ssh ${APP_USER}@${APP_HOST} \
                            "chmod 600 ${DEPLOY_DIR}/.env"

                        echo "Updating public IP configuration..."

                        ssh ${APP_USER}@${APP_HOST} \
                            "cd ${DEPLOY_DIR} && \
                            python3 - ${APP_PUBLIC_IP} <<'PY'
    import sys
    from pathlib import Path

    public_ip = sys.argv[1]
    env_file = Path('.env')

    updates = {
        'PUBLIC_BASE_URL': f'http://{public_ip}:8000',
        'FRONTEND_API_BASE_URL': f'http://{public_ip}:8000/api/v1',
        'VITE_API_BASE_URL': f'http://{public_ip}:8000/api/v1',
        'ALLOWED_FRONTEND_ORIGINS': f'http://{public_ip}:8080',
    }

    lines = env_file.read_text().splitlines()
    updated = set()
    result = []

    for line in lines:
        stripped = line.strip()

        if not stripped or stripped.startswith('#') or '=' not in line:
            result.append(line)
            continue

        key = line.split('=', 1)[0].strip()

        if key in updates:
            result.append(f'{key}={updates[key]}')
            updated.add(key)
        else:
            result.append(line)

    missing = set(updates) - updated

    if missing:
        raise SystemExit(
            'Missing expected environment keys: ' + ', '.join(sorted(missing))
        )

    env_file.write_text('\\n'.join(result) + '\\n')
    print('Updated public IP configuration successfully.')
    PY"

                        echo "Stopping and removing previous containers..."

                        ssh ${APP_USER}@${APP_HOST} \
                            "cd ${DEPLOY_DIR} && docker compose down"
                            
                        echo "Pulling Docker images: ${IMAGE_TAG}"

                        ssh ${APP_USER}@${APP_HOST} \
                            "cd ${DEPLOY_DIR} && \
                            IMAGE_TAG=${IMAGE_TAG} docker compose pull"

                        echo "Starting application..."

                        ssh ${APP_USER}@${APP_HOST} \
                            "cd ${DEPLOY_DIR} && \
                            IMAGE_TAG=${IMAGE_TAG} docker compose up -d \
                            --remove-orphans --wait --wait-timeout 120"

                        echo "Deployment status..."

                        ssh ${APP_USER}@${APP_HOST} \
                            "cd ${DEPLOY_DIR} && docker compose ps"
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

