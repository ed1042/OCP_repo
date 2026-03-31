#!/usr/bin/env bash
set -euo pipefail

IDP_TYPE="${IDP_TYPE:-htpasswd}"
EXPECTED_DEFAULT_STORAGECLASS="${EXPECTED_DEFAULT_STORAGECLASS:-}"

if ! command -v oc >/dev/null 2>&1; then
  echo "ERROR: oc not found in PATH"
  exit 1
fi

oc whoami >/dev/null

echo "Validating image registry"
oc wait clusteroperator/image-registry --for=condition=Available --timeout=30m
oc -n openshift-image-registry wait deployment/image-registry --for=condition=Available --timeout=30m

echo "Validating identity provider: ${IDP_TYPE}"
case "$IDP_TYPE" in
  htpasswd)
    oc get oauth cluster -o jsonpath='{range .spec.identityProviders[*]}{.name}{"\n"}{end}' | grep -Fxq 'local-htpasswd'
    ;;
  ldap)
    oc get oauth cluster -o jsonpath='{range .spec.identityProviders[*]}{.name}{"\n"}{end}' | grep -Fxq 'corp-ldap'
    ;;
  *)
    echo "ERROR: unsupported IDP_TYPE=${IDP_TYPE}"
    exit 1
    ;;
esac

echo "Validating storage classes"
default_count="$(oc get storageclass -o jsonpath='{range .items[*]}{.metadata.annotations.storageclass\.kubernetes\.io/is-default-class}{"\n"}{end}' | grep -c '^true$' || true)"
if [ "$default_count" -lt 1 ]; then
  echo "ERROR: no default storage class is set"
  exit 1
fi

if [ -n "$EXPECTED_DEFAULT_STORAGECLASS" ]; then
  actual_default="$(oc get storageclass -o jsonpath='{range .items[*]}{.metadata.name}{" "}{.metadata.annotations.storageclass\.kubernetes\.io/is-default-class}{"\n"}{end}' | awk '$2 == "true" {print $1}' | head -n1)"
  if [ "$actual_default" != "$EXPECTED_DEFAULT_STORAGECLASS" ]; then
    echo "ERROR: expected default storageclass '$EXPECTED_DEFAULT_STORAGECLASS' but found '$actual_default'"
    exit 1
  fi
fi

echo "Day 1 validation completed successfully"
