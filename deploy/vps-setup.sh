#!/usr/bin/env bash
set -euo pipefail

if [ "$(id -u)" -ne 0 ]; then
  echo "Run with sudo: sudo bash deploy/vps-setup.sh"
  exit 1
fi

APP_DIR="$(cd "$(dirname "$0")/.." && pwd)"
APP_USER="${SUDO_USER:-$USER}"

apt-get update
apt-get install -y python3 python3-venv python3-pip build-essential libpq-dev
install -d -o "$APP_USER" -g "$APP_USER" "$APP_DIR/instance"
sudo -u "$APP_USER" python3 -m venv "$APP_DIR/.venv"
sudo -u "$APP_USER" "$APP_DIR/.venv/bin/pip" install --upgrade pip
sudo -u "$APP_USER" "$APP_DIR/.venv/bin/pip" install -r "$APP_DIR/requirements-postgres.txt"

if [ ! -f "$APP_DIR/info_local.py" ]; then
  install -o "$APP_USER" -g "$APP_USER" -m 600 "$APP_DIR/info.local.py.example" "$APP_DIR/info_local.py"
fi

echo
echo "AttendX dependencies installed."
echo "1. Edit $APP_DIR/info_local.py and set SECRET_KEY, DATABASE_URL, ADMIN_EMAIL, ADMIN_PASSWORD and SMTP settings."
echo "2. Set COOKIE_SECURE = True only after HTTPS is configured."
echo "3. Start with: cd $APP_DIR && .venv/bin/gunicorn app:app --bind 127.0.0.1:8000 --workers 2 --threads 4 --timeout 120"
echo "4. Configure Nginx/Caddy and systemd; see deploy/VPS.md."
