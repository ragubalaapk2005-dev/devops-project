pipeline {
    agent any

    environment {
        // Placeholder: replaced by the real container ID in the Run stage
        CONTAINER_ID   = 'none'
        // Folder containing the Dockerfile. Change this if yours is elsewhere.
        DIR_PATH       = 'C:/Users/ragub/Documents/devops-project'
        SUM_PY_PATH    = "${DIR_PATH}/sum.py"
        TEST_FILE_PATH = "${DIR_PATH}/test_variables.txt"
        IMAGE_NAME     = 'sum-python'
    }

    stages {
        stage('Build') {
            steps {
                script {
                    if (!fileExists(SUM_PY_PATH)) {
                        error "sum.py not found at ${SUM_PY_PATH}: check DIR_PATH"
                    }
                }
                bat "docker build -t ${IMAGE_NAME} \"${DIR_PATH}\""
            }
        }

        stage('Run') {
            steps {
                script {
                    def output = bat(script: "docker run -d ${IMAGE_NAME}", returnStdout: true)
                    def lines = output.trim().split('\n')
                    // No "def" here: the value must stay available in the next stages
                    CONTAINER_ID = lines[-1].trim()
                    echo "Container started: ${CONTAINER_ID}"
                }
            }
        }

        stage('Test') {
            steps {
                script {
                    def testLines = readFile(TEST_FILE_PATH).split('\n')
                    for (line in testLines) {
                        // Skip empty lines (for example at the end of the file)
                        if (line.trim().isEmpty()) {
                            continue
                        }

                        def values = line.trim().split(' ')
                        def arg1 = values[0]
                        def arg2 = values[1]
                        def expectedSum = values[2].toFloat()

                        def output = bat(script: "docker exec ${CONTAINER_ID} python /app/sum.py ${arg1} ${arg2}", returnStdout: true)
                        def result = output.trim().split('\n')[-1].trim().toFloat()

                        if (result == expectedSum) {
                            echo "SUCCESS: ${arg1} + ${arg2} = ${result}"
                        } else {
                            error "FAILED: ${arg1} + ${arg2} returned ${result}, expected ${expectedSum}"
                        }
                    }
                }
            }
        }

        stage('Deploy') {
            steps {
                // "dockerhub-credentials" is the ID of the credential saved in Jenkins
                withCredentials([usernamePassword(credentialsId: 'dockerhub-credentials',
                                                  usernameVariable: 'DOCKERHUB_USER',
                                                  passwordVariable: 'DOCKERHUB_TOKEN')]) {
                    bat '@echo %DOCKERHUB_TOKEN%| docker login -u %DOCKERHUB_USER% --password-stdin'
                    bat 'docker tag %IMAGE_NAME% %DOCKERHUB_USER%/%IMAGE_NAME%:latest'
                    bat 'docker push %DOCKERHUB_USER%/%IMAGE_NAME%:latest'
                }
            }
        }
    }

    post {
        always {
            script {
                // Runs whether the pipeline succeeded or failed
                if (CONTAINER_ID != 'none') {
                    bat "docker stop ${CONTAINER_ID}"
                    bat "docker rm ${CONTAINER_ID}"
                }
            }
        }
    }
}
