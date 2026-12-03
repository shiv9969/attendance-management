# AttendX — Attendance Management System

AttendX is a Flask-based attendance management web application with student, teacher, college-admin and system-admin workflows.

> **Deployment branch:** `deploy-multiplatform`. The `main` branch is unchanged.

## Configuration (Python only — no .env required)

Application settings are defined in `info.py`. It contains the database URL, secret key, initial system-admin credentials, cookie/HTTPS setting, port, SMTP, optional phone-number collection and SMS notification settings. Login sessions last 30 days.

For real deployments, keep credentials out of GitHub:

1. Copy the private template:
   ```bash
   cp info.local.py.example info_local.py
   chmod 600 info_local.py
   nano info_local.py
   ```
2. Set a new random `SECRET_KEY`, your PostgreSQL `DATABASE_URL`, `ADMIN_EMAIL`, a strong `ADMIN_PASSWORD`, and SMTP details if email OTP and notifications are needed. Keep `SMS_ENABLED = False` until Twilio credentials are configured.
3. `info.py` automatically loads the optional `info_local.py` overrides. The private file is ignored by Git.

Generate a key with:
```bash
python -c "import secrets; print(secrets.token_urlsafe(48))"
```

SQLite is suitable for local testing. Use PostgreSQL for public/production deployments and especially for multiple application instances. Never commit production credentials, database URLs, SMTP app passwords, or `info_local.py`.

## Run locally

### Linux / macOS
```bash
git clone -b deploy-multiplatform https://github.com/shiv9969/attendance-management.git
cd attendance-management
python3 -m venv .venv
source .venv/bin/activate
pip install --upgrade pip
pip install -r requirements.txt
cp info.local.py.example info_local.py
chmod 600 info_local.py
nano info_local.py
python app.py
```

Open http://127.0.0.1:8000 (or the port configured in `info.py`).

### Windows PowerShell
```powershell
git clone -b deploy-multiplatform https://github.com/shiv9969/attendance-management.git
cd attendance-management
py -m venv .venv
.venv\Scripts\Activate.ps1
python -m pip install --upgrade pip
pip install -r requirements.txt
Copy-Item info.local.py.example info_local.py
notepad info_local.py
python app.py
```

## 1. Ubuntu VPS (recommended)

Connect to your VPS over SSH, then run:

```bash
sudo apt update
sudo apt install -y git
git clone -b deploy-multiplatform https://github.com/shiv9969/attendance-management.git
cd attendance-management
sudo bash deploy/vps-setup.sh
```

The setup installs Python, PostgreSQL driver and Gunicorn dependencies, and creates the private `info_local.py` file if it does not exist.

Edit the private configuration:
```bash
nano info_local.py
chmod 600 info_local.py
```

Set a strong secret key, PostgreSQL URL, initial admin email/password and SMTP credentials. Do not put real credentials in tracked `info.py`.

Test Gunicorn:
```bash
.venv/bin/gunicorn app:app --bind 127.0.0.1:8000 --workers 2 --threads 4 --timeout 120
```

In another SSH session:
```bash
curl http://127.0.0.1:8000/health
```

Stop the test with Ctrl+C.

### Run permanently with systemd

Create the service:
```bash
sudo nano /etc/systemd/system/attendx.service
```

Paste this and replace `YOUR_LINUX_USERNAME` with the account that owns the project:
```ini
[Unit]
Description=AttendX Flask Attendance App
After=network.target

[Service]
User=YOUR_LINUX_USERNAME
Group=YOUR_LINUX_USERNAME
WorkingDirectory=/home/YOUR_LINUX_USERNAME/attendance-management
ExecStart=/home/YOUR_LINUX_USERNAME/attendance-management/.venv/bin/gunicorn app:app --bind 127.0.0.1:8000 --workers 2 --threads 4 --timeout 120
Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target
```

Enable it:
```bash
sudo systemctl daemon-reload
sudo systemctl enable --now attendx
sudo systemctl status attendx
sudo journalctl -u attendx -f
```

### Nginx reverse proxy (IP or domain)

Install Nginx and allow SSH before enabling UFW:
```bash
sudo apt install -y nginx
sudo ufw allow OpenSSH
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
sudo ufw status
# Enable only after confirming SSH is allowed:
sudo ufw enable
```

Create the site:
```bash
sudo tee /etc/nginx/sites-available/attendx >/dev/null <<'EOF'
server {
    listen 80 default_server;
    listen [::]:80 default_server;
    server_name _;

    location / {
        proxy_pass http://127.0.0.1:8000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
EOF
sudo ln -sfn /etc/nginx/sites-available/attendx /etc/nginx/sites-enabled/attendx
sudo nginx -t
sudo systemctl enable --now nginx
sudo systemctl reload nginx
```

Open `http://YOUR_VPS_PUBLIC_IP`. This is HTTP only and is suitable for testing, not for real student data. For production, configure a domain and valid HTTPS certificate, then set `COOKIE_SECURE = True` in `info_local.py` and restart:
```bash
sudo systemctl restart attendx
```

Do not expose port 8000 publicly. Allow ports 80/443 in your VPS provider firewall. The VPS setup installs the PostgreSQL driver but does not create a PostgreSQL server; use a managed database or configure PostgreSQL separately.

## 2. Android Termux

```bash
pkg update -y && pkg upgrade -y
pkg install -y git python
git clone -b deploy-multiplatform https://github.com/shiv9969/attendance-management.git
cd attendance-management
bash deploy/termux-setup.sh
nano info_local.py
```

Edit the secret key and any required database/SMTP settings. Start:
```bash
source .venv/bin/activate
gunicorn app:app --bind 0.0.0.0:5000 --workers 1 --threads 4
```

Open http://127.0.0.1:5000. Termux is for testing/personal use; Android may stop background processes and it is not a reliable always-on public host.

## 3. Docker

Create the private config file before starting:
```bash
git clone -b deploy-multiplatform https://github.com/shiv9969/attendance-management.git
cd attendance-management
cp info.local.py.example info_local.py
chmod 600 info_local.py
nano info_local.py
docker compose up -d --build
docker compose ps
docker compose logs -f attendx
curl http://localhost:8000/health
```

The Compose file mounts `info_local.py` read-only and persists SQLite files in `instance/`. For production, configure PostgreSQL in `info_local.py`. Stop with `docker compose down`; do not delete `instance/` if it contains SQLite data.

## Other hosted platforms

Render, Railway and Koyeb Docker deployments must provide the private `info_local.py` file securely at the application root (or an equivalent mounted Python config file). Do not rely on dashboard environment variables for application settings: this branch reads its application configuration from Python files. Confirm the host's secret-file/mount support before deploying. Never commit private config to make a build work.

## Health check and troubleshooting

Health endpoint:
```bash
curl http://127.0.0.1:8000/health
```

VPS logs:
```bash
sudo systemctl status attendx
sudo journalctl -u attendx -n 100 --no-pager
sudo systemctl restart attendx
```

Common checks:
- **App does not start:** check logs, run commands from the repository root and verify dependencies.
- **Database connection error:** check the PostgreSQL URL, credentials, SSL mode, firewall and database availability in `info_local.py`.
- **Email OTP fails:** verify SMTP host, port, username, app password and sender in `info_local.py`.
- **Users disappear after redeploy:** use PostgreSQL or persistent storage for `instance/`; container filesystems may be ephemeral.
- **Login/session problems:** set `COOKIE_SECURE = True` only after HTTPS works.

Back up the database before updates. Test registration, login, attendance marking, QR sessions and CSV import/export in staging.

## Notifications and student phone numbers

- Forgot-password recovery uses a short-lived 6-digit OTP delivered by email; if SMS is enabled and a phone number is saved, the same OTP is also sent by Twilio SMS.
- Student signup verification can use email OTP and optional SMS OTP.
- Attendance confirmation and college/teacher account status notifications are sent by email; optional SMS delivery is available when enabled.
- SMS is OFF by default. In the private Python configuration, set `SMS_ENABLED = True` and provide `TWILIO_ACCOUNT_SID`, `TWILIO_AUTH_TOKEN` and `TWILIO_FROM_NUMBER` to enable it.
- Student phone-number collection is ON by default. Set `PHONE_NUMBER_ENABLED = False` to hide and stop collecting phone numbers. Existing saved numbers are retained in the database but are not shown in roster forms.
- Teachers can add new students directly to their own subjects. The student receives a unique code and is enrolled automatically after claiming the account.

## Existing features

- Student registration with college-issued unique codes and email OTP verification.
- Teacher registration with one-use invitation codes and college-admin approval.
- College dashboards, roster CSV upload/export, subject management and enrollment.
- QR-based attendance sessions, student attendance history and correction requests.
- Role-based access control, audit logs and attendance CSV export.
