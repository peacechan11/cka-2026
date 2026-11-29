#!/bin/bash
set -e
kubectl create namespace priority --dry-run=client -o yaml | kubectl apply -f -
kubectl delete priorityclass high-priority --ignore-not-found

kubectl apply -f - <<EOF
apiVersion: scheduling.k8s.io/v1
kind: PriorityClass
metadata:
  name: default-low
value: 1000
globalDefault: false
description: "Low priority user workloads"
---
apiVersion: scheduling.k8s.io/v1
kind: PriorityClass
metadata:
  name: mid-tier
value: 2000
globalDefault: false
description: "Mid-tier user workloads"
EOF

kubectl delete deployment busybox-logger -n priority --ignore-not-found
kubectl apply -n priority -f - <<EOF
apiVersion: apps/v1
kind: Deployment
metadata:
  name: busybox-logger
  namespace: priority
spec:
  replicas: 1
  selector:
    matchLabels:
      app: busybox-logger
  template:
    metadata:
      labels:
        app: busybox-logger
    spec:
      containers:
      - name: busybox
        image: busybox:stable
        command: ["sleep", "3600"]
EOF

kubectl rollout status deployment/busybox-logger -n priority --timeout=90s
echo "✅ Question 9 setup complete!"
