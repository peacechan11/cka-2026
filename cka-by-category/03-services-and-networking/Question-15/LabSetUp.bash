#!/bin/bash
set -e
kubectl create namespace nginx-static --dry-run=client -o yaml | kubectl apply -f -

TMP_DIR=$(mktemp -d)
openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
  -keyout "$TMP_DIR/tls.key" -out "$TMP_DIR/tls.crt" -subj "/CN=web.k8s.local" >/dev/null 2>&1
kubectl delete secret nginx-tls -n nginx-static --ignore-not-found
kubectl -n nginx-static create secret tls nginx-tls --cert="$TMP_DIR/tls.crt" --key="$TMP_DIR/tls.key"
rm -rf "$TMP_DIR"

kubectl apply -n nginx-static -f - <<EOF
apiVersion: v1
kind: ConfigMap
metadata:
  name: nginx-config
  namespace: nginx-static
data:
  nginx.conf: |
    events {}
    http {
      server {
        listen 443 ssl;
        ssl_certificate /etc/nginx/tls/tls.crt;
        ssl_certificate_key /etc/nginx/tls/tls.key;
        ssl_protocols TLSv1.3;
        location / {
          return 200 "Hello from nginx-static!\n";
        }
      }
    }
EOF

kubectl delete deployment nginx-static -n nginx-static --ignore-not-found
kubectl apply -n nginx-static -f - <<EOF
apiVersion: apps/v1
kind: Deployment
metadata:
  name: nginx-static
  namespace: nginx-static
spec:
  replicas: 1
  selector:
    matchLabels:
      app: nginx-static
  template:
    metadata:
      labels:
        app: nginx-static
    spec:
      containers:
      - name: nginx
        image: nginx:alpine
        ports:
        - containerPort: 443
        volumeMounts:
        - name: config
          mountPath: /etc/nginx/nginx.conf
          subPath: nginx.conf
        - name: tls
          mountPath: /etc/nginx/tls
      volumes:
      - name: config
        configMap:
          name: nginx-config
      - name: tls
        secret:
          secretName: nginx-tls
EOF

kubectl apply -n nginx-static -f - <<EOF
apiVersion: v1
kind: Service
metadata:
  name: nginx-static
  namespace: nginx-static
spec:
  selector:
    app: nginx-static
  ports:
  - port: 443
    targetPort: 443
EOF

kubectl rollout status deployment/nginx-static -n nginx-static --timeout=90s
echo "✅ Question 15 setup complete!"
