#!/bin/bash
PASS=true

dpkg -s cri-dockerd >/dev/null 2>&1 && echo "  [PASS] Package 'cri-dockerd' is installed." || { echo "  [FAIL] Package 'cri-dockerd' NOT installed."; PASS=false; }
systemctl is-enabled cri-docker.service >/dev/null 2>&1 && echo "  [PASS] cri-docker.service enabled." || { echo "  [FAIL] cri-docker.service NOT enabled."; PASS=false; }
systemctl is-active cri-docker.service >/dev/null 2>&1 && echo "  [PASS] cri-docker.service active." || { echo "  [FAIL] cri-docker.service NOT active."; PASS=false; }

VAL=$(sysctl -n net.bridge.bridge-nf-call-iptables 2>/dev/null || true)
[ "$VAL" = "1" ] && echo "  [PASS] net.bridge.bridge-nf-call-iptables=1." || { echo "  [FAIL] sysctl value='$VAL' (expected 1)."; PASS=false; }

grep -rqE 'net\.bridge\.bridge-nf-call-iptables[[:space:]]*=[[:space:]]*1' /etc/sysctl.d/ /etc/sysctl.conf 2>/dev/null && echo "  [PASS] sysctl persisted under /etc/sysctl.d/." || { echo "  [FAIL] sysctl NOT persisted under /etc/sysctl.d/."; PASS=false; }

[ "$PASS" = true ] && { echo "✅ [SUCCESS] Question 3 PASSED!"; exit 0; } || { echo "❌ [FAILURE] Question 3 FAILED!"; exit 1; }
