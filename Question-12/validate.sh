#!/bin/bash
PASS=true
[ -f /tmp/.q12_netpol_checksums ] && sha256sum -c /tmp/.q12_netpol_checksums >/dev/null 2>&1 && echo "  [PASS] Samples intact." || { echo "  [FAIL] Samples modified/deleted."; PASS=false; }

POLS=$(kubectl get netpol -n backend -o jsonpath='{range .items[*]}{.metadata.name} {end}' | xargs)
[ "$POLS" = "allow-frontend-to-backend" ] && echo "  [PASS] Correct NetworkPolicy applied." || { echo "  [FAIL] Found policies: '$POLS'."; PASS=false; }

[ "$PASS" = true ] && { echo "✅ [SUCCESS] Question 12 PASSED!"; exit 0; } || { echo "❌ [FAILURE] Question 12 FAILED!"; exit 1; }
