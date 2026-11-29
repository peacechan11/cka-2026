# Question 2: Create Ingress Resource

# Task:
# Create a new Ingress resource as follows:
# - Name: echo
# - Namespace: sound-repeater
# - Exposing Service echoserver-service on http://example.org/echo using Service port 8080
#
# Verification:
#   curl -o /dev/null -s -w "%{http_code}\n" http://example.org/echo
# (Or curl via ingress-nginx controller IP with -H "Host: example.org")
