FROM python:3.12.16-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

RUN useradd --create-home --uid 1000 appuser

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY . /app

RUN chown -R appuser:appuser /app && chmod +x /app/entrypoint.sh && mkdir -p /app/src/mediafiles \
&& chown appuser:appuser /app/src/mediafiles

WORKDIR /app/src

USER appuser

EXPOSE 8020

ENTRYPOINT ["/app/entrypoint.sh"]
