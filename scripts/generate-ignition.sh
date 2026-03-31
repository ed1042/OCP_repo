#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CLUSTER_INSTALL_DIR="${CLUSTER_INSTALL_DIR:-${ROOT_DIR}/cluster-install}"
OVERWRITE="${OVERWRITE:-true}"

if ! command -v openshift-install >/dev/null 2>&1; then
  echo "ERROR: openshift-install binary not found in PATH"
  exit 1
fi

if [ ! -f "${CLUSTER_INSTALL_DIR}/install-config.yaml" ]; then
  echo "ERROR: ${CLUSTER_INSTALL_DIR}/install-config.yaml not found"
  exit 1
fi

if [ "$OVERWRITE" = "true" ]; then
  rm -rf \
    "${CLUSTER_INSTALL_DIR}/auth" \
    "${CLUSTER_INSTALL_DIR}/openshift" \
    "${CLUSTER_INSTALL_DIR}/bootstrap.ign" \
    "${CLUSTER_INSTALL_DIR}/master.ign" \
    "${CLUSTER_INSTALL_DIR}/worker.ign" \
    "${CLUSTER_INSTALL_DIR}/metadata.json"
fi

echo "Generating install manifests..."
openshift-install create manifests --dir "${CLUSTER_INSTALL_DIR}"

echo "Generating ignition configs..."
openshift-install create ignition-configs --dir "${CLUSTER_INSTALL_DIR}"

echo "Ignition generation completed in ${CLUSTER_INSTALL_DIR}"
