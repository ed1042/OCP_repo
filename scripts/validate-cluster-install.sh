#!/usr/bin/env bash
set -euo pipefail

if ! command -v oc >/dev/null 2>&1; then
  echo "ERROR: oc not found in PATH"
  exit 1
fi

oc whoami >/dev/null

echo "Waiting for all cluster operators to be Available"
oc wait clusteroperators --all --for=condition=Available --timeout=60m

echo "Waiting for all cluster operators to stop Progressing"
oc wait clusteroperators --all --for=condition=Progressing=False --timeout=60m

echo "Waiting for all cluster operators to report Degraded=False"
oc wait clusteroperators --all --for=condition=Degraded=False --timeout=60m

echo "Waiting for all machine config pools to be Updated=True"
oc wait mcp --all --for=condition=Updated=True --timeout=60m

echo "Waiting for all nodes to become Ready"
oc wait node --all --for=condition=Ready --timeout=30m

echo "Cluster Day 0/1 validation complete"
