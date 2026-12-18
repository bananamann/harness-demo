#!/usr/bin/env bash
# Installs one Harness delegate in each cluster (k3d-dev, k3d-prod).
# The delegate only makes outbound HTTPS calls to Harness, so the local
# clusters need no inbound access from the internet.
#
# Reads from .env in the repo root (gitignored):
#   HARNESS_ACCOUNT_ID=...
#   HARNESS_DELEGATE_TOKEN=...
#   HARNESS_MANAGER_ENDPOINT=https://app.harness.io   # copy from the Harness "New Delegate" helm command
set -euo pipefail
cd "$(dirname "$0")/.."
set -a; source .env; set +a
: "${HARNESS_ACCOUNT_ID:?set in .env}" "${HARNESS_DELEGATE_TOKEN:?set in .env}"
ENDPOINT="${HARNESS_MANAGER_ENDPOINT:-https://app.harness.io}"

helm repo add harness-delegate https://app.harness.io/storage/harness-download/delegate-helm-chart/ >/dev/null
helm repo update harness-delegate >/dev/null

for env in dev prod; do
  # The delegate name doubles as its selector tag: k3d-dev / k3d-prod.
  helm --kube-context "k3d-${env}" upgrade -i "k3d-${env}" harness-delegate/harness-delegate-ng \
    --namespace harness-delegate-ng --create-namespace \
    --set delegateName="k3d-${env}" \
    --set accountId="${HARNESS_ACCOUNT_ID}" \
    --set delegateToken="${HARNESS_DELEGATE_TOKEN}" \
    --set managerEndpoint="${ENDPOINT}" \
    --set replicas=1
done

for env in dev prod; do
  kubectl --context "k3d-${env}" -n harness-delegate-ng rollout status deploy "k3d-${env}" --timeout=5m
done
