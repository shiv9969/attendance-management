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

if [ ! -f info_local.py ]; then
  cp info.local.py.example info_local.py
  chmod 600 info_local.py
  echo "Created info_local.py. Edit it before public use."
fi

echo
echo "AttendX is ready. Start it with:"
echo "  source .venv/bin/activate && gunicorn app:app --bind 0.0.0.0:5000 --workers 1 --threads 4"
echo "Open http://127.0.0.1:5000 on this device."
