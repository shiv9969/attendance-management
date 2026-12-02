#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail

cd "$(dirname "$0")/.."

pkg update -y
pkg install -y python

python -m venv .venv
source .venv/bin/activate
python -m pip install --upgrade pip
pip install -r requirements.txt

mkdir -p instance
if [ ! -f .env ]; then
  cp .env.example .env
  echo "Created .env. Edit it and set SECRET_KEY before public use."
fi

echo
echo "AttendX is ready. Start it with:"
echo "  source .venv/bin/activate && set -a && source .env && set +a && gunicorn app:app --bind 0.0.0.0:5000 --workers 1 --threads 4"
echo "Open http://127.0.0.1:5000 on this device."
