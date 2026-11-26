#!/bin/bash
PASS=true
NS="relative-fawn"
DEPLOY="wordpress"

kubectl get deployment "$DEPLOY" -n "$NS" >/dev/null 2>&1 || { echo "  [FAIL] Deployment '$DEPLOY' not found."; exit 1; }

READY=$(kubectl get deployment "$DEPLOY" -n "$NS" -o jsonpath='{.status.readyReplicas}')
REPLICAS=$(kubectl get deployment "$DEPLOY" -n "$NS" -o jsonpath='{.spec.replicas}')
[ "$REPLICAS" = "3" ] && [ "$READY" = "3" ] && echo "  [PASS] All 3 replicas Ready." || { echo "  [FAIL] Ready ${READY:-0}/$REPLICAS (expected 3/3)."; PASS=false; }

CPU_REQ=$(kubectl get deployment "$DEPLOY" -n "$NS" -o jsonpath='{.spec.template.spec.containers[0].resources.requests.cpu}')
MEM_REQ=$(kubectl get deployment "$DEPLOY" -n "$NS" -o jsonpath='{.spec.template.spec.containers[0].resources.requests.memory}')
[ -n "$CPU_REQ" ] && [ -n "$MEM_REQ" ] && [ "$CPU_REQ" != "500" ] && [ "$MEM_REQ" != "500Ti" ] && echo "  [PASS] Resource requests adjusted (cpu=$CPU_REQ, memory=$MEM_REQ)." || { echo "  [FAIL] Resource requests invalid ($CPU_REQ / $MEM_REQ)."; PASS=false; }

[ "$PASS" = true ] && { echo "✅ [SUCCESS] Question 4 PASSED!"; exit 0; } || { echo "❌ [FAILURE] Question 4 FAILED!"; exit 1; }
