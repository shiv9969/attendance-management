"""AttendX configuration.

Environment variables override these safe local defaults. Never commit production
secrets, database URLs, or SMTP credentials to Git.
"""
import os

SECRET_KEY = os.getenv("SECRET_KEY", "CHANGE-ME-local-development-only")
DATABASE_URL = os.getenv("DATABASE_URL", "sqlite:///instance/attendx.db")

ADMIN_EMAIL = os.getenv("ADMIN_EMAIL", "")
ADMIN_PASSWORD = os.getenv("ADMIN_PASSWORD", "")

COOKIE_SECURE = os.getenv("COOKIE_SECURE", "0").strip().lower() in {"1", "true", "yes", "on"}
FLASK_DEBUG = os.getenv("FLASK_DEBUG", "0").strip().lower() in {"1", "true", "yes", "on"}
PORT = int(os.getenv("PORT", "5000"))

SMTP_HOST = os.getenv("SMTP_HOST", "")
SMTP_PORT = int(os.getenv("SMTP_PORT", "587"))
SMTP_USER = os.getenv("SMTP_USER", "")
SMTP_PASSWORD = os.getenv("SMTP_PASSWORD", "")
SMTP_FROM = os.getenv("SMTP_FROM", SMTP_USER)
