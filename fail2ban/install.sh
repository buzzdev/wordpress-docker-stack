#!/bin/bash
# Install fail2ban filters and jails for Caddy + WordPress

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "Installing fail2ban configuration for Caddy + WordPress..."

# Copy filters
echo "Copying filters to /etc/fail2ban/filter.d/..."
sudo cp -v "$SCRIPT_DIR/filter.d/"*.conf /etc/fail2ban/filter.d/

# Copy jail config
echo "Copying jail configuration to /etc/fail2ban/jail.d/..."
sudo cp -v "$SCRIPT_DIR/jail.local" /etc/fail2ban/jail.d/caddy-wordpress.local

# Fix log permissions so fail2ban can read it
echo "Fixing log file permissions..."
LOG_FILE="/appl/wordpress/logs/caddy/access.log"
if [ -f "$LOG_FILE" ]; then
    sudo chmod 644 "$LOG_FILE" || true
fi

# Test filters
echo ""
echo "Testing filters..."
for filter in "$SCRIPT_DIR/filter.d/"*.conf; do
    filter_name=$(basename "$filter" .conf)
    echo "Testing: $filter_name"
    sudo fail2ban-regex "$LOG_FILE" "/etc/fail2ban/filter.d/$filter_name.conf" || true
    echo ""
done

# Restart fail2ban
echo "Restarting fail2ban..."
sudo systemctl restart fail2ban

# Wait for startup
sleep 2

# Show status
echo ""
echo "=== Fail2ban Status ==="
sudo fail2ban-client status

echo ""
echo "=== Installation Complete ==="
echo "Monitor with: sudo fail2ban-client status <jail-name>"
echo "View logs: sudo tail -f /var/log/fail2ban.log"
