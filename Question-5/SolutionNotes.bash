kubectl edit deployment synergy-leverager
# Add emptyDir volume 'log-volume', mount at /var/log on both containers,
# and add sidecar container (image: busybox:stable) running:
#   ["/bin/sh", "-c", "tail -n+1 -f /var/log/synergy-leverager.log"]
