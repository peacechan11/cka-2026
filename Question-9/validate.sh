#!/bin/bash
PASS=true
VAL=$(kubectl get priorityclass high-priority -o jsonpath='{.value}' 2>/dev/null || true)
[ "$VAL" = "1999" ] && echo "  [PASS] PriorityClass high-priority value=1999." || { echo "  [FAIL] high-priority value='$VAL' (expected 1999)."; PASS=false; }

PC=$(kubectl get deployment busybox-logger -n priority -o jsonpath='{.spec.template.spec.priorityClassName}')
[ "$PC" = "high-priority" ] && echo "  [PASS] Deployment uses high-priority." || { echo "  [FAIL] Deployment priorityClassName='$PC'."; PASS=false; }

READY=$(kubectl get deployment busybox-logger -n priority -o jsonpath='{.status.readyReplicas}')
[ "$READY" = "1" ] && echo "  [PASS] Deployment Ready." || { echo "  [FAIL] Deployment not Ready."; PASS=false; }

[ "$PASS" = true ] && { echo "✅ [SUCCESS] Question 9 PASSED!"; exit 0; } || { echo "❌ [FAILURE] Question 9 FAILED!"; exit 1; }
