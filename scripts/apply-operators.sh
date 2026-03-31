#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OPERATORS_DIR="${ROOT_DIR}/operators"
OPERATORS="${OPERATORS:-virt,acm,acs,servicemesh,nmstate,gitops}"
CSV_TIMEOUT="${CSV_TIMEOUT:-2700}"

if ! command -v oc >/dev/null 2>&1; then
  echo "ERROR: oc not found in PATH"
  exit 1
fi

oc whoami >/dev/null

wait_for_csv() {
  local ns="$1"
  local subscription_name="$2"
  local start now elapsed current_csv phase

  start="$(date +%s)"

  while true; do
    current_csv="$(oc -n "$ns" get subscription "$subscription_name" -o jsonpath='{.status.currentCSV}' 2>/dev/null || true)"

    if [ -n "$current_csv" ]; then
      phase="$(oc -n "$ns" get csv "$current_csv" -o jsonpath='{.status.phase}' 2>/dev/null || true)"
      if [ "$phase" = "Succeeded" ]; then
        echo "CSV is ready for ${subscription_name}: ${current_csv}"
        return 0
      fi
    fi

    now="$(date +%s)"
    elapsed=$((now - start))
    if [ "$elapsed" -gt "$CSV_TIMEOUT" ]; then
      echo "ERROR: timed out waiting for CSV of subscription ${subscription_name} in ${ns}"
      return 1
    fi

    sleep 10
  done
}

apply_operator_bundle() {
  local operator="$1"
  local ns="$2"
  local sub="$3"
  local dir="${OPERATORS_DIR}/${operator}"
  local file

  echo "Applying OLM resources for ${operator}"
  shopt -s nullglob
  for file in "${dir}"/00*.yaml "${dir}"/01*.yaml "${dir}"/02*.yaml; do
    oc apply -f "$file"
  done
  shopt -u nullglob

  wait_for_csv "$ns" "$sub"

  echo "Applying Custom Resources for ${operator}"
  shopt -s nullglob
  for file in "${dir}"/1*.yaml "${dir}"/2*.yaml; do
    oc apply -f "$file"
  done
  shopt -u nullglob
}

for operator in $(echo "$OPERATORS" | tr ',' ' '); do
  case "$operator" in
    virt)
      apply_operator_bundle "virt" "openshift-cnv" "kubevirt-hyperconverged"
      ;;
    acm)
      apply_operator_bundle "acm" "open-cluster-management" "advanced-cluster-management"
      ;;
    acs)
      apply_operator_bundle "acs" "stackrox" "rhacs-operator"
      ;;
    servicemesh)
      apply_operator_bundle "servicemesh" "openshift-operators-istio" "servicemeshoperator"
      ;;
    nmstate)
      apply_operator_bundle "nmstate" "openshift-nmstate" "kubernetes-nmstate-operator"
      ;;
    gitops)
      apply_operator_bundle "gitops" "openshift-gitops-operator" "openshift-gitops-operator"
      ;;
    *)
      echo "WARN: unknown operator '${operator}', skipping"
      ;;
  esac
done

echo "Operator installation and CR application complete"
