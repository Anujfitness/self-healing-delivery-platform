pipeline {
  agent any
  options { timestamps(); timeout(time: 20, unit: 'MINUTES'); disableConcurrentBuilds() }
  environment {
    IMAGE = "devops-app:${env.BUILD_NUMBER}"
    KIND_CLUSTER = "devops-lab"
  }
  stages {
    stage('Lint + Test') {
      steps {
        dir('app') {
          sh '''
            python3 -m venv .venv && . .venv/bin/activate
            pip install -q -r requirements.txt
            flake8 app.py --max-line-length=110
            pytest -q
          '''
        }
      }
    }
    stage('Build image') {
      steps { sh 'docker build --build-arg APP_VERSION=${BUILD_NUMBER} -t $IMAGE app/' }
    }
    stage('Security scan (Trivy)') {
      steps { sh 'trivy image --exit-code 1 --severity CRITICAL --ignore-unfixed $IMAGE' }
    }
    stage('Load into cluster') {
      steps { sh 'kind load docker-image $IMAGE --name $KIND_CLUSTER' }
    }
    stage('Deploy') {
      steps { sh './scripts/deploy.sh $IMAGE' }
    }
    stage('Smoke test') {
      steps { sh './scripts/healthcheck.sh http://localhost:8080 30 95' }
    }
  }
  post {
    failure {
      echo 'Pipeline failed -> rolling back to previous release'
      sh 'kubectl -n app rollout undo deploy/devops-app || true'
    }
    always { sh 'docker image prune -f || true' }
  }
}
