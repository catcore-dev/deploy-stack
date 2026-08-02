#!/usr/bin/env bash
set -euo pipefail

LOCAL_CIDR="${1:-192.168.0.0/16}"

echo "[mini-cloud] configuring UFW"
sudo ufw --force reset
sudo ufw default deny incoming
sudo ufw default allow outgoing

sudo ufw allow OpenSSH
sudo ufw allow from "${LOCAL_CIDR}" to any port 8081 proto tcp comment "Mini Cloud LAN"
sudo ufw allow from 100.64.0.0/10 to any port 8081 proto tcp comment "Tailscale"

sudo ufw --force enable
sudo ufw status verbose
