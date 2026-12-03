"""AttendX configuration.

Keep public defaults safe. Put deployment credentials in info.local.py on the
server; that file is ignored by Git. No .env file is required.
"""
import os

# Generate a private key with:
# python -c "import secrets; print(secrets.token_urlsafe(48))"
SECRET_KEY = "CHANGE-ME-generate-a-long-random-secret"

# Production PostgreSQL URL, or SQLite for local testing:
# postgresql+psycopg://USER:PASSWORD@HOST:5432/DATABASE?sslmode=require
DATABASE_URL = "sqlite:///instance/attendx.db"

# Initial system administrator (created/updated at application startup).
ADMIN_EMAIL = ""
ADMIN_PASSWORD = "CHANGE-ME-set-a-strong-admin-password"

# Set True only when HTTPS is enabled.
COOKIE_SECURE = False
FLASK_DEBUG = False
PORT = int(os.getenv("PORT", "8000"))

# SMTP email OTP settings.
SMTP_HOST = "smtp.gmail.com"
SMTP_PORT = 587
SMTP_USER = ""
SMTP_PASSWORD = ""
SMTP_FROM = SMTP_USER

# Optional private server-only overrides. This file is excluded from Git.
try:
    from info_local import *  # noqa: F401,F403
except ImportError:
    pass
