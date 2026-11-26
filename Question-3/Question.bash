# Question 3: Prepare Linux System for Kubernetes (cri-dockerd + sysctl)

# Task:
# Complete these tasks on the node:
# 1. Set up cri-dockerd:
#    - Install the Debian package ~/cri-dockerd_0.3.9.3-0.ubuntu-jammy_amd64.deb using dpkg
#    - Enable and start the cri-docker service (and socket)
# 2. Configure system parameters:
#    - Set net.bridge.bridge-nf-call-iptables to 1 (immediately and persistently under /etc/sysctl.d/)
