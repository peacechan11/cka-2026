kubectl get priorityclasses.scheduling.k8s.io

cat <<EOF | kubectl apply -f -
apiVersion: scheduling.k8s.io/v1
kind: PriorityClass
metadata:
  name: high-priority
value: 1999
globalDefault: false
description: "High priority class for user workloads"
EOF

kubectl patch deployment busybox-logger -n priority \
  --type='merge' \
  -p '{"spec": {"template": {"spec": {"priorityClassName": "high-priority"}}}}'
