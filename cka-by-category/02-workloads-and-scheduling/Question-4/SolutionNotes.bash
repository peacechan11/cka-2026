kubectl describe node | grep -A5 "Capacity"
kubectl edit deployment wordpress -n relative-fawn
# Or patch/set resources based on node capacity divided by 3, e.g.:
kubectl set resources deployment/wordpress -n relative-fawn --requests=cpu=200m,memory=256Mi
kubectl get pods -n relative-fawn
