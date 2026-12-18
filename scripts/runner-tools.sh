#!/usr/bin/env bash
# Installs git, helm and kubectl into a new-style Harness delegate ("runner") pod.
# The 3.x delegate image ships without them, but the deploy steps run on the
# delegate itself and need git (fetch the chart), helm and kubectl (deploy it).
#
# Usage: ./scripts/runner-tools.sh dev      # -> context k3d-dev, deployment dev-runner
#        ./scripts/runner-tools.sh prod     # -> context k3d-prod, deployment prod-runner
#
# NOTE: this installs into the running pod, so it must be re-run if the pod restarts.
set -euo pipefail
env=${1:?usage: runner-tools.sh dev|prod}

kubectl --context "k3d-${env}" -n harness exec "deploy/${env}-runner" -- bash -c '
set -e
HELM_VERSION=v3.22.1
KUBECTL_VERSION=v1.35.0
ARCH=arm64; [ "$(uname -m)" = x86_64 ] && ARCH=amd64

microdnf install -y git tar gzip >/tmp/dnf.log 2>&1 || { tail -5 /tmp/dnf.log; exit 1; }

cd /tmp
curl -fsSLO "https://get.helm.sh/helm-${HELM_VERSION}-linux-${ARCH}.tar.gz"
curl -fsSL "https://get.helm.sh/helm-${HELM_VERSION}-linux-${ARCH}.tar.gz.sha256sum" | sha256sum -c -
tar -xzf "helm-${HELM_VERSION}-linux-${ARCH}.tar.gz"
install -m 0755 "linux-${ARCH}/helm" /usr/local/bin/helm

curl -fsSLO "https://dl.k8s.io/release/${KUBECTL_VERSION}/bin/linux/${ARCH}/kubectl"
echo "$(curl -fsSL "https://dl.k8s.io/release/${KUBECTL_VERSION}/bin/linux/${ARCH}/kubectl.sha256")  kubectl" | sha256sum -c -
install -m 0755 kubectl /usr/local/bin/kubectl

rm -rf /tmp/helm-* /tmp/linux-* /tmp/kubectl
git --version
helm version --short
kubectl version --client | head -1
'
