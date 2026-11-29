kubectl edit deployment front-end -n spline-reticulator
# Add under nginx container:
#   ports:
#   - containerPort: 80
#     protocol: TCP

cat <<EOF | kubectl apply -f -
apiVersion: v1
kind: Service
metadata:
  name: front-end-svc
  namespace: spline-reticulator
spec:
  type: NodePort
  selector:
    app: front-end
  ports:
  - port: 80
    targetPort: 80
    protocol: TCP
EOF
