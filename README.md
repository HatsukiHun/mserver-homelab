# m-server

My self-hosted Ubuntu home server built on spare desktop hardware. Everything is containerized in Docker, locked down behind LAN-only UFW rules and SSH keys, and accessed privately over Tailscale HTTPS without exposing random ports to the internet.

No cloud subscriptions, no third-party password managers, no bloat.

## Hardware & Base OS
- **Motherboard:** MSI B460M Pro-VDH WiFi (LGA 1200)
- **CPU:** Intel Core i5-10400 @ 2.90GHz (6C / 12T, QuickSync)
- **RAM:** 32 GB DDR4 (2x16 GB Corsair Vengeance @ 2666 MT/s)
- **Boot / Docker:** 500 GB Samsung 970 EVO Plus NVMe SSD
- **Storage Pool:** 2x4 TB WD Red Plus HDD (RAID 1 mirror)
- **OS:** Ubuntu 26.04.1 LTS (Kernel `7.0.0-48-generic`, `unattended-upgrades` enabled)
- **Remote Access:** SSH key-based auth only (password login disabled)
- **Network / Ingress:** Tailscale MagicDNS + `tailscale serve` for private tailnet-only HTTPS
- **Side Node:** Raspberry Pi 4 Model B running Home Assistant OS, AdGuard Home DNS, and ESPHome

## What's Running

### Core Infrastructure
| Service | Image / Tool | Access / Notes |
| --- | --- | --- |
| **Vaultwarden** | `vaultwarden/server:latest` | Bound to `127.0.0.1:8222`, proxied over Tailscale HTTPS (tailnet only). Signups off, 2FA on |
| **Portainer** | `portainer/portainer-ce:latest` | Docker management UI (`9443` / `8000`) |
| **Cockpit** | System service | Real-time Linux monitoring, logs, and web shell (`9090`) |
| **File Browser** | `filebrowser/filebrowser:latest` | Lightweight web file manager (`8080`) |
| **Minecraft Server** | `itzg/minecraft-server:latest` | Containerized Java multiplayer server (`25565`) |
| **playit.gg Agent** | `ghcr.io/playit-cloud/playit-agent:2.1` | Host-mode tunnel for game traffic without port forwarding |

### m-media (Media Stack & Automation)
- **Jellyfin / Plex:** Self-hosted media streaming servers
- **Sonarr & Radarr:** Automated TV show and movie management
- **Prowlarr:** Centralized indexer manager feeding `m-media`
- **Bazarr:** Automatic subtitle management
- **Overseerr / Jellyseerr:** Media request UI
- **qBittorrent (via Gluetun):** Download client routed strictly through a VPN container with `/dev/net/tun` passthrough

### m-apps (Self-Hosted Apps & Dashboards)
- **m-dash (Homepage / Homarr):** Unified dashboard linking all services and live stats
- **Immich:** Self-hosted Google Photos replacement with mobile backup
- **Nextcloud:** Private cloud storage and file sync
- **Paperless-ngx:** Document management and OCR indexing
- **FreshRSS:** Self-hosted RSS feed aggregator
- **Uptime Kuma:** Service uptime monitoring and alerts

### m-net (Networking, Reverse Proxy & Monitoring)
- **Nginx Proxy Manager / Traefik:** Reverse proxy handling local routing and SSL alongside Tailscale & NetBird
- **NetBird:** Secondary zero-trust mesh overlay alongside Tailscale
- **AdGuard Home:** Network-wide DNS ad blocking running on the Raspberry Pi 4 node
- **Prometheus + Grafana:** Metrics collection and system/container dashboards

## Security & Hardening
- **SSH:** Password authentication disabled; key-only access
- **Firewall (UFW):** Active - strictly allows `22`, `8080`, `9090`, `9443`, and `25565` from local subnet only (`192.168.1.0/24`)
- **Zero Public Exposure (Vaultwarden):** Bound strictly to loopback (`127.0.0.1:8222`) and reverse-proxied privately via `tailscale serve` (tailnet only)
- **Vaultwarden Lockdown:** `SIGNUPS_ALLOWED=false`, admin panel protected by an Argon2id hash (commented out when not inviting users), TOTP 2FA enforced
- **Migration:** Full KeePass XML export imported into Vaultwarden, unencrypted export permanently wiped
- **Auto Patching:** `unattended-upgrades` handles OS security updates automatically

## Automated Backups
Vaultwarden's SQLite database is backed up daily at **3:00 AM** via `cron` using `sqlite3 .backup` so snapshots are safe while the container is actively running.

- Archives the DB snapshot, `config.json`, RSA keys, attachments, and sends into a single `.tar.gz`
- Automatically rotates and deletes backups older than **14 days**
- Script located at `scripts/backup-vaultwarden.sh`

## Repo Structure
- `scripts/backup-vaultwarden.sh` - Daily Vaultwarden SQLite snapshot & 14-day rotation script
- `vaultwarden/docker-compose.yml` & `.env.example` - Hardened Vaultwarden compose setup
- `m-media/compose.yaml` & `.env.example` - Gluetun VPN & `m-media` stack config

## Stack
Ubuntu 26.04.1 LTS | Docker | Docker Compose | Tailscale | NetBird | Vaultwarden | Portainer | Cockpit | File Browser | Jellyfin | Plex | Sonarr | Radarr | Prowlarr | Bazarr | Overseerr | qBittorrent | Gluetun | Immich | Nextcloud | Paperless-ngx | FreshRSS | Uptime Kuma | Homepage | Homarr | Nginx Proxy Manager | Traefik | Prometheus | Grafana | AdGuard Home | UFW | SQLite | Bash | Cron

