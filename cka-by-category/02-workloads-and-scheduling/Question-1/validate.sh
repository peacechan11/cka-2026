#!/bin/bash
PASS=true
HPA="apache-server"
NS="autoscale"

if kubectl get hpa "$HPA" -n "$NS" >/dev/null 2>&1; then
    echo "  [PASS] HPA '$HPA' exists in namespace '$NS'."
else
    echo "  [FAIL] HPA '$HPA' not found in namespace '$NS'."
    exit 1
fi

TARGET=$(kubectl get hpa "$HPA" -n "$NS" -o jsonpath='{.spec.scaleTargetRef.name}')
[ "$TARGET" = "apache-server" ] && echo "  [PASS] Targets Deployment 'apache-server'." || { echo "  [FAIL] Target='$TARGET' (expected 'apache-server')."; PASS=false; }

MIN=$(kubectl get hpa "$HPA" -n "$NS" -o jsonpath='{.spec.minReplicas}')
MAX=$(kubectl get hpa "$HPA" -n "$NS" -o jsonpath='{.spec.maxReplicas}')
[ "$MIN" = "1" ] && [ "$MAX" = "4" ] && echo "  [PASS] minReplicas=1, maxReplicas=4." || { echo "  [FAIL] min=$MIN, max=$MAX (expected 1/4)."; PASS=false; }

CPU=$(kubectl get hpa "$HPA" -n "$NS" -o jsonpath='{.spec.metrics[0].resource.target.averageUtilization}')
[ "$CPU" = "50" ] && echo "  [PASS] Target CPU utilization=50%." || { echo "  [FAIL] CPU=$CPU (expected 50)."; PASS=false; }

WIN=$(kubectl get hpa "$HPA" -n "$NS" -o jsonpath='{.spec.behavior.scaleDown.stabilizationWindowSeconds}')
[ "$WIN" = "30" ] && echo "  [PASS] Downscale stabilizationWindowSeconds=30." || { echo "  [FAIL] stabilizationWindowSeconds='$WIN' (expected 30)."; PASS=false; }

[ "$PASS" = true ] && { echo "✅ [SUCCESS] Question 1 PASSED!"; exit 0; } || { echo "❌ [FAILURE] Question 1 FAILED!"; exit 1; }
