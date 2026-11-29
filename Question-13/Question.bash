# Question 13: Troubleshoot Migrated Kubeadm Cluster (Broken kube-apiserver)

# Context:
# A kubeadm provisioned cluster was migrated to a new machine. It needs configuration changes to run successfully.
# The decommissioned cluster used an external etcd server (reachable on port 2379).

# Task:
# 1. Identify the broken cluster components (check kubectl, crictl ps -a, /etc/kubernetes/manifests).
# 2. Fix /etc/kubernetes/manifests/kube-apiserver.yaml:
#    - Ensure --etcd-servers points to the valid endpoint (port 2379)
#    - Ensure the client certificate and key paths are valid:
#      --etcd-cafile=/etc/kubernetes/pki/etcd/ca.crt
#      --etcd-certfile=/etc/kubernetes/pki/apiserver-etcd-client.crt
#      --etcd-keyfile=/etc/kubernetes/pki/apiserver-etcd-client.key
# 3. Verify kube-apiserver and the cluster are healthy.
