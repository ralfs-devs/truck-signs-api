#!/usr/bin/env bash
set -e

echo "Waiting for postgres to connect ..."

# Wait for the database to be up and ready, if not ready, then sleep for 5 seconds
while ! python -c "import socket; socket.socket().connect(('db', 5432))" 2>/dev/null; do
  sleep 5
done

echo "PostgreSQL is active"

python manage.py migrate
echo "Postgresql migrations finished"

python manage.py collectstatic --noinput

if DJANGO_SETTINGS_MODULE=tsa_app.settings python -c "import os, sys; import django; django.setup(); from django.contrib.auth import get_user_model; sys.exit(0 if get_user_model().objects.filter(username=os.environ['DJANGO_ADMIN_USER']).exists() else 1)"; then
    echo "Superuser already exists — DJANGO_ADMIN_* changes in .env are ignored."
else
  DJANGO_SUPERUSER_USERNAME="${DJANGO_ADMIN_USER}" DJANGO_SUPERUSER_EMAIL="${DJANGO_ADMIN_EMAIL}" DJANGO_SUPERUSER_PASSWORD="${DJANGO_ADMIN_PASSWORD}" python manage.py createsuperuser --noinput
  echo "Superuser created"
fi

exec gunicorn tsa_app.wsgi:application --bind 0.0.0.0:8000
