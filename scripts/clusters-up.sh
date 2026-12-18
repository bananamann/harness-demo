#!/usr/bin/env bash
# Creates two separate single-node k3s clusters (via k3d): dev and prod.
# The app's NodePort (30080) is published on the host:
#   dev  -> http://localhost:8081
#   prod -> http://localhost:8082
# Traefik and metrics-server are disabled to leave memory for the Harness delegates.
set -euo pipefail

create() {
  local name=$1 host_port=$2
  if k3d cluster list "$name" >/dev/null 2>&1; then
    echo "cluster '$name' already exists, skipping"
    return
  fi
  k3d cluster create "$name" \
    --servers 1 --agents 0 --no-lb \
    -p "${host_port}:30080@server:0:direct" \
    --k3s-arg "--disable=traefik@server:0" \
    --k3s-arg "--disable=metrics-server@server:0" \
    --wait
}

create dev 8081
create prod 8082

kubectl --context k3d-dev get nodes
kubectl --context k3d-prod get nodes

# Namespaces the pipeline deploys into.
kubectl --context k3d-dev create namespace dev --dry-run=client -o yaml | kubectl --context k3d-dev apply -f -
kubectl --context k3d-prod create namespace prod --dry-run=client -o yaml | kubectl --context k3d-prod apply -f -
