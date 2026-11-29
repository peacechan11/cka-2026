#!/bin/bash
set -e

echo "🔹 Creating namespace 'sound-repeater'..."
kubectl create namespace sound-repeater --dry-run=client -o yaml | kubectl apply -f -

if ! kubectl get deployment ingress-nginx-controller -n ingress-nginx >/dev/null 2>&1; then
    echo "🔹 Installing ingress-nginx controller..."
    kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/controller-v1.11.3/deploy/static/provider/baremetal/deploy.yaml
    kubectl annotate ingressclass nginx ingressclass.kubernetes.io/is-default-class=true --overwrite >/dev/null 2>&1 || true
    kubectl wait --namespace ingress-nginx --for=condition=ready pod --selector=app.kubernetes.io/component=controller --timeout=120s || true
fi

kubectl delete ingress echo -n sound-repeater --ignore-not-found

echo "🔹 Deploying 'echoserver' and Service 'echoserver-service' (port 8080)..."
kubectl apply -n sound-repeater -f - <<EOF
apiVersion: apps/v1
kind: Deployment
metadata:
  name: echoserver
  namespace: sound-repeater
spec:
  replicas: 1
  selector:
    matchLabels:
      app: echoserver
  template:
    metadata:
      labels:
        app: echoserver
    spec:
      containers:
      - name: echoserver
        image: nginx:alpine
        ports:
        - containerPort: 80
---
apiVersion: v1
kind: Service
metadata:
  name: echoserver-service
  namespace: sound-repeater
spec:
  selector:
    app: echoserver
  ports:
  - port: 8080
    targetPort: 80
EOF

kubectl rollout status deployment/echoserver -n sound-repeater --timeout=90s
echo "✅ Question 2 setup complete! Create Ingress 'echo' in namespace 'sound-repeater'."
