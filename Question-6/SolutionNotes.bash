kubectl apply -f https://raw.githubusercontent.com/projectcalico/calico/v3.28.2/manifests/tigera-operator.yaml
kubectl get pods -n tigera-operator
kubectl get crds | grep projectcalico
