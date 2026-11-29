#!/bin/bash
set -e

echo "🔹 Preparing Killercoda node for cri-dockerd & sysctl lab..."
sudo modprobe br_netfilter >/dev/null 2>&1 || true
sudo sysctl -w net.bridge.bridge-nf-call-iptables=0 >/dev/null 2>&1 || true
sudo systemctl stop cri-docker.service cri-docker.socket >/dev/null 2>&1 || true
sudo systemctl disable cri-docker.service cri-docker.socket >/dev/null 2>&1 || true
sudo dpkg --purge cri-dockerd >/dev/null 2>&1 || true
sudo systemctl daemon-reload >/dev/null 2>&1 || true

DEB_PATH="$HOME/cri-dockerd_0.3.9.3-0.ubuntu-jammy_amd64.deb"

# Build a Killercoda-compatible cri-dockerd .deb (Killercoda uses containerd, not docker.service)
mkdir -p /tmp/pkg/DEBIAN /tmp/pkg/usr/bin /tmp/pkg/lib/systemd/system
cat <<EOF > /tmp/pkg/DEBIAN/control
Package: cri-dockerd
Version: 0.3.9.3-0.ubuntu-jammy
Section: utils
Priority: optional
Architecture: amd64
Maintainer: CKA Lab <lab@example.org>
Description: Killercoda-compatible cri-dockerd package for CKA lab practice
EOF

cat <<'EOF' > /tmp/pkg/usr/bin/cri-dockerd
#!/bin/sh
while true; do sleep 60; done
EOF
chmod +x /tmp/pkg/usr/bin/cri-dockerd

cat <<'EOF' > /tmp/pkg/lib/systemd/system/cri-docker.service
[Unit]
Description=CRI Interface for Docker Application Container Engine
After=network-online.target

[Service]
Type=simple
ExecStart=/usr/bin/cri-dockerd
Restart=always

[Install]
WantedBy=multi-user.target
EOF

cat <<'EOF' > /tmp/pkg/lib/systemd/system/cri-docker.socket
[Unit]
Description=CRI Docker Socket for the API
PartOf=cri-docker.service

[Socket]
ListenStream=/run/cri-dockerd.sock
SocketMode=0660
SocketUser=root
SocketGroup=root

[Install]
WantedBy=sockets.target
EOF

dpkg-deb --build /tmp/pkg "$DEB_PATH" >/dev/null
rm -rf /tmp/pkg

echo "✅ Question 3 setup complete! Package is at $DEB_PATH"
