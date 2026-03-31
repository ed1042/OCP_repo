#!/usr/bin/env bash
set -euo pipefail

OPERATORS="${OPERATORS:-virt,acm,acs,servicemesh,nmstate,gitops}"

if ! command -v oc >/dev/null 2>&1; then
  echo "ERROR: oc not found in PATH"
  exit 1
fi

oc whoami >/dev/null

for operator in $(echo "$OPERATORS" | tr ',' ' '); do
  case "$operator" in
    virt)
      echo "Validating OpenShift Virtualization"
      oc -n openshift-cnv wait hyperconverged/kubevirt-hyperconverged --for=condition=Available --timeout=45m
      ;;
    acm)
      echo "Validating ACM"
      oc -n open-cluster-management wait multiclusterhub/multiclusterhub --for=condition=Available --timeout=60m
      ;;
    acs)
      echo "Validating ACS"
      if ! oc -n stackrox wait central/stackrox-central-services --for=condition=Available --timeout=45m; then
        echo "Central CR condition fallback: waiting on central deployment"
        oc -n stackrox wait deployment/central --for=condition=Available --timeout=45m
      fi
      ;;
    servicemesh)
      echo "Validating Service Mesh"
      oc -n istio-system wait servicemeshcontrolplane/basic --for=condition=Ready --timeout=45m
      ;;
    nmstate)
      echo "Validating NMState"
      oc -n openshift-nmstate wait nncp/bond0-policy --for=condition=Available --timeout=30m
      oc -n openshift-nmstate wait nncp/bridge-br-ex-policy --for=condition=Available --timeout=30m
      ;;
    gitops)
      echo "Validating OpenShift GitOps"
      oc -n openshift-gitops wait deployment/openshift-gitops-server --for=condition=Available --timeout=30m
      ;;
    *)
      echo "WARN: unknown operator '${operator}', skipping validation"
      ;;
  esac
done

echo "Operator validation completed successfully"
