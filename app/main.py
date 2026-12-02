"""Minimal API exposing GET /health.

db and secret are real, per-request checks:
  - secret: "ok" only if this request read the secrets from Secret Manager
  - db:     "ok" only if this request ran a query against Cloud SQL
"""
import logging
import os

import psycopg2
from flask import Flask, jsonify
from google.cloud import secretmanager

app = Flask(__name__)
log = logging.getLogger("health")

PROJECT_ID = os.environ["PROJECT_ID"]
REGION = os.environ["REGION"]
CANDIDATE = os.environ["CANDIDATE"]
COMMIT_SHA = os.environ.get("COMMIT_SHA", "unknown")
DB_HOST = os.environ["DB_HOST"]  # private IP of Cloud SQL
DB_NAME = os.environ.get("DB_NAME", "app")
DB_USER = os.environ.get("DB_USER", "app")
DB_PASSWORD_SECRET = os.environ.get("DB_PASSWORD_SECRET", "db-password")
API_TOKEN_SECRET = os.environ.get("API_TOKEN_SECRET", "third-party-api-token")


def read_secret(client, name):
    path = f"projects/{PROJECT_ID}/secrets/{name}/versions/latest"
    return client.access_secret_version(request={"name": path}).payload.data.decode()


@app.get("/health")
def health():
    result = {
        "candidate": CANDIDATE,
        "commit": COMMIT_SHA,
        "region": REGION,
        "db": "error",
        "secret": "error",
    }

    # Uses the service's own identity (Cloud Run service account via ADC).
    password = None
    try:
        client = secretmanager.SecretManagerServiceClient()
        password = read_secret(client, DB_PASSWORD_SECRET)
        read_secret(client, API_TOKEN_SECRET)  # proves access; value is not used or logged
        result["secret"] = "ok"
    except Exception:
        log.exception("secret check failed")

    if password is not None:
        try:
            conn = psycopg2.connect(
                host=DB_HOST,
                dbname=DB_NAME,
                user=DB_USER,
                password=password,
                sslmode="require",
                connect_timeout=5,
            )
            try:
                with conn.cursor() as cur:
                    cur.execute("SELECT 1")
                    cur.fetchone()
                result["db"] = "ok"
            finally:
                conn.close()
        except Exception:
            log.exception("db check failed")

    status = 200 if result["db"] == "ok" and result["secret"] == "ok" else 503
    return jsonify(result), status
