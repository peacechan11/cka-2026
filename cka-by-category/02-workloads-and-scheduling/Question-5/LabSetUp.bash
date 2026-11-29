#!/bin/bash
set -e

kubectl delete deployment synergy-leverager -n default --ignore-not-found
kubectl apply -n default -f - <<EOF
apiVersion: apps/v1
kind: Deployment
metadata:
  name: synergy-leverager
  namespace: default
spec:
  replicas: 1
  selector:
    matchLabels:
      app: synergy-leverager
  template:
    metadata:
      labels:
        app: synergy-leverager
    spec:
      containers:
      - name: synergy-leverager
        image: busybox:stable
        command:
        - /bin/sh
        - -c
        - "i=0; while true; do echo \"\$(date) INFO \$i\" >> /var/log/synergy-leverager.log; i=\$((i+1)); sleep 2; done"
EOF

kubectl rollout status deployment/synergy-leverager -n default --timeout=90s
echo "✅ Question 5 setup complete! Edit Deployment 'synergy-leverager'."
