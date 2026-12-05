FROM python:3.12.16-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY . /app

WORKDIR /app/src

RUN chmod +x /app/entrypoint.sh

EXPOSE 8020

ENTRYPOINT ["/app/entrypoint.sh"]
