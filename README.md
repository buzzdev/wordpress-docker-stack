# WordPress – Dockerized Staging Environment

Dockerized WordPress staging setup. Includes Caddy as a reverse proxy, MariaDB, Mailpit for local mail testing, phpMyAdmin, and Fail2ban intrusion protection.

> **Note:** Only infrastructure configuration is version-controlled. The WordPress installation (`wp_data/`) is git-ignored and must be initialized separately.

---

## Stack

| Service | Image | Purpose |
|---|---|---|
| `wordpress` | `wordpress:php8.2-fpm` | WordPress via PHP-FPM |
| `db` | `mariadb:11` | Database (bound to `127.0.0.1:3306`) |
| `caddy` | `caddy:2` | Reverse proxy with HTTPS |
| `caddy_logrotate` | `alpine:3.20` | Daily log rotation (7-day retention) |
| `mailpit` | `axllent/mailpit` | Local SMTP + web UI (SSH tunnel) |
| `phpmyadmin` | `phpmyadmin/phpmyadmin` | DB admin UI (bound to `127.0.0.1:8080`) |

---

## Getting Started

### 1. Configure environment

Copy `.env.example` to `.env` (or edit `.env` directly) and set secure values:

```
SITE_URL=https://your-domain.com
DB_NAME=wordpress
DB_USER=wordpress
DB_PASSWORD=CHANGE_ME_LONG_RANDOM_PASSWORD
WP_TABLE_PREFIX=wp_
```

### 2. Start services

```bash
docker compose up -d
```

WordPress will be available at `https://your-domain.com` once Caddy obtains a TLS certificate.

### 3. Access local tools (via SSH tunnel)

| Tool | Tunnel | URL |
|---|---|---|
| phpMyAdmin | `ssh -L 8080:localhost:8080 user@host` | http://localhost:8080 |
| Mailpit UI | `ssh -L 8025:localhost:8025 user@host` | http://localhost:8025 |

---

## Repository Structure

```
.
├── .env                  # Environment variables (not committed)
├── .gitignore
├── Caddyfile             # Caddy web server configuration
├── compose.yaml          # Docker Compose service definitions
├── fail2ban/             # Fail2ban rules for Caddy + WordPress
├── php-conf/
│   └── uploads.ini       # PHP upload/memory limits
├── logs/                 # Caddy access logs (git-ignored)
├── backup/               # DB and data backups (git-ignored)
└── wp_data/              # WordPress installation (git-ignored)
```

---

## Configuration Details

### Caddy (`Caddyfile`)

- Serves PHP via FastCGI to `wordpress:9000`
- Security headers: HSTS, `X-Frame-Options`, `X-Content-Type-Options`, `Referrer-Policy`
- `X-Robots-Tag: noindex, nofollow` to prevent staging from being indexed
- Blocks `xmlrpc.php`, `wp-config.php`, and dotfiles with `403`
- Max upload body: 128 MB
- Compression: Zstd + Gzip

### PHP (`php-conf/uploads.ini`)

```ini
upload_max_filesize = 128M
post_max_size       = 128M
memory_limit        = 256M
max_execution_time  = 300
```

### WordPress environment variables (via `compose.yaml`)

| Variable | Value |
|---|---|
| `WP_ENVIRONMENT_TYPE` | `staging` |
| `DISALLOW_FILE_EDIT` | `false` |
| `WP_AUTO_UPDATE_CORE` | `true` |

---

## Security

- **Fail2ban** monitors Caddy access logs and bans IPs after repeated failures. See [`fail2ban/README.md`](fail2ban/README.md) for setup instructions.
- **phpMyAdmin** and **MariaDB** are bound to `127.0.0.1` only — not publicly accessible.
- **Mailpit** SMTP/UI is local-only; access via SSH tunnel.
- **`.env`** is git-ignored — never commit credentials.

---

## Backup & Restore

Backups are stored in `backup/` (git-ignored):

- `backup/wordpress.sql` — MariaDB dump
- `backup/wp_data.tgz` — Full WordPress file archive

To restore the database:

```bash
docker compose exec -T db mariadb -u"$DB_USER" -p"$DB_PASSWORD" "$DB_NAME" < backup/wordpress.sql
```

---

## Author

[buzzdev.net](https://buzzdev.net)
