#!/bin/bash
set -e
kubectl create namespace argocd --dry-run=client -o yaml | kubectl apply -f -

if ! command -v helm >/dev/null 2>&1; then
    echo "🔹 Installing Helm..."
    curl -fsSL https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 | bash
fi

rm -f "$HOME/argo-helm.yaml"
helm repo remove argo >/dev/null 2>&1 || true
echo "✅ Question 10 setup complete!"
