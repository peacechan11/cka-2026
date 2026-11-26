#!/bin/bash
set -e

kubectl create namespace relative-fawn --dry-run=client -o yaml | kubectl apply -f -

kubectl apply -n relative-fawn -f - <<EOF
apiVersion: apps/v1
kind: Deployment
metadata:
  name: wordpress
  namespace: relative-fawn
spec:
  replicas: 3
  selector:
    matchLabels:
      app: wordpress
  template:
    metadata:
      labels:
        app: wordpress
    spec:
      containers:
      - name: wordpress
        image: nginx:alpine
        resources:
          requests:
            cpu: "500"
            memory: "500Ti"
EOF

echo "✅ Question 4 setup complete! Check 'kubectl get pods -n relative-fawn'."
