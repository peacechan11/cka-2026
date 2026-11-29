#!/bin/bash
PASS=true
MANIFEST="/etc/kubernetes/manifests/kube-apiserver.yaml"

grep -q ":2379" "$MANIFEST" && ! grep -q ":2380" "$MANIFEST" \
  && echo "  [PASS] kube-apiserver points to etcd port 2379." \
  || { echo "  [FAIL] kube-apiserver still has :2380 or missing :2379."; PASS=false; }

grep -q -- "--etcd-cafile=/etc/kubernetes/pki/etcd/ca.crt" "$MANIFEST" && [ -f /etc/kubernetes/pki/etcd/ca.crt ] \
  && echo "  [PASS] --etcd-cafile=/etc/kubernetes/pki/etcd/ca.crt is valid." \
  || { echo "  [FAIL] --etcd-cafile path is invalid or missing."; PASS=false; }

grep -q -- "--etcd-certfile=/etc/kubernetes/pki/apiserver-etcd-client.crt" "$MANIFEST" && [ -f /etc/kubernetes/pki/apiserver-etcd-client.crt ] \
  && echo "  [PASS] --etcd-certfile=/etc/kubernetes/pki/apiserver-etcd-client.crt is valid." \
  || { echo "  [FAIL] --etcd-certfile path is invalid or missing."; PASS=false; }

grep -q -- "--etcd-keyfile=/etc/kubernetes/pki/apiserver-etcd-client.key" "$MANIFEST" && [ -f /etc/kubernetes/pki/apiserver-etcd-client.key ] \
  && echo "  [PASS] --etcd-keyfile=/etc/kubernetes/pki/apiserver-etcd-client.key is valid." \
  || { echo "  [FAIL] --etcd-keyfile path is invalid or missing."; PASS=false; }

kubectl get nodes >/dev/null 2>&1 \
  && echo "  [PASS] 'kubectl get nodes' succeeded." \
  || { echo "  [FAIL] 'kubectl get nodes' failed."; PASS=false; }

kubectl get pods -n kube-system 2>/dev/null | grep kube-apiserver | grep -q "Running" \
  && echo "  [PASS] kube-apiserver pod Running." \
  || { echo "  [FAIL] kube-apiserver pod not Running."; PASS=false; }

[ "$PASS" = true ] && { echo "✅ [SUCCESS] Question 13 PASSED!"; exit 0; } || { echo "❌ [FAILURE] Question 13 FAILED!"; exit 1; }
