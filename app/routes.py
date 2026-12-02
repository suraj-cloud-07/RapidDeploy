import os

from flask import Blueprint, jsonify

main = Blueprint("main", __name__)


@main.route("/")
def home():
    return jsonify({
        "message": "Welcome to RapidDeploy!",
        "status": "running",
        "project": "Automated CI/CD Pipeline"
    })


@main.route("/health")
def health():
    return jsonify({
        "status": "healthy"
    }), 200


@main.route("/api/info")
def info():
    return jsonify({
        "application": "RapidDeploy",
        "version": "1.0.0",
        "technology": "Python Flask",
        "environment": os.getenv("APP_ENV", "Development")
    })

