#!/usr/bin/env bash
set -euo pipefail

PASS=0
FAIL=0

check() {
  local label="$1"
  local cmd="$2"
  if eval "$cmd" &>/dev/null; then
    echo "  OK $label"
    ((PASS++)) || true
  else
    echo "  FAIL $label"
    ((FAIL++)) || true
  fi
}

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  argocd-iam-gitops verification"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

echo ""
echo "── ArgoCD Health ─────────────────────────"
check "ArgoCD server deployment ready" \
  "kubectl get deployment argo-argocd-server -n argocd"
check "ArgoCD repo-server ready" \
  "kubectl get deployment argo-argocd-repo-server -n argocd"
check "AppProject iam-platform exists" \
  "kubectl get appproject iam-platform -n argocd"
check "argocd-rbac-cm applied" \
  "kubectl get configmap argocd-rbac-cm -n argocd"

echo ""
echo "── Applications ──────────────────────────"
check "Application: namespace-config exists" \
  "kubectl get application namespace-config -n argocd"
check "Application: identity-rbac exists" \
  "kubectl get application identity-rbac -n argocd"

echo ""
echo "── Namespaces ────────────────────────────"
for ns in identity iam-dev iam-staging iam-prod; do
  check "Namespace: $ns" "kubectl get namespace $ns"
done

echo ""
echo "── RBAC Resources ────────────────────────"
check "ClusterRole: iam-platform-admin" \
  "kubectl get clusterrole iam-platform-admin"
check "ClusterRole: iam-platform-developer" \
  "kubectl get clusterrole iam-platform-developer"
check "ClusterRole: iam-platform-auditor" \
  "kubectl get clusterrole iam-platform-auditor"
check "RoleBinding: iam-admins-identity" \
  "kubectl get rolebinding iam-admins-identity -n identity"
check "RoleBinding: iam-developers-dev" \
  "kubectl get rolebinding iam-developers-dev -n iam-dev"

echo ""
echo "── ServiceAccounts ───────────────────────"
check "SA: identity-provider-sa" \
  "kubectl get serviceaccount identity-provider-sa -n identity"
check "SA: iam-agent-sa" \
  "kubectl get serviceaccount iam-agent-sa -n identity"

echo ""
echo "── NetworkPolicies ───────────────────────"
check "NetPol: default-deny-ingress (identity)" \
  "kubectl get networkpolicy default-deny-ingress -n identity"
check "NetPol: allow-iam-clients (identity)" \
  "kubectl get networkpolicy allow-iam-clients -n identity"

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  Results: ${PASS} passed  ${FAIL} failed"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

if [ "$FAIL" -gt 0 ]; then
  echo "  Some checks failed. Run bootstrap.sh or check ArgoCD sync status:"
  echo "  kubectl get applications -n argocd"
  exit 1
fi
