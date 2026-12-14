#!/usr/bin/env bash
set -euo pipefail

# One-shot Ubuntu 22.04 / 24.04 deployment script for Shri Mali Medical Hall (PharmaLedger)
# Usage: sudo bash deploy/setup_server.sh your-subdomain.duckdns.org

if [[ "${EUID}" -ne 0 ]]; then
  echo "Please run with sudo: sudo bash deploy/setup_server.sh <your-subdomain.duckdns.org>"
  exit 1
fi

DOMAIN="${1:-}"
if [[ -z "${DOMAIN}" ]]; then
  read -rp "Enter your DuckDNS domain (e.g., shrimalimedical.duckdns.org): " DOMAIN
fi

DOMAIN="$(echo "${DOMAIN}" | tr -d '[:space:]')"
if [[ -z "${DOMAIN}" ]]; then
  echo "Error: Domain cannot be empty."
  exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APP_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
APP_USER="${SUDO_USER:-$(whoami)}"

DB_NAME="pharmaledger"
DB_USER="pharma_app"
DB_PASS="${DB_PASSWORD:-PharmaLocal@2026}"
AUTH_USER="${APP_AUTH_USER:-shirshankit}"
AUTH_PASS="${APP_AUTH_PASSWORD:-ShriMali@2026}"

echo "==> Deploying PharmaLedger from: ${APP_DIR} (user: ${APP_USER}, domain: ${DOMAIN})"

# 1. Add 2 GB swap if VM has <= 2 GB RAM and no active swap (safe for B1ls/B1s Azure VMs)
TOTAL_MEM_MB="$(awk '/MemTotal/ {print int($2/1024)}' /proc/meminfo)"
if [[ "${TOTAL_MEM_MB}" -le 2048 ]] && ! swapon --show | grep -q '/swapfile'; then
  echo "==> Creating 2G /swapfile for low-RAM VM (${TOTAL_MEM_MB} MB RAM)..."
  fallocate -l 2G /swapfile || dd if=/dev/zero of=/swapfile bs=1M count=2048
  chmod 600 /swapfile
  mkswap /swapfile
  swapon /swapfile
  echo '/swapfile none swap sw 0 0' >> /etc/fstab
fi

# 2. Install system packages (Python, MySQL 8, Caddy)
echo "==> Installing Python, MySQL Server, and Caddy..."
apt-get update -y
apt-get install -y python3-venv python3-pip mysql-server curl debian-keyring debian-archive-keyring apt-transport-https

if ! command -v caddy >/dev/null 2>&1; then
  curl -1sLf 'https://dl.cloudsmith.io/public/caddy/stable/gpg.key' | gpg --dearmor --yes -o /usr/share/keyrings/caddy-stable-archive-keyring.gpg
  curl -1sLf 'https://dl.cloudsmith.io/public/caddy/stable/debian.deb.txt' > /etc/apt/sources.list.d/caddy-stable.list
  apt-get update -y
  apt-get install -y caddy
fi

systemctl enable --now mysql

# 3. Create MySQL database, app user, and restore backup if tables do not exist yet
echo "==> Configuring MySQL database (${DB_NAME})..."
mysql -e "CREATE DATABASE IF NOT EXISTS \`${DB_NAME}\` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"
mysql -e "CREATE USER IF NOT EXISTS '${DB_USER}'@'127.0.0.1' IDENTIFIED BY '${DB_PASS}';"
mysql -e "CREATE USER IF NOT EXISTS '${DB_USER}'@'localhost' IDENTIFIED BY '${DB_PASS}';"
mysql -e "GRANT ALL PRIVILEGES ON \`${DB_NAME}\`.* TO '${DB_USER}'@'127.0.0.1';"
mysql -e "GRANT ALL PRIVILEGES ON \`${DB_NAME}\`.* TO '${DB_USER}'@'localhost';"
mysql -e "GRANT SUPER, SET_USER_ID ON *.* TO '${DB_USER}'@'127.0.0.1';" 2>/dev/null || true
mysql -e "SET GLOBAL log_bin_trust_function_creators = 1;" 2>/dev/null || true
mysql -e "FLUSH PRIVILEGES;"

HAS_TABLES="$(mysql -N -B -e "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='${DB_NAME}' AND table_name='medicines';")"
if [[ "${HAS_TABLES}" -eq 0 ]]; then
  echo "==> Importing database/pharmaledger_backup.sql..."
  mysql "${DB_NAME}" < "${APP_DIR}/database/pharmaledger_backup.sql"
else
  echo "==> Database tables already exist; skipping SQL import."
fi

# 4. Create Python virtual environment & install dependencies
echo "==> Setting up Python virtual environment..."
sudo -u "${APP_USER}" python3 -m venv "${APP_DIR}/backend/.venv"
sudo -u "${APP_USER}" "${APP_DIR}/backend/.venv/bin/pip" install --upgrade pip
sudo -u "${APP_USER}" "${APP_DIR}/backend/.venv/bin/pip" install -r "${APP_DIR}/backend/requirements.txt"

# 5. Create .env if missing
if [[ ! -f "${APP_DIR}/.env" ]]; then
  echo "==> Creating ${APP_DIR}/.env..."
  SESSION_SECRET="$(openssl rand -hex 32)"
  cat > "${APP_DIR}/.env" <<EOF
DB_HOST=127.0.0.1
DB_PORT=3306
DB_USER=${DB_USER}
DB_PASSWORD=${DB_PASS}
DB_NAME=${DB_NAME}

APP_AUTH_USER=${AUTH_USER}
APP_AUTH_PASSWORD=${AUTH_PASS}
APP_SESSION_SECRET=${SESSION_SECRET}
APP_SESSION_TTL_SECONDS=604800
APP_COOKIE_SECURE=true
EOF
  chown "${APP_USER}:${APP_USER}" "${APP_DIR}/.env"
  chmod 600 "${APP_DIR}/.env"
else
  echo "==> ${APP_DIR}/.env already exists; keeping existing config."
fi

# 6. Install and start systemd service
echo "==> Configuring systemd service (pharmaledger.service)..."
sed \
  -e "s|__APP_USER__|${APP_USER}|g" \
  -e "s|__APP_DIR__|${APP_DIR}|g" \
  "${APP_DIR}/deploy/pharmaledger.service" > /etc/systemd/system/pharmaledger.service

systemctl daemon-reload
systemctl enable --now pharmaledger.service
systemctl restart pharmaledger.service

# 7. Configure Caddy reverse proxy with automatic HTTPS
echo "==> Configuring Caddy HTTPS reverse proxy for ${DOMAIN}..."
sed "s|__DOMAIN__|${DOMAIN}|g" "${APP_DIR}/deploy/Caddyfile" > /etc/caddy/Caddyfile
caddy validate --config /etc/caddy/Caddyfile
systemctl enable --now caddy.service
systemctl restart caddy.service

# 8. Open UFW firewall if active
if command -v ufw >/dev/null 2>&1 && ufw status | grep -q "Status: active"; then
  ufw allow 80/tcp
  ufw allow 443/tcp
fi

sleep 2
echo "==> Verifying local API health:"
curl -sS http://127.0.0.1:8000/api/health
echo ""
echo ""
echo "Deployment complete!"
echo "Make sure TCP ports 80 and 443 are open in your Azure VM Network Security Group."
echo "Open: https://${DOMAIN}"
