# Question 13: Troubleshoot Migrated Kubeadm Cluster (Broken kube-apiserver)

# Context:
# A kubeadm provisioned cluster was migrated to a new machine. It needs configuration changes to run successfully.
# The decommissioned cluster used an external etcd server (reachable on port 2379).

# Task:
# 1. Identify the broken cluster components (check kubectl, crictl ps -a, /etc/kubernetes/manifests).
# 2. Fix the configuration of all broken cluster components so kube-apiserver and the cluster are healthy.
