kubectl get deployment apache-server -n autoscale

kubectl autoscale deployment apache-server \
  --namespace autoscale \
  --cpu-percent=50 \
  --min=1 \
  --max=4

cat <<EOF > /tmp/hpa-patch.yaml
spec:
  behavior:
    scaleDown:
      stabilizationWindowSeconds: 30
EOF

kubectl patch hpa apache-server -n autoscale --patch "$(cat /tmp/hpa-patch.yaml)"
kubectl describe hpa apache-server -n autoscale
