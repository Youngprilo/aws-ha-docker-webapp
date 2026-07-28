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
