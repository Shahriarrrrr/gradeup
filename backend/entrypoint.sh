#!/bin/sh
set -e

# Wait for the database (no-op for SQLite, blocks for Postgres in compose).
python manage.py wait_for_db

# Apply schema and load demo data (seed is idempotent).
python manage.py migrate --noinput
python manage.py collectstatic --noinput
python manage.py seed

# Hand off to the process passed as CMD (gunicorn by default).
exec "$@"
