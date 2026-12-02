"""Central configuration for AttendX. Edit this file for local testing.

For hosted deployments, environment variables override these defaults so secrets
can be configured on the server instead of committed to source control.
"""
import os


def _env_bool(name: str, default: bool) -> bool:
    value = os.getenv(name)
    if value is None:
        return default
    return value.strip().lower() in {"1", "true", "yes", "on"}


# Generate a long random value before deploying. Keep this value private.
SECRET_KEY = os.getenv("SECRET_KEY", "shiv")

# Local testing uses SQLite. For hosting, set DATABASE_URL to your PostgreSQL URL.
# SQLite is stored in the project's instance/attendx.db file.
DATABASE_URL = os.getenv("DATABASE_URL", "postgresql://neondb_owner:npg_zpfEPnlk5N2y@ep-nameless-sunset-azpqdzr2-pooler.c-3.ap-southeast-1.aws.neon.tech/neondb?sslmode=require&channel_binding=require")

# Optional initial admin account. Set both fields to create the admin on first run.
# Keep the real password private; configure it on the server, not in Git.
ADMIN_EMAIL = os.getenv("ADMIN_EMAIL", "shivamnavinmishra5678@gmail.com")
ADMIN_PASSWORD = os.getenv("ADMIN_PASSWORD", "shiv")

# Set True when deployed behind HTTPS; keep False for localhost or plain HTTP IP access.
COOKIE_SECURE = _env_bool("COOKIE_SECURE", False)

# Development only: keep False unless debugging locally.
FLASK_DEBUG = _env_bool("FLASK_DEBUG", False)

# Hosting providers commonly supply PORT automatically.
PORT = int(os.getenv("PORT", "5000"))

# SMTP is required for student email OTP. Configure these values for real delivery.
SMTP_HOST = os.getenv("SMTP_HOST", "smtp.gmail.com")
SMTP_PORT = int(os.getenv("SMTP_PORT", "587"))
SMTP_USER = os.getenv("SMTP_USER", "shivamnavinmishra5678@gmail.com")
SMTP_PASSWORD = os.getenv("SMTP_PASSWORD", "roft ppgu fdfi vkqj")
SMTP_FROM = os.getenv("SMTP_FROM", SMTP_USER)
