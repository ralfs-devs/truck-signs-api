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

SUPERUSER_COUNT=$(python manage.py shell -c "from django.contrib.auth import get_user_model; print(get_user_model().objects.filter(username=\"${DJANGO_SUPERUSER_USERNAME}\").count())")
if [ "${SUPERUSER_COUNT}" = "0" ]; then
  python manage.py createsuperuser --noinput
  echo "Superuser created"
else
  echo "Superuser already exists"
fi

exec gunicorn tsa_app.wsgi:application --bind 0.0.0.0:8000
