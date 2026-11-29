# Question 1: HorizontalPodAutoscaler (HPA)

# Task:
# Create a new HorizontalPodAutoscaler (HPA) named apache-server in the autoscale namespace.
# 1. This HPA must target the existing Deployment called apache-server in the autoscale namespace.
# 2. Set the HPA to aim for 50% CPU usage per Pod.
# 3. Configure it to have at least 1 Pod and no more than 4 Pods.
# 4. Set the downscale stabilization window to 30 seconds.
