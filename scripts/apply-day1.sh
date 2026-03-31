#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DAY1_DIR="${ROOT_DIR}/day1"

IDP_TYPE="${IDP_TYPE:-htpasswd}"          # htpasswd|ldap
STORAGE_PROFILE="${STORAGE_PROFILE:-csi}" # csi|odf
DEFAULT_STORAGECLASS_NAME="${DEFAULT_STORAGECLASS_NAME:-}"

if ! command -v oc >/dev/null 2>&1; then
  echo "ERROR: oc not found in PATH"
  exit 1
fi

oc whoami >/dev/null

set_default_storageclass() {
  local target="$1"
  local sc

  for sc in $(oc get storageclass -o jsonpath='{range .items[*]}{.metadata.name}{" "}{.metadata.annotations.storageclass\.kubernetes\.io/is-default-class}{"\n"}{end}' | awk '$2 == "true" {print $1}'); do
    if [ "$sc" != "$target" ]; then
      oc patch storageclass "$sc" --type=merge -p '{"metadata":{"annotations":{"storageclass.kubernetes.io/is-default-class":"false"}}}'
    fi
  done

  oc patch storageclass "$target" --type=merge -p '{"metadata":{"annotations":{"storageclass.kubernetes.io/is-default-class":"true"}}}'
}

echo "Applying image registry configuration"
oc apply -f "${DAY1_DIR}/image-registry/01-pvc.yaml"
oc apply -f "${DAY1_DIR}/image-registry/00-config.yaml"

echo "Applying identity provider configuration: ${IDP_TYPE}"
case "$IDP_TYPE" in
  htpasswd)
    oc apply -f "${DAY1_DIR}/idp/htpasswd/00-secret.yaml"
    oc apply -f "${DAY1_DIR}/idp/htpasswd/01-oauth.yaml"
    ;;
  ldap)
    oc apply -f "${DAY1_DIR}/idp/ldap/00-bind-secret.yaml"
    oc apply -f "${DAY1_DIR}/idp/ldap/01-oauth.yaml"
    ;;
  *)
    echo "ERROR: unsupported IDP_TYPE=${IDP_TYPE} (expected htpasswd|ldap)"
    exit 1
    ;;
esac

echo "Applying storage profile: ${STORAGE_PROFILE}"
case "$STORAGE_PROFILE" in
  csi)
    oc apply -f "${DAY1_DIR}/storage/csi/00-storageclass.yaml"
    target_sc="${DEFAULT_STORAGECLASS_NAME:-platform-csi}"
    ;;
  odf)
    oc apply -f "${DAY1_DIR}/storage/odf/00-storageclass-patch.yaml"
    target_sc="${DEFAULT_STORAGECLASS_NAME:-ocs-storagecluster-ceph-rbd}"
    ;;
  *)
    echo "ERROR: unsupported STORAGE_PROFILE=${STORAGE_PROFILE} (expected csi|odf)"
    exit 1
    ;;
esac

set_default_storageclass "$target_sc"

echo "Day 1 manifests applied successfully"
