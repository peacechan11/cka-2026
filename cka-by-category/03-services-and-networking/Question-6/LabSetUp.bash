#!/bin/bash
set -e
kubectl delete namespace tigera-operator --ignore-not-found >/dev/null 2>&1 || true
kubectl delete namespace kube-flannel --ignore-not-found >/dev/null 2>&1 || true
echo "✅ Question 6 setup complete! Apply the CNI manifest that enforces NetworkPolicies."
