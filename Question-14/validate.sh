#!/bin/bash
PASS=true
RES="$HOME/resources.yaml"
SUBJ="$HOME/subject.yaml"

[ -s "$RES" ] && grep -q "certificates.cert-manager.io" "$RES" && ! grep -q "apiVersion:" "$RES" && echo "  [PASS] '$RES' valid." || { echo "  [FAIL] '$RES' invalid or missing."; PASS=false; }
[ -s "$SUBJ" ] && grep -qiE "subject|commonName|organizations" "$SUBJ" && echo "  [PASS] '$SUBJ' valid." || { echo "  [FAIL] '$SUBJ' invalid or missing."; PASS=false; }

[ "$PASS" = true ] && { echo "✅ [SUCCESS] Question 14 PASSED!"; exit 0; } || { echo "❌ [FAILURE] Question 14 FAILED!"; exit 1; }
