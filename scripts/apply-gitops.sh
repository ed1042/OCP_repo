#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
GITOPS_DIR="${ROOT_DIR}/gitops"

if ! command -v oc >/dev/null 2>&1; then
  echo "ERROR: oc not found in PATH"
  exit 1
fi

oc whoami >/dev/null

echo "Ensuring Argo CD instance is available before bootstrap"
oc -n openshift-gitops wait deployment/openshift-gitops-server --for=condition=Available --timeout=30m

echo "Applying GitOps project and applications"
oc apply -k "${GITOPS_DIR}"

echo "GitOps bootstrap manifests applied"
