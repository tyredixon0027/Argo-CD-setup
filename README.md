<<<<<<< HEAD
# argocd-iam-gitops

> GitOps-driven Identity & Access Management using ArgoCD — enforcing RBAC policies, namespace isolation, and access control changes through Git as the single source of truth.

## Why This Project Exists

In enterprise IAM, the biggest risk isn't a missing permission — it's an undocumented one. When access policy lives only in a cluster, changes are invisible, unreviewed, and irreversible without manual audit.

This project treats every RBAC change as a Git commit. ArgoCD watches this repository and syncs the cluster state automatically. Access granted or revoked? There's a PR for that. Rollback a bad permission change? git revert. Audit who approved it? Git history.

## Architecture
```
GitHub (this repo)
       │
       ▼
ArgoCD (argocd namespace)
       ├── Project: iam-platform
       │    ├── Application: identity-rbac
       │    ├── Application: namespace-config
       │    └── Application: auth-services
       ├── ArgoCD RBAC
       │    ├── iam-admin
       │    ├── iam-dev
       │    └── readonly
       └── Namespaces
            ├── identity
            ├── iam-dev
            └── iam-prod
```

## Quick Start

### 1. Fork this repository
### 2. Bootstrap ArgoCD
```bash
chmod +x scripts/bootstrap.sh
./scripts/bootstrap.sh
```

### 3. Access the ArgoCD UI
```bash
kubectl get secret argocd-initial-admin-secret \
  -n argocd \
  -o jsonpath="{.data.password}" | base64 -d

kubectl port-forward svc/argo-argocd-server -n argocd 8080:443
```

## IAM Concepts Demonstrated

| Concept | Implementation |
|---|---|
| GitOps access control | Every RBAC change is a Git commit |
| Least privilege | RoleBindings scoped to specific namespaces |
| Namespace isolation | NetworkPolicies prevent cross-namespace access |
| Separation of duties | ArgoCD RBAC separates deployers from admins from auditors |
| Drift detection | ArgoCD alerts when cluster state diverges from Git |
| Self-healing | Auto-sync restores expected access policy if manually altered |
| Rollback | Bad permission grants reversed with git revert |

## Author

Tyre Dixon Jr · [linkedin.com/in/Tyredixonjr](https://linkedin.com/in/Tyredixonjr) · [github.com/tyredixon0027](https://github.com/tyredixon0027)
=======
# kubernetes-coredns-lab
# kubernetes-coredns-lab
>>>>>>> 053e6033942a1eb3e44bfd631417780f26719582
