kubectl get pv

cat <<EOF | kubectl apply -f -
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: mariadb
  namespace: mariadb
spec:
  accessModes:
  - ReadWriteOnce
  resources:
    requests:
      storage: 250Mi
  volumeName: mariadb-pv
EOF

# Edit ~/mariadb-deployment.yaml to add volumeMounts (/var/lib/mysql) and volumes (claimName: mariadb)
kubectl apply -f ~/mariadb-deployment.yaml
kubectl get pods -n mariadb
