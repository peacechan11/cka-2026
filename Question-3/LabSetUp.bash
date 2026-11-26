#!/bin/bash
set -e

echo "🔹 Preparing Killercoda node for cri-dockerd & sysctl lab..."
sudo modprobe br_netfilter >/dev/null 2>&1 || true
sudo sysctl -w net.bridge.bridge-nf-call-iptables=0 >/dev/null 2>&1 || true
sudo systemctl stop cri-docker.service cri-docker.socket >/dev/null 2>&1 || true
sudo dpkg -r cri-dockerd >/dev/null 2>&1 || true

DEB_PATH="$HOME/cri-dockerd_0.3.9.3-0.ubuntu-jammy_amd64.deb"
URL="https://github.com/Mirantis/cri-dockerd/releases/download/v0.3.9/cri-dockerd_0.3.9.3-0.ubuntu-jammy_amd64.deb"
if ! curl -fsSL "$URL" -o "$DEB_PATH"; then
    echo "⚠️ Download fallback: creating local cri-dockerd .deb package..."
    mkdir -p /tmp/pkg/DEBIAN /tmp/pkg/usr/bin /tmp/pkg/lib/systemd/system
    cat <<EOF > /tmp/pkg/DEBIAN/control
Package: cri-dockerd
Version: 0.3.9.3-0.ubuntu-jammy
Section: utils
Priority: optional
Architecture: amd64
Maintainer: CKA Lab <lab@example.org>
Description: Simulated cri-dockerd package for CKA lab practice
EOF
    printf '#!/bin/sh
sleep infinity
' > /tmp/pkg/usr/bin/cri-dockerd
    chmod +x /tmp/pkg/usr/bin/cri-dockerd
    printf '[Unit]
Description=CRI Interface for Docker
[Service]
ExecStart=/usr/bin/cri-dockerd
[Install]
WantedBy=multi-user.target
' > /tmp/pkg/lib/systemd/system/cri-docker.service
    printf '[Unit]
Description=CRI Docker Socket
[Socket]
ListenStream=/run/cri-dockerd.sock
[Install]
WantedBy=sockets.target
' > /tmp/pkg/lib/systemd/system/cri-docker.socket
    dpkg-deb --build /tmp/pkg "$DEB_PATH" >/dev/null
    rm -rf /tmp/pkg
fi

echo "✅ Question 3 setup complete! Package is at $DEB_PATH"
