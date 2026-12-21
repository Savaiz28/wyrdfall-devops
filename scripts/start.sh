#!/usr/bin/env bash
# Starts Minikube and Jenkins. Safe to run again after the Codespace restarts.
set -euo pipefail
cd "$(dirname "$0")/.."
minikube start --driver=docker --container-runtime=docker --cpus=2 --memory=3g --kubernetes-version=v1.34.0
mkdir -p "$HOME/.wyrdfall"
kubectl config view --raw --flatten --minify > "$HOME/.wyrdfall/kubeconfig"
chmod 600 "$HOME/.wyrdfall/kubeconfig"
docker build -t wyrdfall-jenkins jenkins
docker rm -f jenkins >/dev/null 2>&1 || true
# Root + docker.sock is acceptable for a private classroom demo, not for a real server.
docker run -d --name jenkins --network host -u root \
  -v jenkins_home:/var/jenkins_home \
  -v /var/run/docker.sock:/var/run/docker.sock \
  -v "$HOME/.wyrdfall/kubeconfig:/root/.kube/config:ro" \
  -e JAVA_OPTS="-Xmx1g" wyrdfall-jenkins
echo "Waiting for Jenkins..."
until curl -s -o /dev/null http://localhost:8080/login; do sleep 3; done
echo "Jenkins is on port 8080. First-time password (empty once setup is done):"
docker exec jenkins cat /var/jenkins_home/secrets/initialAdminPassword 2>/dev/null || true
