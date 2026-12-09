"""Минимален Flask API што служи како цел за secure CI/CD pipeline."""
import os

from flask import Flask, jsonify

app = Flask(__name__)


@app.get("/health")
def health():
    return jsonify(status="ok")


@app.get("/")
def index():
    return jsonify(
        service="secure-cicd-demo",
        version=os.environ.get("APP_VERSION", "dev"),
    )


if __name__ == "__main__":
    # Локален развој. Во контејнер се користи gunicorn (види Dockerfile).
    app.run(host="127.0.0.1", port=8000)
