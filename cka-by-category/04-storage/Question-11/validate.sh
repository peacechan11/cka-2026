#!/bin/bash
PASS=true
NS="mariadb"

if kubectl get pvc mariadb -n "$NS" >/dev/null 2>&1; then
    PHASE=$(kubectl get pvc mariadb -n "$NS" -o jsonpath='{.status.phase}')
    VOL=$(kubectl get pvc mariadb -n "$NS" -o jsonpath='{.spec.volumeName}')
    [ "$PHASE" = "Bound" ] && [ "$VOL" = "mariadb-pv" ] && echo "  [PASS] PVC Bound to mariadb-pv." || { echo "  [FAIL] PVC phase=$PHASE, volume=$VOL."; PASS=false; }
else
    echo "  [FAIL] PVC 'mariadb' not found."
    PASS=false
fi

if kubectl get deployment mariadb -n "$NS" >/dev/null 2>&1; then
    CLAIM=$(kubectl get deployment mariadb -n "$NS" -o jsonpath='{.spec.template.spec.volumes[*].persistentVolumeClaim.claimName}')
    READY=$(kubectl get deployment mariadb -n "$NS" -o jsonpath='{.status.readyReplicas}')
    echo "$CLAIM" | grep -qw "mariadb" && echo "  [PASS] Deployment references PVC 'mariadb'." || { echo "  [FAIL] Deployment PVC='$CLAIM'."; PASS=false; }
    [ "$READY" = "1" ] && echo "  [PASS] Deployment Ready." || { echo "  [FAIL] Deployment not Ready."; PASS=false; }
else
    echo "  [FAIL] Deployment 'mariadb' not found."
    PASS=false
fi

[ "$PASS" = true ] && { echo "✅ [SUCCESS] Question 11 PASSED!"; exit 0; } || { echo "❌ [FAILURE] Question 11 FAILED!"; exit 1; }
