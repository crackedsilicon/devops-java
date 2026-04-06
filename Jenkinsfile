pipeline {
    agent any

    options {
        disableConcurrentBuilds()
    }

    environment {
        SONAR_HOST_URL = "${env.SONAR_HOST_URL ?: 'http://sonarqube:9000'}"
        SONAR_TOKEN = "${env.SONAR_TOKEN ?: ''}"
        SONAR_PROJECT_KEY = "student-directory-api"
        APP_IMAGE = "student-directory-api:latest"
        APP_CONTAINER = "student-directory-api"
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Build & Unit Test') {
            steps {
                sh 'mvn -B clean test'
            }
            post {
                always {
                    junit 'target/surefire-reports/*.xml'
                }
            }
        }

        stage('Coverage Report') {
            steps {
                sh 'mvn -B jacoco:report'
            }
        }

        stage('SonarQube Scan') {
            steps {
                sh '''
                    if [ -z "${SONAR_TOKEN}" ]; then
                      echo "SONAR_TOKEN is not set. Configure SONAR_TOKEN in Jenkins environment (.env for docker-compose)."
                      exit 1
                    fi

                    mvn -B verify sonar:sonar \
                        -DskipTests \
                        -Dsonar.projectKey=${SONAR_PROJECT_KEY} \
                        -Dsonar.host.url=${SONAR_HOST_URL} \
                        -Dsonar.token=${SONAR_TOKEN}
                '''
            }
        }

        stage('Quality Gate') {
            steps {
                sh '''
                    SONAR_CURL_AUTH="-u ${SONAR_TOKEN}:"

                    CE_TASK_ID=$(grep -E '^ceTaskId=' target/sonar/report-task.txt | cut -d'=' -f2)
                    if [ -z "$CE_TASK_ID" ]; then
                      echo "Could not read ceTaskId from Sonar report"
                      exit 1
                    fi

                    echo "Waiting for SonarQube analysis task: $CE_TASK_ID"
                    for i in $(seq 1 30); do
                      TASK_JSON=$(curl -s $SONAR_CURL_AUTH "${SONAR_HOST_URL}/api/ce/task?id=${CE_TASK_ID}")
                      TASK_STATUS=$(echo "$TASK_JSON" | jq -r '.task.status')

                      if [ "$TASK_STATUS" = "SUCCESS" ]; then
                        ANALYSIS_ID=$(echo "$TASK_JSON" | jq -r '.task.analysisId')
                        GATE_STATUS=$(curl -s $SONAR_CURL_AUTH "${SONAR_HOST_URL}/api/qualitygates/project_status?analysisId=${ANALYSIS_ID}" | jq -r '.projectStatus.status')
                        echo "Quality Gate status: $GATE_STATUS"
                        if [ "$GATE_STATUS" != "OK" ]; then
                          echo "Pipeline blocked by SonarQube Quality Gate"
                          exit 1
                        fi
                        exit 0
                      fi

                      if [ "$TASK_STATUS" = "FAILED" ] || [ "$TASK_STATUS" = "CANCELED" ]; then
                        echo "Sonar task failed with status: $TASK_STATUS"
                        exit 1
                      fi

                      sleep 5
                    done

                    echo "Timeout waiting for SonarQube quality gate"
                    exit 1
                '''
            }
        }

        stage('Package') {
            steps {
                sh 'mvn -B package -DskipTests'
            }
        }

        stage('Containerize & Deploy') {
            steps {
                sh '''
                    docker build -t ${APP_IMAGE} .
                    docker rm -f ${APP_CONTAINER} || true
                    docker run -d --name ${APP_CONTAINER} -p 8081:8080 ${APP_IMAGE}
                '''
            }
        }
    }
}
