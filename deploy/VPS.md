# Ubuntu VPS deployment

1. Clone the `deploy-multiplatform` branch and enter the project directory.
2. Run `sudo bash deploy/vps-setup.sh`.
3. Edit the private `info_local.py` file (created by the setup script). Set
   `SECRET_KEY`, PostgreSQL `DATABASE_URL`, `ADMIN_EMAIL`, `ADMIN_PASSWORD`
   and SMTP settings. This file is ignored by Git; do not commit it.
4. Start a smoke test:

   ```bash
   .venv/bin/gunicorn app:app --bind 127.0.0.1:8000 --workers 2 --threads 4 --timeout 120
   ```

5. Configure Nginx/Caddy to proxy to `127.0.0.1:8000`, enable HTTPS, then set
   `COOKIE_SECURE = True` in `info_local.py` and restart AttendX. Do not expose
   Gunicorn directly to the public internet.
6. Run systemd as a non-root user. Set `WorkingDirectory` to the repository,
   and `ExecStart` to `.venv/bin/gunicorn app:app --bind 127.0.0.1:8000
   --workers 2 --threads 4 --timeout 120`. No EnvironmentFile is needed.
7. Back up PostgreSQL regularly. If using SQLite, persist and back up `instance/`.

The tracked `info.py` contains safe defaults and loads optional server-only
settings from `info_local.py`. Never put production credentials in GitHub.
