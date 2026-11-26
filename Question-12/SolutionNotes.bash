kubectl get deployment -n frontend -o yaml
kubectl get deployment -n backend -o yaml
ls ~/netpol && cat ~/netpol/*.yaml
kubectl apply -f ~/netpol/allow-frontend-to-backend.yaml
