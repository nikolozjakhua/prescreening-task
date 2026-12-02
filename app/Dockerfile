FROM python:3.12-slim

ENV PYTHONUNBUFFERED=1 PYTHONDONTWRITEBYTECODE=1
WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY main.py .

# Run as non-root
RUN useradd --system --no-create-home appuser
USER appuser

# Cloud Run provides $PORT (default 8080)
CMD exec gunicorn --bind :${PORT:-8080} --workers 1 --threads 4 --timeout 30 main:app
