# Question 5: Add Streaming Sidecar Container

# Task:
# Update the existing Deployment synergy-leverager, adding a co-located container named sidecar
# using the busybox:stable image to the existing Pod.
# The new co-located container has to run the following command:
#   /bin/sh -c "tail -n+1 -f /var/log/synergy-leverager.log"
# Use a Volume mounted at /var/log to make the log file synergy-leverager.log available to the
# co-located container.
# Do not modify the specification of the existing container other than adding the required volume mount.
