pipeline {
  agent any
  triggers { pollSCM('H/2 * * * *') }
  options { timestamps(); disableConcurrentBuilds() }
  stages {
    stage('Checkout') { steps { checkout scm } }
    stage('Read version') {
      steps {
        script {
          env.GAME_VERSION = sh(script: "jq -er .version site/version.json", returnStdout: true).trim()
          env.IMAGE = "wyrdfall-web:${env.GAME_VERSION}-${env.BUILD_NUMBER}"
          currentBuild.displayName = "#${env.BUILD_NUMBER} v${env.GAME_VERSION}"
        }
      }
    }
    stage('Scan repo') { steps { sh 'trivy fs --scanners vuln,secret,misconfig --severity CRITICAL --exit-code 1 .' } }
    stage('Build image') { steps { sh 'docker build --pull -t "$IMAGE" .' } }
    stage('Scan image') { steps { sh 'trivy image --severity CRITICAL --ignore-unfixed --exit-code 1 "$IMAGE"' } }
    stage('Deploy') {
      steps {
        sh '''#!/bin/bash
          set -euo pipefail
          docker save "$IMAGE" | docker exec -i minikube docker load
          sed "s|IMAGE_PLACEHOLDER|$IMAGE|" k8s/wyrdfall.yaml | kubectl apply -f -
          kubectl rollout status deployment/wyrdfall-web --timeout=120s
        '''
      }
    }
    stage('Verify') {
      steps {
        sh '''#!/bin/bash
          set -euo pipefail
          LIVE=$(kubectl exec deploy/wyrdfall-web -- wget -qO- http://127.0.0.1:8080/latest | jq -r .version)
          echo "Live version: $LIVE"
          test "$LIVE" = "$GAME_VERSION"
        '''
      }
    }
  }
  post { failure { sh 'kubectl get pods || true' } }
}
