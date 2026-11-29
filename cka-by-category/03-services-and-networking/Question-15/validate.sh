#!/bin/bash
PASS=true
NS="nginx-static"

CONF=$(kubectl get configmap nginx-config -n "$NS" -o jsonpath='{.data.nginx\.conf}')
echo "$CONF" | grep -q "TLSv1.2" && echo "$CONF" | grep -q "TLSv1.3" && echo "  [PASS] ConfigMap allows TLSv1.2 and TLSv1.3." || { echo "  [FAIL] ConfigMap missing TLSv1.2/TLSv1.3."; PASS=false; }

kubectl delete pod curl-q15-check -n "$NS" --ignore-not-found >/dev/null 2>&1 || true
if kubectl run curl-q15-check -n "$NS" --rm -i --restart=Never --image=curlimages/curl -- \
    curl -ksS --max-time 10 --tls-max 1.2 https://nginx-static:443 >/dev/null 2>&1; then
    echo "  [PASS] TLSv1.2 connection succeeded."
else
    echo "  [FAIL] TLSv1.2 connection failed (did you restart pods?)."
    PASS=false
fi

[ "$PASS" = true ] && { echo "✅ [SUCCESS] Question 15 PASSED!"; exit 0; } || { echo "❌ [FAILURE] Question 15 FAILED!"; exit 1; }
