kubectl get nodes
sudo crictl ps -a | grep kube
sudo nano /etc/kubernetes/manifests/kube-apiserver.yaml
# Change --etcd-servers port :2380 back to :2379
sudo crictl ps | grep kube-apiserver
kubectl get nodes
