#!/bin/bash
PASS=true
NS="spline-reticulator"

CPORT=$(kubectl get deployment front-end -n "$NS" -o jsonpath='{.spec.template.spec.containers[?(@.name=="nginx")].ports[0].containerPort}')
CPROTO=$(kubectl get deployment front-end -n "$NS" -o jsonpath='{.spec.template.spec.containers[?(@.name=="nginx")].ports[0].protocol}')
if [ "$CPORT" = "80" ] && { [ "$CPROTO" = "TCP" ] || [ -z "$CPROTO" ]; }; then
    echo "  [PASS] Container 'nginx' exposes 80/TCP."
else
    echo "  [FAIL] Container port='$CPORT', proto='$CPROTO'."
    PASS=false
fi

if kubectl get svc front-end-svc -n "$NS" >/dev/null 2>&1; then
    TYPE=$(kubectl get svc front-end-svc -n "$NS" -o jsonpath='{.spec.type}')
    PORT=$(kubectl get svc front-end-svc -n "$NS" -o jsonpath='{.spec.ports[0].port}')
    EP=$(kubectl get endpoints front-end-svc -n "$NS" -o jsonpath='{.subsets[0].addresses[0].ip}')
    [ "$TYPE" = "NodePort" ] && echo "  [PASS] Service type=NodePort." || { echo "  [FAIL] Type='$TYPE'."; PASS=false; }
    [ "$PORT" = "80" ] && echo "  [PASS] Service port=80." || { echo "  [FAIL] Port='$PORT'."; PASS=false; }
    [ -n "$EP" ] && echo "  [PASS] Active endpoints present." || { echo "  [FAIL] No active endpoints."; PASS=false; }
else
    echo "  [FAIL] Service 'front-end-svc' not found."
    PASS=false
fi

[ "$PASS" = true ] && { echo "✅ [SUCCESS] Question 8 PASSED!"; exit 0; } || { echo "❌ [FAILURE] Question 8 FAILED!"; exit 1; }
