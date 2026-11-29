#!/bin/bash
set -e
MANIFEST="/etc/kubernetes/manifests/kube-apiserver.yaml"
if [ ! -f "$MANIFEST" ]; then
    echo "❌ $MANIFEST not found. Run this on Killercoda controlplane."
    exit 1
fi

[ -f /root/kube-apiserver.yaml.bak ] || sudo cp "$MANIFEST" /root/kube-apiserver.yaml.bak
sudo sed -i 's/:2379/:2380/g' "$MANIFEST"
sleep 3
kubectl get nodes >/dev/null 2>&1 || echo "As expected, kube-apiserver is down due to misconfigured etcd port (:2380)."
echo "✅ Question 13 setup complete! Troubleshoot and fix $MANIFEST."
