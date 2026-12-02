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

if [ ! -f "$APP_DIR/.env" ]; then
  install -o "$APP_USER" -g "$APP_USER" -m 600 "$APP_DIR/.env.example" "$APP_DIR/.env"
fi

echo
echo "AttendX dependencies installed."
echo "1. Edit $APP_DIR/.env and set SECRET_KEY, DATABASE_URL, ADMIN_EMAIL and ADMIN_PASSWORD."
echo "2. Set COOKIE_SECURE=1 after configuring HTTPS."
echo "3. Start manually with:"
echo "   cd $APP_DIR && set -a && source .env && set +a && .venv/bin/gunicorn app:app --bind 127.0.0.1:8000 --workers 2 --threads 4 --timeout 120"
echo "4. Configure Nginx/Caddy and a systemd service; see deploy/VPS.md."
