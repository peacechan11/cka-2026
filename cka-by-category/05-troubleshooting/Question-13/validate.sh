#!/bin/bash
PASS=true
MANIFEST="/etc/kubernetes/manifests/kube-apiserver.yaml"

grep -q ":2379" "$MANIFEST" && ! grep -q ":2380" "$MANIFEST" && echo "  [PASS] kube-apiserver points to etcd port 2379." || { echo "  [FAIL] kube-apiserver still has :2380 or missing :2379."; PASS=false; }
kubectl get nodes >/dev/null 2>&1 && echo "  [PASS] 'kubectl get nodes' succeeded." || { echo "  [FAIL] 'kubectl get nodes' failed."; PASS=false; }
kubectl get pods -n kube-system 2>/dev/null | grep kube-apiserver | grep -q "Running" && echo "  [PASS] kube-apiserver pod Running." || { echo "  [FAIL] kube-apiserver pod not Running."; PASS=false; }

[ "$PASS" = true ] && { echo "✅ [SUCCESS] Question 13 PASSED!"; exit 0; } || { echo "❌ [FAILURE] Question 13 FAILED!"; exit 1; }
