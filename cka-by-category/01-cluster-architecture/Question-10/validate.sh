#!/bin/bash
PASS=true
TARGET="$HOME/argo-helm.yaml"

helm repo list 2>/dev/null | grep -qE "^argo[[:space:]]+https://argoproj\.github\.io/argo-helm" && echo "  [PASS] Helm repo 'argo' added." || { echo "  [FAIL] Helm repo 'argo' missing."; PASS=false; }
[ -s "$TARGET" ] && echo "  [PASS] '$TARGET' exists." || { echo "  [FAIL] '$TARGET' missing."; exit 1; }
! grep -q "kind: CustomResourceDefinition" "$TARGET" && echo "  [PASS] No CRDs in '$TARGET'." || { echo "  [FAIL] CRDs found in '$TARGET'."; PASS=false; }
grep -q "argo-cd-7.7.3" "$TARGET" && grep -q "namespace: argocd" "$TARGET" && echo "  [PASS] Matches chart 7.7.3 & namespace argocd." || { echo "  [FAIL] Chart version or namespace mismatch."; PASS=false; }

[ "$PASS" = true ] && { echo "✅ [SUCCESS] Question 10 PASSED!"; exit 0; } || { echo "❌ [FAILURE] Question 10 FAILED!"; exit 1; }
