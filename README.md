# deploy-stack

**Production Docker Compose stack for a personal cloud. Nextcloud + MariaDB + Redis, with backups and security hardening.**

I built this stack for myself — I wanted my own cloud on a Raspberry Pi 5, with files accessible from any device. No Google Drive subscriptions, no storage limits. Went through 5 iterations from a static HTML mockup to a fully secured production environment.

## What's in the stack

| Service | Purpose |
|---------|---------|
| **Nextcloud** | Cloud storage — files, calendars, contacts |
| **MariaDB 11.4** | Database backend for Nextcloud |
| **Redis 7.2** | Caching layer (takes load off the database) |
| **Cron** | Nextcloud background jobs |
| **Nginx** (optional) | Reverse proxy with HTTPS |
| **Cloudflare Tunnel** (optional) | Internet access without opening ports |

## Why it's solid

Every detail was thought through:

- **Security**: all containers with `no-new-privileges`, isolated bridge network, UFW + Fail2ban on the host, passwords via `.env`
- **Reliability**: healthchecks for every service, auto-restart on failure
- **Backups**: systemd timer dumps the database every 6 hours + rsync for files. Restore script included
- **Remote access**: Cloudflare Tunnel (no public IP needed) or Tailscale (VPN)

## Quick start

```bash
git clone https://github.com/catcore-dev/deploy-stack.git
cd deploy-stack
cp .env.example .env    # edit passwords
nano .env
docker compose up -d
```

Cloud is live at `http://localhost:8081`.

## Backups

```bash
sudo cp systemd/mini-cloud-backup.* /etc/systemd/system/
sudo systemctl enable --now mini-cloud-backup.timer
```

Backups land in `/srv/mini-cloud/backups/`. Kept for 14 days, old ones auto-deleted.

## Repo structure

```
├── docker-compose.yml          # main stack (4 services)
├── .env.example                # environment template
├── config/
│   ├── php/uploads.ini         # PHP limits
│   └── nextcloud/              # custom Nextcloud configs
├── scripts/
│   ├── backup.sh               # database + file backup
│   ├── restore.sh              # restore from backup
│   ├── healthcheck.sh          # health check
│   └── post-install.sh         # initial setup
├── systemd/                    # systemd unit + timer for backups
├── security/
│   ├── ufw-rules.sh            # firewall rules
│   └── fail2ban/jail.local     # brute-force protection
└── versions/                   # version history (v1 → v5)
```

## Tested on

- Raspberry Pi 5 (8 GB RAM) — Debian 12 — running for half a year without issues
- Debian 13 VM — works fine
- Ubuntu Server 22.04 — works fine

System requirements are modest: 2 cores, 2 GB RAM, 20 GB disk. Flies on an RPi 5.

## Version history

1. **v1** — static HTML mockup, just to see how it looks
2. **v2** — redesigned layout, mobile-responsive
3. **v3** — real Node.js server, port 8081
4. **v4** — Cloudflare Tunnel for external access, PWA support
5. **v5** (current) — full Docker Compose, MariaDB, Redis, backups, security

Detailed history in `versions/VERSIONS.md` (in Russian).

---

Built for self-hosting — no subscriptions, no third-party servers, your data stays on your hardware. MIT license.
