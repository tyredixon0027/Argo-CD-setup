#!/usr/bin/env bash
set -euo pipefail

REPO_URL="https://github.com/tyredixon0027/argocd-iam-gitops.git"
ARGOCD_NS="argocd"
ARGOCD_VERSION="7.3.4"

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  argocd-iam-gitops bootstrap"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

echo "[1/6] Checking prerequisites..."
for cmd in kubectl helm git; do
  if ! command -v "$cmd" &>/dev/null; then
    echo "[ERROR] '$cmd' not found. Please install it and retry."
    exit 1
  fi
done

if ! kubectl cluster-info &>/dev/null; then
  echo "[ERROR] Cannot reach cluster. Check your kubeconfig."
  exit 1
fi
echo "      OK kubectl, helm, git available"
echo "      OK Cluster reachable"

echo ""
echo "[2/6] Creating namespaces..."
for ns in argocd identity iam-dev iam-staging iam-prod; do
  kubectl create namespace "$ns" --dry-run=client -o yaml | kubectl apply -f -
  echo "      OK namespace/$ns"
done

echo ""
echo "[3/6] Installing ArgoCD (chart v${ARGOCD_VERSION})..."
helm repo add argo https://argoproj.github.io/argo-helm 2>/dev/null || true
helm repo update argo
helm upgrade --install argo argo/argo-cd \
  --namespace "$ARGOCD_NS" \
  --version "$ARGOCD_VERSION" \
  --set server.insecure=true \
  --set configs.params."server\.insecure"=true \
  --wait \
  --timeout 5m
echo "      OK ArgoCD installed"

echo ""
echo "[4/6] Waiting for ArgoCD pods to be ready..."
kubectl wait --for=condition=available deployment/argo-argocd-server \
  -n "$ARGOCD_NS" \
  --timeout=120s
echo "      OK ArgoCD server ready"

echo ""
echo "[5/6] Applying ArgoCD RBAC and AppProject..."
kubectl apply -f argocd/rbac/argocd-rbac-cm.yaml
echo "      OK argocd-rbac-cm applied"
kubectl apply -f argocd/projects/iam-platform.yaml
echo "      OK iam-platform AppProject applied"

echo ""
echo "[6/6] Registering ArgoCD Applications..."
kubectl apply -f argocd/applications/namespace-config-app.yaml
kubectl apply -f argocd/applications/identity-rbac-app.yaml
echo "      OK Applications registered"

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  Bootstrap complete."
echo ""
echo "  ArgoCD UI:"
echo "    kubectl port-forward svc/argo-argocd-server -n argocd 8080:443"
echo "    https://localhost:8080"
echo ""
echo "  Initial admin password:"
echo "    kubectl get secret argocd-initial-admin-secret \\"
echo "      -n argocd -o jsonpath='{.data.password}' | base64 -d"
echo ""
echo "  Watch sync status:"
echo "    kubectl get applications -n argocd -w"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
