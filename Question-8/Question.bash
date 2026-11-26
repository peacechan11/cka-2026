# Question 8: Reconfigure Deployment Port & Create NodePort Service

# Task:
# 1. Reconfigure the existing Deployment front-end in namespace spline-reticulator
#    to expose port 80/tcp of the existing container nginx.
# 2. Create a new Service named front-end-svc exposing the container port 80/tcp.
# 3. Configure the new Service to also expose the individual Pods via a NodePort.
