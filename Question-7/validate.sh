#!/bin/bash
PASS=true
SC="local-path"

kubectl get sc "$SC" >/dev/null 2>&1 || { echo "  [FAIL] StorageClass '$SC' not found."; exit 1; }
PROV=$(kubectl get sc "$SC" -o jsonpath='{.provisioner}')
MODE=$(kubectl get sc "$SC" -o jsonpath='{.volumeBindingMode}')
DEF=$(kubectl get sc "$SC" -o jsonpath='{.metadata.annotations.storageclass\.kubernetes\.io/is-default-class}')

[ "$PROV" = "rancher.io/local-path" ] && echo "  [PASS] Provisioner=rancher.io/local-path." || { echo "  [FAIL] Provisioner='$PROV'."; PASS=false; }
[ "$MODE" = "WaitForFirstConsumer" ] && echo "  [PASS] volumeBindingMode=WaitForFirstConsumer." || { echo "  [FAIL] volumeBindingMode='$MODE'."; PASS=false; }
[ "$DEF" = "true" ] && echo "  [PASS] Marked as default StorageClass." || { echo "  [FAIL] Not marked default."; PASS=false; }

[ "$PASS" = true ] && { echo "✅ [SUCCESS] Question 7 PASSED!"; exit 0; } || { echo "❌ [FAILURE] Question 7 FAILED!"; exit 1; }
