# Question 15: Update NGINX ConfigMap to Support TLSv1.2

# Task:
# An NGINX Deployment named nginx-static is running in the nginx-static namespace.
# It is configured using a ConfigMap named nginx-config.
# 1. Update the nginx-config ConfigMap to also allow TLSv1.2 connections (currently TLSv1.3 only).
# 2. Restart/rollout the nginx-static Deployment so pods pick up the new ConfigMap.
# 3. Verify TLS 1.2 connectivity works against nginx-static.
