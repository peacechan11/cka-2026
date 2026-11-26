#!/bin/bash
PASS=true
! kubectl get ns kube-flannel >/dev/null 2>&1 && echo "  [PASS] Flannel not installed." || { echo "  [FAIL] Flannel does not enforce NetworkPolicies."; PASS=false; }
kubectl get deployment tigera-operator -n tigera-operator >/dev/null 2>&1 && echo "  [PASS] Calico tigera-operator installed." || { echo "  [FAIL] tigera-operator not found."; PASS=false; }
kubectl get crds 2>/dev/null | grep -q "projectcalico.org" && echo "  [PASS] Calico CRDs present." || { echo "  [FAIL] Calico CRDs missing."; PASS=false; }

[ "$PASS" = true ] && { echo "✅ [SUCCESS] Question 6 PASSED!"; exit 0; } || { echo "❌ [FAILURE] Question 6 FAILED!"; exit 1; }
