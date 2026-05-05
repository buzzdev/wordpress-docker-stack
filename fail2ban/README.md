# Fail2ban Configuration for Caddy + WordPress

This directory contains fail2ban configuration files to protect your WordPress site running behind Caddy.

## Files

- `jail.local` - Jail definitions (enable/disable filters, set ban times)
- `filter.d/caddy-wp-login.conf` - Filter for WordPress login attempts
- `filter.d/caddy-wp-xmlrpc.conf` - Filter for XML-RPC attacks
- `filter.d/caddy-http-auth.conf` - Filter for HTTP authentication failures
- `filter.d/caddy-badbots.conf` - Filter for known bad bots and scanners
- `filter.d/caddy-404.conf` - Filter for excessive 404 errors (scanning)

**Note:** All filters include `datepattern` configuration to handle Caddy's UTC timestamps correctly.

## Installation

1. Copy filter files to fail2ban directory:
```bash
sudo cp filter.d/*.conf /etc/fail2ban/filter.d/
```

2. Copy jail configuration:
```bash
sudo cp jail.local /etc/fail2ban/jail.d/caddy-wordpress.local
```

3. Ensure fail2ban can read the Caddy log file:
```bash
sudo chmod 644 /appl/wordpress/logs/caddy/access.log
# Or add fail2ban user to appropriate group
```

4. Test the filters:
```bash
sudo fail2ban-regex /appl/wordpress/logs/caddy/access.log /etc/fail2ban/filter.d/caddy-wp-login.conf
```

5. Restart fail2ban:
```bash
sudo systemctl restart fail2ban
```

6. Check status:
```bash
sudo fail2ban-client status
sudo fail2ban-client status caddy-wp-login
```

## Ban Configuration

- **WordPress Login**: 5 failures → 1 hour ban
- **XML-RPC**: 3 attempts → 24 hour ban
- **404 Scanning**: 20 requests in 60s → 6 hour ban
- **Bad Bots**: 10 requests → 24 hour ban

## Monitoring

View banned IPs:
```bash
sudo fail2ban-client status caddy-wp-login
sudo fail2ban-client get caddy-wp-login banned
```

Unban an IP:
```bash
sudo fail2ban-client set caddy-wp-login unbanip <IP_ADDRESS>
```

View fail2ban log:
```bash
sudo tail -f /var/log/fail2ban.log
```
