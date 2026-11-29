kubectl get nodes
sudo crictl ps -a | grep kube
ls -la /etc/kubernetes/pki /etc/kubernetes/pki/etcd

sudo nano /etc/kubernetes/manifests/kube-apiserver.yaml
# Ensure these flags are set correctly:
#   --etcd-servers=https://127.0.0.1:2379
#   --etcd-cafile=/etc/kubernetes/pki/etcd/ca.crt
#   --etcd-certfile=/etc/kubernetes/pki/apiserver-etcd-client.crt
#   --etcd-keyfile=/etc/kubernetes/pki/apiserver-etcd-client.key

sudo crictl ps | grep kube-apiserver
kubectl get nodes
