#!/usr/bin/env bash
set -euo pipefail

APPS="${APPS:-day1-bootstrap operators-olm-bootstrap}"
TIMEOUT_SECONDS="${TIMEOUT_SECONDS:-1200}"

if ! command -v oc >/dev/null 2>&1; then
  echo "ERROR: oc not found in PATH"
  exit 1
fi

oc whoami >/dev/null

wait_for_app() {
  local app="$1"
  local start now elapsed sync health

  start="$(date +%s)"
  while true; do
    sync="$(oc -n openshift-gitops get application "$app" -o jsonpath='{.status.sync.status}' 2>/dev/null || true)"
    health="$(oc -n openshift-gitops get application "$app" -o jsonpath='{.status.health.status}' 2>/dev/null || true)"

    if [ "$sync" = "Synced" ] && [ "$health" = "Healthy" ]; then
      echo "Application ${app} is Synced and Healthy"
      return 0
    fi

    now="$(date +%s)"
    elapsed=$((now - start))
    if [ "$elapsed" -gt "$TIMEOUT_SECONDS" ]; then
      echo "ERROR: timed out waiting for app ${app} (sync=${sync}, health=${health})"
      return 1
    fi

    sleep 10
  done
}

for app in $APPS; do
  wait_for_app "$app"
done

echo "GitOps validation completed successfully"
