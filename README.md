# OpenShift Production IaC Scaffold

This repository is organized for phased OpenShift automation with idempotent scripts and Kustomize-ready manifests.

## Layout

- `scripts/`: pre-flight, apply, and validation scripts per lifecycle stage.
- `cluster-install/`: `install-config.yaml` and ignition generation guidance.
- `day1/`: post-install core service configuration (IDP, storage, image registry).
- `operators/`: Day 2 operator bundles (namespace, operatorgroup, subscription, CR).
- `gitops/`: Argo CD AppProject and Applications.

## Recommended Execution Order

1. `scripts/check-infrastructure.sh`
2. `scripts/generate-ignition.sh` (if UPI/bare-metal style workflow)
3. Install cluster with `openshift-install`
4. `scripts/validate-cluster-install.sh`
5. `scripts/apply-day1.sh`
6. `scripts/validate-day1.sh`
7. `scripts/apply-operators.sh`
8. `scripts/validate-operators.sh`
9. `scripts/apply-gitops.sh`
10. `scripts/validate-gitops.sh`

After OLM subscriptions are healthy, sync `operators-crs-bootstrap` to apply CRs in a controlled second step.
