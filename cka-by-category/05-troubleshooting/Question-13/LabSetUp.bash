#!/bin/bash
set -e
MANIFEST="/etc/kubernetes/manifests/kube-apiserver.yaml"
if [ ! -f "$MANIFEST" ]; then
    echo "❌ $MANIFEST not found. Run this on Killercoda controlplane."
    exit 1
fi

if [ -f /root/kube-apiserver.yaml.bak ]; then
    sudo cp /root/kube-apiserver.yaml.bak "$MANIFEST"
else
    sudo cp "$MANIFEST" /root/kube-apiserver.yaml.bak
fi

# Break etcd endpoint port and etcd TLS cafile/certfile/keyfile paths
sudo sed -i 's/:2379/:2380/g' "$MANIFEST"
sudo sed -i 's|/etc/kubernetes/pki/etcd/ca.crt|/etc/kubernetes/pki/etcd/old-ca.crt|g' "$MANIFEST"
sudo sed -i 's|/etc/kubernetes/pki/apiserver-etcd-client.crt|/etc/kubernetes/pki/old-apiserver-etcd-client.crt|g' "$MANIFEST"
sudo sed -i 's|/etc/kubernetes/pki/apiserver-etcd-client.key|/etc/kubernetes/pki/old-apiserver-etcd-client.key|g' "$MANIFEST"

sleep 3
kubectl get nodes >/dev/null 2>&1 || echo "As expected, kube-apiserver is down due to misconfigured etcd server and TLS cert/key paths."
echo "✅ Question 13 setup complete! Troubleshoot and fix $MANIFEST."
