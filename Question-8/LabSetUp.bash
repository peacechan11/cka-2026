#!/bin/bash
set -e
kubectl create namespace spline-reticulator --dry-run=client -o yaml | kubectl apply -f -
kubectl delete svc front-end-svc -n spline-reticulator --ignore-not-found

kubectl apply -n spline-reticulator -f - <<EOF
apiVersion: apps/v1
kind: Deployment
metadata:
  name: front-end
  namespace: spline-reticulator
spec:
  replicas: 2
  selector:
    matchLabels:
      app: front-end
  template:
    metadata:
      labels:
        app: front-end
    spec:
      containers:
      - name: nginx
        image: nginx:alpine
EOF

kubectl rollout status deployment/front-end -n spline-reticulator --timeout=90s
echo "✅ Question 8 setup complete!"
