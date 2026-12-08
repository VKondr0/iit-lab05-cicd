#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")"
install -m 0755 refresh.sh /usr/local/sbin/iit-lab05-refresh
cat > /etc/systemd/system/iit-lab05-refresh.service <<'UNIT'
[Unit]
Description=Update the lab 5 container from GHCR
Wants=network-online.target
After=network-online.target docker.service
Requires=docker.service

[Service]
Type=oneshot
ExecStart=/usr/local/sbin/iit-lab05-refresh
UNIT
cat > /etc/systemd/system/iit-lab05-refresh.timer <<'UNIT'
[Unit]
Description=Check GHCR for a new lab 5 image

[Timer]
OnBootSec=30s
OnUnitInactiveSec=60s
AccuracySec=5s
Unit=iit-lab05-refresh.service

[Install]
WantedBy=timers.target
UNIT
systemctl daemon-reload
systemctl start iit-lab05-refresh.service
systemctl enable --now iit-lab05-refresh.timer
