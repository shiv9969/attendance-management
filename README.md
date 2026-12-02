# AttendX — Attendance Management System

AttendX is a Flask-based attendance management web application with student, teacher,
college-admin and system-admin workflows.

## Run locally

Python 3.10 or newer is recommended.

```bash
python -m venv .venv
# Linux / macOS / Termux:
source .venv/bin/activate
# Windows PowerShell:
# .venv\Scripts\Activate.ps1
pip install -r requirements.txt
python app.py
```

Open http://127.0.0.1:5000.

By default, local development uses SQLite at `instance/attendx.db`. The folder is
created automatically and should be kept persistent.

## Configuration

Copy `.env.example` to `.env` and set your own values. At minimum, set a strong
random `SECRET_KEY` before deployment. To use PostgreSQL, set `DATABASE_URL` and
install the optional PostgreSQL driver:

```bash
pip install -r requirements-postgres.txt
```

For student email OTP, configure `SMTP_HOST`, `SMTP_PORT`, `SMTP_USER`,
`SMTP_PASSWORD`, and `SMTP_FROM`. To create the initial system administrator,
set `ADMIN_EMAIL` and `ADMIN_PASSWORD` before the first startup.

Never commit `.env`, database URLs, SMTP app passwords, or real admin credentials.
The checked-in `info.py` contains only safe local defaults; environment variables
take priority.

## Deployment options

### Docker / Docker Compose

```bash
cp .env.example .env
# Edit .env and set SECRET_KEY, ADMIN_EMAIL, ADMIN_PASSWORD.
docker compose up --build -d
```

The Compose setup persists SQLite data in the local `instance/` directory. For a
multi-instance or production deployment, configure a managed PostgreSQL database
using `DATABASE_URL`.

### Ubuntu VPS

Clone the repository, enter its directory, then run:

```bash
bash deploy/vps-setup.sh
```

The script installs Python tooling, creates a virtual environment, installs the
PostgreSQL-capable dependencies, and prepares the app. See
[`deploy/VPS.md`](deploy/VPS.md) for the reverse-proxy and HTTPS steps.

### Android Termux

```bash
pkg update -y
pkg install -y python git
git clone https://github.com/shiv9969/attendance-management.git
cd attendance-management
bash deploy/termux-setup.sh
```

Termux uses SQLite by default. Keep the project directory and `instance/` folder
in persistent Termux storage; Android may stop background processes.

### Render

Use the included `render.yaml` blueprint. Set the secret values and connect a
PostgreSQL database before using the app with real users.

### Railway and other Docker hosts

Railway can deploy using the included `railway.json` and `Dockerfile`. Other
container hosts (including Koyeb and similar platforms) can use the same Dockerfile.
Configure `PORT`, `SECRET_KEY`, `DATABASE_URL`, and any SMTP/admin variables in
the hosting dashboard. Use persistent storage for SQLite or, preferably, PostgreSQL.

## Health check

The deployment health endpoint is `/health`.

## Existing features

- Student registration with college-issued unique codes and email OTP verification.
- Teacher registration with one-use invitation codes and college-admin approval.
- College dashboards, roster CSV upload/export, subject management and enrollment.
- QR-based attendance sessions, student attendance history and correction requests.
- Role-based access control, audit logs and attendance CSV export.

Take a database backup before deploying updates to an existing installation. Test
registration, login, attendance marking and CSV workflows in staging first.
