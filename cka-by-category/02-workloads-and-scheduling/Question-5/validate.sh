#!/bin/bash
PASS=true
DEPLOY="synergy-leverager"

kubectl get deployment "$DEPLOY" -n default >/dev/null 2>&1 || { echo "  [FAIL] Deployment '$DEPLOY' not found."; exit 1; }

CONTAINERS=$(kubectl get deployment "$DEPLOY" -o jsonpath='{range .spec.template.spec.containers[*]}{.name} {end}')
echo "$CONTAINERS" | grep -qw "sidecar" && echo "$CONTAINERS" | grep -qw "synergy-leverager" && echo "  [PASS] Both containers present." || { echo "  [FAIL] Containers: $CONTAINERS"; PASS=false; }

SIDECAR_IMG=$(kubectl get deployment "$DEPLOY" -o jsonpath='{.spec.template.spec.containers[?(@.name=="sidecar")].image}')
[ "$SIDECAR_IMG" = "busybox:stable" ] && echo "  [PASS] Sidecar image is busybox:stable." || { echo "  [FAIL] Sidecar image='$SIDECAR_IMG'."; PASS=false; }

SIDECAR_CMD=$(kubectl get deployment "$DEPLOY" -o jsonpath='{.spec.template.spec.containers[?(@.name=="sidecar")].command} {.spec.template.spec.containers[?(@.name=="sidecar")].args}')
echo "$SIDECAR_CMD" | grep -q "tail" && echo "$SIDECAR_CMD" | grep -q "/var/log/synergy-leverager.log" && echo "  [PASS] Sidecar tails /var/log/synergy-leverager.log." || { echo "  [FAIL] Sidecar cmd: $SIDECAR_CMD"; PASS=false; }

MAIN_MNT=$(kubectl get deployment "$DEPLOY" -o jsonpath='{.spec.template.spec.containers[?(@.name=="synergy-leverager")].volumeMounts[?(@.mountPath=="/var/log")].name}')
SIDE_MNT=$(kubectl get deployment "$DEPLOY" -o jsonpath='{.spec.template.spec.containers[?(@.name=="sidecar")].volumeMounts[?(@.mountPath=="/var/log")].name}')
[ -n "$MAIN_MNT" ] && [ "$MAIN_MNT" = "$SIDE_MNT" ] && echo "  [PASS] Shared /var/log volume mounted." || { echo "  [FAIL] Shared volumeMount missing ($MAIN_MNT / $SIDE_MNT)."; PASS=false; }

READY=$(kubectl get deployment "$DEPLOY" -o jsonpath='{.status.readyReplicas}')
[ "$READY" = "1" ] && echo "  [PASS] Deployment Ready." || { echo "  [FAIL] Deployment not Ready."; PASS=false; }

[ "$PASS" = true ] && { echo "✅ [SUCCESS] Question 5 PASSED!"; exit 0; } || { echo "❌ [FAILURE] Question 5 FAILED!"; exit 1; }
