# Ubuntu VPS deployment

1. Clone the repository and enter its directory.
2. Run `sudo bash deploy/vps-setup.sh`.
3. Edit `.env`. Set a long random `SECRET_KEY`, a PostgreSQL `DATABASE_URL`,
   and unique `ADMIN_EMAIL` / `ADMIN_PASSWORD` values. Configure SMTP if email OTP
   is required. Restrict permissions: `chmod 600 .env`.
4. Start the app behind a reverse proxy. For a quick local smoke test:

   ```bash
   set -a && source .env && set +a
   .venv/bin/gunicorn app:app --bind 127.0.0.1:8000 --workers 2 --threads 4 --timeout 120
   ```

5. Configure Nginx or Caddy to proxy to `127.0.0.1:8000`, enable HTTPS, then set
   `COOKIE_SECURE=1` and restart the app. Do not expose the Gunicorn port directly
   to the public internet.
6. Back up the PostgreSQL database regularly. If using SQLite instead, persist and
   back up the `instance/` directory.

A production systemd service should run as a non-root user, use the repository
directory as its working directory, load `.env` with `EnvironmentFile`, and start
Gunicorn from `.venv/bin/gunicorn`. Keep the database and secret values out of Git.
