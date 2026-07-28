#!/bin/bash

set -euxo pipefail

dnf update -y
dnf install -y docker

systemctl enable docker
systemctl start docker

mkdir -p /opt/portfolio-app
cd /opt/portfolio-app

cat > requirements.txt <<'APP_REQUIREMENTS'
Flask==3.1.1
gunicorn==23.0.0
APP_REQUIREMENTS

cat > app.py <<'APP_PYTHON'
import os
import socket

from flask import Flask, jsonify

app = Flask(__name__)


@app.route("/")
def home():
    hostname = socket.gethostname()

    return f"""
    <!DOCTYPE html>
    <html lang="en">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>AWS Highly Available Web Application</title>
    </head>
    <body>
        <h1>AWS Highly Available Docker Web Application</h1>
        <p>The application is running successfully.</p>
        <p><strong>Handled by server:</strong> {hostname}</p>
        <p><strong>Environment:</strong> {os.getenv("APP_ENV", "development")}</p>
    </body>
    </html>
    """


@app.route("/health")
def health():
    return jsonify(
        status="healthy",
        hostname=socket.gethostname()
    ), 200
APP_PYTHON

cat > Dockerfile <<'APP_DOCKERFILE'
FROM python:3.13-slim

WORKDIR /app

COPY requirements.txt .

RUN pip install --no-cache-dir -r requirements.txt

COPY app.py .

ENV APP_ENV=production

EXPOSE 8000

CMD ["gunicorn", "--bind", "0.0.0.0:8000", "--workers", "2", "app:app"]
APP_DOCKERFILE

docker build -t portfolio-ha-webapp:v1 .

docker rm -f portfolio-ha-webapp || true

docker run -d \
  --name portfolio-ha-webapp \
  --restart unless-stopped \
  -p 80:8000 \
  portfolio-ha-webapp:v1
