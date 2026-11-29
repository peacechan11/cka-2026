#!/bin/bash
set -e
kubectl create namespace mariadb --dry-run=client -o yaml | kubectl apply -f -
kubectl delete deployment mariadb -n mariadb --ignore-not-found
kubectl delete pvc mariadb -n mariadb --ignore-not-found
kubectl delete pv mariadb-pv --ignore-not-found

DEF_SC=$(kubectl get sc -o jsonpath='{range .items[*]}{.metadata.name}={.metadata.annotations.storageclass\.kubernetes\.io/is-default-class}{"\n"}{end}' | awk -F= '$2=="true"{print $1; exit}')
SC_LINE=""
[ -n "$DEF_SC" ] && SC_LINE="  storageClassName: $DEF_SC"

kubectl apply -f - <<EOF
apiVersion: v1
kind: PersistentVolume
metadata:
  name: mariadb-pv
spec:
  capacity:
    storage: 250Mi
  accessModes:
  - ReadWriteOnce
  persistentVolumeReclaimPolicy: Retain
${SC_LINE}
  hostPath:
    path: /tmp/mariadb-pv-data
    type: DirectoryOrCreate
EOF

cat <<EOF > "$HOME/mariadb-deployment.yaml"
apiVersion: apps/v1
kind: Deployment
metadata:
  name: mariadb
  namespace: mariadb
spec:
  replicas: 1
  selector:
    matchLabels:
      app: mariadb
  template:
    metadata:
      labels:
        app: mariadb
    spec:
      containers:
      - name: mariadb
        image: mariadb:10.11
        env:
        - name: MARIADB_ALLOW_EMPTY_ROOT_PASSWORD
          value: "1"
        ports:
        - containerPort: 3306
EOF

echo "✅ Question 11 setup complete!"
