# AttendX — Attendance Management System

AttendX is a Flask-based attendance management web application with student, teacher, college-admin and system-admin workflows.

> **Deployment branch:** these deployment files are currently on `deploy-multiplatform`. Until the pull request is merged, clone that branch using the commands below. The `main` branch has not been changed.

## Contents

- [Requirements and configuration](#requirements-and-configuration)
- [Run locally](#run-locally)
- [Ubuntu VPS deployment](#1-ubuntu-vps)
- [Android Termux deployment](#2-android-termux)
- [Docker deployment](#3-docker)
- [Render deployment](#4-render)
- [Railway deployment](#5-railway)
- [Koyeb / other Docker hosts](#6-koyeb--other-docker-hosts)
- [Health check and troubleshooting](#health-check-and-troubleshooting)

## Requirements and configuration

- Python 3.10+ (Docker image uses Python 3.12).
- SQLite works for a single local instance. Use PostgreSQL for a public/production deployment, especially if running more than one app instance.
- A strong, private `SECRET_KEY`.
- Optional SMTP credentials for email OTP.
- Optional `ADMIN_EMAIL` and `ADMIN_PASSWORD` for first-run system administrator setup.

Generate a secret key:

```bash
python -c "import secrets; print(secrets.token_urlsafe(48))"
```

Copy `.env.example` to `.env` and edit the values:

```bash
cp .env.example .env
nano .env
```

Set at least `SECRET_KEY`, `ADMIN_EMAIL`, and `ADMIN_PASSWORD`. For PostgreSQL, set `DATABASE_URL` to your provider's connection string, for example:

```text
DATABASE_URL=postgresql://USERNAME:PASSWORD@HOST:5432/DATABASE?sslmode=require
```

Use the exact connection URL supplied by your database provider. Do not commit `.env`, passwords, database URLs, SMTP app passwords, or real secrets to GitHub. Set `COOKIE_SECURE=1` only after HTTPS is enabled.

## Run locally

### Linux / macOS

```bash
git clone -b deploy-multiplatform https://github.com/shiv9969/attendance-management.git
cd attendance-management
python3 -m venv .venv
source .venv/bin/activate
pip install --upgrade pip
pip install -r requirements.txt
cp .env.example .env
# Edit .env and set SECRET_KEY before using real accounts.
python app.py
```

Open http://127.0.0.1:5000.

### Windows PowerShell

```powershell
git clone -b deploy-multiplatform https://github.com/shiv9969/attendance-management.git
cd attendance-management
py -m venv .venv
.venv\Scripts\Activate.ps1
python -m pip install --upgrade pip
pip install -r requirements.txt
Copy-Item .env.example .env
# Edit .env, then:
python app.py
```

## 1. Ubuntu VPS

These commands are for a fresh Ubuntu VPS. Connect over SSH first.

### Step 1 — Install Git and clone

```bash
sudo apt update
sudo apt install -y git
git clone -b deploy-multiplatform https://github.com/shiv9969/attendance-management.git
cd attendance-management
```

### Step 2 — Install application dependencies

```bash
sudo bash deploy/vps-setup.sh
```

### Step 3 — Configure environment

```bash
nano .env
```

Set a strong `SECRET_KEY`, your PostgreSQL `DATABASE_URL`, `ADMIN_EMAIL`, and `ADMIN_PASSWORD`. Add SMTP settings if email OTP is required. Then lock down the file:

```bash
chmod 600 .env
```

The VPS setup installs the PostgreSQL Python driver, but it does **not** create a PostgreSQL server or database. Use a managed PostgreSQL service or install/configure PostgreSQL separately and put its connection URL in `.env`.

### Step 4 — Test the app

```bash
cd ~/attendance-management
set -a
source .env
set +a
.venv/bin/gunicorn app:app --bind 127.0.0.1:8000 --workers 2 --threads 4 --timeout 120
```

From another SSH session, check:

```bash
curl http://127.0.0.1:8000/health
```

Stop the foreground test with `Ctrl+C` after checking it.

### Step 5 — Run with systemd

Create a service file:

```bash
sudo nano /etc/systemd/system/attendx.service
```

Paste this unit and replace `YOUR_LINUX_USERNAME` with the Linux account that owns the cloned project:

```ini
[Unit]
Description=AttendX Flask Attendance App
After=network.target

[Service]
User=YOUR_LINUX_USERNAME
Group=YOUR_LINUX_USERNAME
WorkingDirectory=/home/YOUR_LINUX_USERNAME/attendance-management
EnvironmentFile=/home/YOUR_LINUX_USERNAME/attendance-management/.env
ExecStart=/home/YOUR_LINUX_USERNAME/attendance-management/.venv/bin/gunicorn app:app --bind 127.0.0.1:8000 --workers 2 --threads 4 --timeout 120
Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target
```

Enable and start it:

```bash
sudo systemctl daemon-reload
sudo systemctl enable --now attendx
sudo systemctl status attendx
sudo journalctl -u attendx -f
```

### Step 6 — Access using the VPS public IP (no domain required)

You can use the VPS public IP directly; you do **not** need to buy a domain. This basic setup serves the app over HTTP on port 80, while Gunicorn stays private on `127.0.0.1:8000`.

Install Nginx:

```bash
sudo apt update
sudo apt install -y nginx
```

Allow SSH and web traffic in UFW. **Make sure the SSH rule is in place before enabling the firewall**, so you do not lock yourself out. Also allow TCP ports 80 and 443 in your VPS provider's cloud firewall/security-group panel:

```bash
sudo ufw allow OpenSSH
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
sudo ufw status
# Enable only after confirming your SSH port is allowed:
sudo ufw enable
```

Create an Nginx site that accepts requests sent to the VPS IP:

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

If another website is already using Nginx's default port-80 site, do not overwrite or disable it blindly; merge this server configuration into your existing Nginx setup instead.

Make sure the AttendX systemd service is running, then open this address in your browser:

```text
http://YOUR_VPS_PUBLIC_IP
```

Replace `YOUR_VPS_PUBLIC_IP` with the public IPv4 address shown in your VPS provider dashboard. You do not need to add `:8000` because Nginx receives traffic on port 80 and forwards it internally.

**Important security note:** IP-only access in this setup is plain HTTP. Login details, session cookies, and other traffic are not encrypted in transit. Keep `COOKIE_SECURE=0` for this HTTP-only setup; setting it to `1` without HTTPS can prevent the browser from sending the session cookie. Use IP-only HTTP for testing or a trusted private network, not for real public use with real student data. For production, point a domain's DNS A record to the same VPS IP, configure Nginx/Caddy for that domain, enable HTTPS with a valid certificate, then set `COOKIE_SECURE=1` and restart AttendX:

```bash
sudo systemctl restart attendx
```

Do not expose the Gunicorn port directly to the public internet. Back up PostgreSQL regularly (or back up `instance/` if using SQLite).

## 2. Android Termux

Install Termux from a trusted source, open it, then run:

```bash
pkg update -y && pkg upgrade -y
pkg install -y git python
git clone -b deploy-multiplatform https://github.com/shiv9969/attendance-management.git
cd attendance-management
bash deploy/termux-setup.sh
```

Edit configuration:

```bash
nano .env
```

Set a private `SECRET_KEY`. Start the server:

```bash
source .venv/bin/activate
set -a
source .env
set +a
gunicorn app:app --bind 0.0.0.0:5000 --workers 1 --threads 4
```

Open http://127.0.0.1:5000 on the phone. To access it from another device on the same Wi-Fi, use the phone's local IP and port 5000. Termux is best for testing or personal use: Android may stop background processes, and it is not a reliable always-on public server. Keep the project and `instance/` folder in Termux's persistent home directory.

## 3. Docker

Install Docker Engine and the Docker Compose plugin, then clone the deployment branch:

```bash
git clone -b deploy-multiplatform https://github.com/shiv9969/attendance-management.git
cd attendance-management
cp .env.example .env
nano .env
```

Set a strong `SECRET_KEY` and admin credentials in `.env`. For a public deployment, configure a PostgreSQL `DATABASE_URL`. Build and start:

```bash
docker compose up -d --build
docker compose ps
docker compose logs -f attendx
```

Check the health endpoint:

```bash
curl http://localhost:8000/health
```

Stop the service:

```bash
docker compose down
```

The Compose file maps the host `instance/` directory for persistent SQLite data. Do not delete that directory if you need the local database. For PostgreSQL, keep the database outside the container and use its persistent connection URL.

## 4. Render

The repository includes `render.yaml` as a Blueprint.

1. Push or keep the `deploy-multiplatform` branch in your GitHub repository.
2. Sign in to Render and choose **New → Blueprint**.
3. Connect `shiv9969/attendance-management` and select branch `deploy-multiplatform`.
4. Review the service created from `render.yaml`. The current blueprint uses a paid `starter` web service plan; check Render's current pricing before creating it.
5. Create or attach a PostgreSQL database. Copy its **internal** connection URL into the web service's `DATABASE_URL` environment variable (use the external URL only if required by your network setup).
6. Set `ADMIN_EMAIL` and `ADMIN_PASSWORD`. Add `SMTP_USER`, `SMTP_PASSWORD`, and `SMTP_FROM` if email OTP is needed.
7. Deploy and wait for the health check at `/health` to pass.
8. Open the generated Render URL and test login and attendance flows.

For later updates, push commits to the connected branch; Render can automatically redeploy. Never paste secrets into source files or commit them to Git.

## 5. Railway

The repository includes `railway.json` and a Dockerfile.

### Option A — Railway dashboard

1. Sign in to Railway and select **New Project → Deploy from GitHub repo**.
2. Choose `shiv9969/attendance-management` and branch `deploy-multiplatform`.
3. Railway should detect the Dockerfile. If asked, select Dockerfile as the builder.
4. Add a PostgreSQL database from the Railway project canvas.
5. In the AttendX service variables, set `DATABASE_URL` to the PostgreSQL service's connection variable/reference. Also set `SECRET_KEY`, `ADMIN_EMAIL`, and `ADMIN_PASSWORD`.
6. Add SMTP variables if email OTP is required.
7. Deploy. In service settings, generate a public domain.
8. Confirm the service health check path is `/health`, then open the generated domain.

### Option B — Railway CLI

Install the Railway CLI using the current instructions at https://docs.railway.com/guides/cli, then:

```bash
railway login
git clone -b deploy-multiplatform https://github.com/shiv9969/attendance-management.git
cd attendance-management
railway init
railway up
```

Link the project/service when prompted. Set variables in the Railway dashboard (recommended for secrets), then redeploy if needed. Generate a public domain from the service's **Settings → Networking** page.

## 6. Koyeb / other Docker hosts

The project can run on Docker-compatible hosts using the included `Dockerfile`. The steps below apply to Koyeb and similar container platforms; dashboard labels may differ.

1. Push the `deploy-multiplatform` branch to GitHub.
2. Create a new web service/app from the GitHub repository.
3. Select branch `deploy-multiplatform` and choose **Dockerfile** as the build method. Set the Dockerfile path to `Dockerfile` and the build context to the repository root.
4. Configure the service to listen on the platform-provided port. The Dockerfile reads the `PORT` environment variable and defaults to `8000`.
5. Add environment variables: `SECRET_KEY`, `DATABASE_URL`, `ADMIN_EMAIL`, `ADMIN_PASSWORD`, and optional SMTP settings. Use PostgreSQL for persistent production data.
6. Set the health check path to `/health` (HTTP).
7. Deploy and open the platform-provided public URL.

If the host provides a persistent disk and you intentionally use SQLite, mount it at `/app/instance`. Otherwise use PostgreSQL; container filesystems may be replaced during redeploys. Do not assume a free plan or persistent storage is available—check the provider's current plan limits.

## Health check and troubleshooting

Health endpoint:

```bash
curl https://YOUR-DOMAIN/health
```

Useful Docker commands:

```bash
docker compose ps
docker compose logs -f attendx
docker compose restart attendx
```

Useful VPS commands:

```bash
sudo systemctl status attendx
sudo journalctl -u attendx -n 100 --no-pager
sudo systemctl restart attendx
```

Common checks:

- **Application does not start:** inspect the logs; confirm dependencies installed and the start command is run from the repository root.
- **Database connection error:** verify `DATABASE_URL`, database access rules, SSL requirements, and that the PostgreSQL server is running.
- **Health check fails:** confirm the platform's port is passed as `PORT` and the health path is exactly `/health`.
- **Email OTP does not arrive:** verify SMTP host, port, username, app password, sender address, and provider restrictions.
- **Users disappear after redeploy:** do not rely on an ephemeral container filesystem for SQLite. Attach persistent storage at `/app/instance` or migrate to PostgreSQL.
- **Secure-cookie/login issues:** use HTTPS and set `COOKIE_SECURE=1` only after HTTPS is configured.

Before deploying an update to an existing installation, take a database backup. Test registration, login, attendance marking, QR sessions, and CSV import/export in staging first.

## Existing features

- Student registration with college-issued unique codes and email OTP verification.
- Teacher registration with one-use invitation codes and college-admin approval.
- College dashboards, roster CSV upload/export, subject management and enrollment.
- QR-based attendance sessions, student attendance history and correction requests.
- Role-based access control, audit logs and attendance CSV export.
