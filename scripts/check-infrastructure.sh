#!/usr/bin/env bash
set -euo pipefail

CLUSTER_NAME="${CLUSTER_NAME:-ocp-prod}"
BASE_DOMAIN="${BASE_DOMAIN:-example.com}"
LB_HOST="${LB_HOST:-}"
API_VIP="${API_VIP:-}"
INGRESS_VIP="${INGRESS_VIP:-}"
VIRT_NODE_LIST="${VIRT_NODE_LIST:-}"

failures=0

log() {
  printf '[%s] %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$*"
}

require_cmd() {
  local cmd="$1"
  if ! command -v "$cmd" >/dev/null 2>&1; then
    log "ERROR: required command not found: $cmd"
    failures=$((failures + 1))
  fi
}

resolve_dns() {
  local fqdn="$1"
  if command -v dig >/dev/null 2>&1; then
    dig +short "$fqdn" | grep -qE '.'
  else
    getent ahosts "$fqdn" >/dev/null 2>&1
  fi
}

check_dns() {
  local fqdn="$1"
  if resolve_dns "$fqdn"; then
    log "PASS: DNS resolves for $fqdn"
  else
    log "FAIL: DNS does not resolve for $fqdn"
    failures=$((failures + 1))
  fi
}

check_port() {
  local host="$1"
  local port="$2"
  local label="$3"

  if nc -z -w 3 "$host" "$port" >/dev/null 2>&1; then
    log "PASS: $label reachable at $host:$port"
  else
    log "FAIL: $label unreachable at $host:$port"
    failures=$((failures + 1))
  fi
}

check_virtualization_flags() {
  local node="$1"

  if ssh -o BatchMode=yes -o ConnectTimeout=5 "$node" "grep -Eiq '(vmx|svm)' /proc/cpuinfo"; then
    log "PASS: virtualization flags found on $node"
  else
    log "FAIL: virtualization flags (VMX/SVM) missing or unreachable on $node"
    failures=$((failures + 1))
  fi
}

require_cmd nc
require_cmd ssh

api_fqdn="api.${CLUSTER_NAME}.${BASE_DOMAIN}"
apps_fqdn="apps.${CLUSTER_NAME}.${BASE_DOMAIN}"

log "Running DNS checks"
check_dns "$api_fqdn"
check_dns "$apps_fqdn"

log "Running load balancer connectivity checks"
if [ -n "$LB_HOST" ]; then
  check_port "$LB_HOST" 6443 "OpenShift API LB"
  check_port "$LB_HOST" 443 "OpenShift Ingress LB"
else
  log "WARN: LB_HOST is not set; skipping LB hostname checks"
fi

if [ -n "$API_VIP" ]; then
  check_port "$API_VIP" 6443 "API VIP"
fi

if [ -n "$INGRESS_VIP" ]; then
  check_port "$INGRESS_VIP" 443 "Ingress VIP"
fi

log "Running virtualization capability checks"
if [ -n "$VIRT_NODE_LIST" ]; then
  for node in $(echo "$VIRT_NODE_LIST" | tr ',' ' '); do
    check_virtualization_flags "$node"
  done
else
  if grep -Eiq '(vmx|svm)' /proc/cpuinfo; then
    log "PASS: local host has virtualization flags (VMX/SVM)"
  else
    log "WARN: local host does not expose VMX/SVM flags; set VIRT_NODE_LIST for remote node validation"
  fi
fi

if [ "$failures" -gt 0 ]; then
  log "Pre-flight failed with $failures issue(s)."
  exit 1
fi

log "Pre-flight checks completed successfully."
