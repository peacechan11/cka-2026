kubectl get configmap nginx-config -n nginx-static -o yaml > /tmp/nginx-config.yaml
# Change 'ssl_protocols TLSv1.3;' to 'ssl_protocols TLSv1.2 TLSv1.3;'
kubectl apply -f /tmp/nginx-config.yaml
kubectl rollout restart deployment nginx-static -n nginx-static
kubectl rollout status deployment nginx-static -n nginx-static
kubectl run curl-test --rm -i --restart=Never --image=curlimages/curl -n nginx-static -- \
  curl -k --tls-max 1.2 https://nginx-static:443
