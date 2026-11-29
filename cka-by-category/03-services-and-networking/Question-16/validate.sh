#!/bin/bash

PASS=true
NAMESPACE="web-app"
GATEWAY_NAME="web-gateway"
HTTPROUTE_NAME="web-route"
GATEWAY_CLASS="nginx-class"
HOSTNAME="gateway.web.k8s.local"
SERVICE_NAME="web-service"
SERVICE_PORT=80
TLS_SECRET="web-tls"

echo "🔍 Validating Kubernetes Gateway API migration..."

if kubectl get gateway "$GATEWAY_NAME" -n "$NAMESPACE" >/dev/null 2>&1; then
  echo "  [PASS] Gateway '$GATEWAY_NAME' exists in namespace '$NAMESPACE'."
else
  echo "  [FAIL] Gateway '$GATEWAY_NAME' does not exist in namespace '$NAMESPACE'."
  exit 1
fi

gc=$(kubectl get gateway "$GATEWAY_NAME" -n "$NAMESPACE" -o jsonpath='{.spec.gatewayClassName}')
if [ "$gc" = "$GATEWAY_CLASS" ]; then
  echo "  [PASS] GatewayClass is '$GATEWAY_CLASS'."
else
  echo "  [FAIL] GatewayClass mismatch: expected '$GATEWAY_CLASS', got '$gc'."
  PASS=false
fi

GW_JSON=$(kubectl get gateway "$GATEWAY_NAME" -n "$NAMESPACE" -o json)
if python3 - "$GW_JSON" "$HOSTNAME" "$TLS_SECRET" <<'PY'
import json, sys
gw = json.loads(sys.argv[1])
host_exp, sec_exp = sys.argv[2], sys.argv[3]
listeners = gw.get("spec", {}).get("listeners", [])
https = [l for l in listeners if l.get("protocol") == "HTTPS"]
if not https:
    print("  [FAIL] No HTTPS listener found on Gateway.")
    sys.exit(1)
l = https[0]
ok = True
if l.get("hostname") != host_exp:
    print(f"  [FAIL] Listener hostname={l.get('hostname')} (expected {host_exp}).")
    ok = False
else:
    print(f"  [PASS] Listener hostname={host_exp}.")
if l.get("port") != 443:
    print(f"  [FAIL] Listener port={l.get('port')} (expected 443).")
    ok = False
else:
    print("  [PASS] Listener port=443.")
certs = l.get("tls", {}).get("certificateRefs", [])
sec = certs[0].get("name") if certs else None
if sec != sec_exp:
    print(f"  [FAIL] TLS secret={sec} (expected {sec_exp}).")
    ok = False
else:
    print(f"  [PASS] TLS secret={sec_exp}.")
sys.exit(0 if ok else 1)
PY
then
  :
else
  PASS=false
fi

if kubectl get httproute "$HTTPROUTE_NAME" -n "$NAMESPACE" >/dev/null 2>&1; then
  echo "  [PASS] HTTPRoute '$HTTPROUTE_NAME' exists in namespace '$NAMESPACE'."
else
  echo "  [FAIL] HTTPRoute '$HTTPROUTE_NAME' does not exist in namespace '$NAMESPACE'."
  exit 1
fi

route_hosts=$(kubectl get httproute "$HTTPROUTE_NAME" -n "$NAMESPACE" -o jsonpath='{.spec.hostnames[*]}')
if [[ " $route_hosts " == *" $HOSTNAME "* ]]; then
  echo "  [PASS] HTTPRoute includes hostname '$HOSTNAME'."
else
  echo "  [FAIL] HTTPRoute hostnames='$route_hosts' (expected '$HOSTNAME')."
  PASS=false
fi

parent_name=$(kubectl get httproute "$HTTPROUTE_NAME" -n "$NAMESPACE" -o jsonpath='{.spec.parentRefs[0].name}')
if [ "$parent_name" = "$GATEWAY_NAME" ]; then
  echo "  [PASS] HTTPRoute references parent Gateway '$GATEWAY_NAME'."
else
  echo "  [FAIL] HTTPRoute parentRef='$parent_name' (expected '$GATEWAY_NAME')."
  PASS=false
fi

backend_service=$(kubectl get httproute "$HTTPROUTE_NAME" -n "$NAMESPACE" -o jsonpath='{.spec.rules[0].backendRefs[0].name}')
backend_port=$(kubectl get httproute "$HTTPROUTE_NAME" -n "$NAMESPACE" -o jsonpath='{.spec.rules[0].backendRefs[0].port}')
if [ "$backend_service" = "$SERVICE_NAME" ] && [ "$backend_port" = "$SERVICE_PORT" ]; then
  echo "  [PASS] HTTPRoute backend references '$SERVICE_NAME:$SERVICE_PORT'."
else
  echo "  [FAIL] HTTPRoute backend='$backend_service:$backend_port' (expected '$SERVICE_NAME:$SERVICE_PORT')."
  PASS=false
fi

if [ "$PASS" = true ]; then
  echo "✅ [SUCCESS] Question 16 PASSED!"
  exit 0
else
  echo "❌ [FAILURE] Question 16 FAILED!"
  exit 1
fi
