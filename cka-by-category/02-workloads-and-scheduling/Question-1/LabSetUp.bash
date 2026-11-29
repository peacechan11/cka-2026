#!/bin/bash
set -e

echo "🔹 Creating namespace 'autoscale'..."
kubectl create namespace autoscale --dry-run=client -o yaml | kubectl apply -f -

if ! kubectl get deployment metrics-server -n kube-system >/dev/null 2>&1; then
    echo "🔹 Installing metrics-server for HPA..."
    kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml
    kubectl patch deployment metrics-server -n kube-system \
      --type='json' -p='[{"op": "add", "path": "/spec/template/spec/containers/0/args/-", "value": "--kubelet-insecure-tls"}]' || true
    kubectl rollout status deployment/metrics-server -n kube-system --timeout=120s || true
fi

kubectl delete hpa apache-server -n autoscale --ignore-not-found

echo "🔹 Creating Deployment 'apache-server' in namespace 'autoscale'..."
kubectl apply -n autoscale -f - <<EOF
apiVersion: apps/v1
kind: Deployment
metadata:
  name: apache-server
  namespace: autoscale
spec:
  replicas: 1
  selector:
    matchLabels:
      app: apache-server
  template:
    metadata:
      labels:
        app: apache-server
    spec:
      containers:
      - name: apache
        image: httpd:alpine
        ports:
        - containerPort: 80
        resources:
          requests:
            cpu: 50m
            memory: 32Mi
          limits:
            cpu: 100m
            memory: 64Mi
EOF

kubectl rollout status deployment/apache-server -n autoscale --timeout=90s
echo "✅ Question 1 setup complete! Create HPA 'apache-server' in namespace 'autoscale'."
