#!/bin/bash
PASS=true
NS="sound-repeater"

kubectl get ingress echo -n "$NS" >/dev/null 2>&1 && echo "  [PASS] Ingress 'echo' exists." || { echo "  [FAIL] Ingress 'echo' not found."; exit 1; }

HOST=$(kubectl get ingress echo -n "$NS" -o jsonpath='{.spec.rules[0].host}')
PATH_VAL=$(kubectl get ingress echo -n "$NS" -o jsonpath='{.spec.rules[0].http.paths[0].path}')
SVC=$(kubectl get ingress echo -n "$NS" -o jsonpath='{.spec.rules[0].http.paths[0].backend.service.name}')
PORT=$(kubectl get ingress echo -n "$NS" -o jsonpath='{.spec.rules[0].http.paths[0].backend.service.port.number}')

[ "$HOST" = "example.org" ] && echo "  [PASS] Host is 'example.org'." || { echo "  [FAIL] Host='$HOST' (expected 'example.org')."; PASS=false; }
[ "$PATH_VAL" = "/echo" ] && [ "$SVC" = "echoserver-service" ] && [ "$PORT" = "8080" ] && echo "  [PASS] Routes /echo -> echoserver-service:8080." || { echo "  [FAIL] Routing mismatch ($PATH_VAL -> $SVC:$PORT)."; PASS=false; }

SVC_IP=$(kubectl get svc ingress-nginx-controller -n ingress-nginx -o jsonpath='{.spec.clusterIP}' 2>/dev/null || true)
HTTP_CODE=$(curl -o /dev/null -s -w "%{http_code}" -H "Host: example.org" "http://${SVC_IP}/echo" || true)
[ "$HTTP_CODE" = "200" ] && echo "  [PASS] HTTP check returned 200." || { echo "  [FAIL] HTTP check returned '$HTTP_CODE' (expected 200)."; PASS=false; }

[ "$PASS" = true ] && { echo "✅ [SUCCESS] Question 2 PASSED!"; exit 0; } || { echo "❌ [FAILURE] Question 2 FAILED!"; exit 1; }
