#!/bin/bash
set -euo pipefail

dnf install -y docker
systemctl enable --now docker

cat >/usr/local/sbin/update-lab-site <<'SCRIPT'
#!/bin/bash
set -euo pipefail

image=ghcr.io/vkondr0/iit-lab05-cicd:latest
container=iit-lab-site

docker pull "$image"
available=$(docker image inspect --format '{{.Id}}' "$image")
running=$(docker container inspect --format '{{.Image}} {{.State.Running}}' "$container" 2>/dev/null || true)
if [[ "$running" == "$available true" ]]; then
    exit 0
fi
if docker container inspect "$container" >/dev/null 2>&1; then
    docker rm -f "$container"
fi
docker run -d --restart unless-stopped --name "$container" -p 80:80 "$image"
SCRIPT
chmod 755 /usr/local/sbin/update-lab-site

cat >/etc/systemd/system/iit-lab-site.service <<'UNIT'
[Unit]
Description=Pull and run the latest image of the lab site
Requires=docker.service
After=docker.service network-online.target
Wants=network-online.target

[Service]
Type=oneshot
ExecStart=/usr/local/sbin/update-lab-site
UNIT

cat >/etc/systemd/system/iit-lab-site.timer <<'UNIT'
[Unit]
Description=Periodically check for an updated lab site image

[Timer]
OnBootSec=15s
OnUnitInactiveSec=60s
AccuracySec=5s

[Install]
WantedBy=timers.target
UNIT

systemctl daemon-reload
systemctl enable --now iit-lab-site.timer
