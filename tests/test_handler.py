import json
from unittest.mock import MagicMock

from src.handler import lambda_handler


def test_lambda_handler_returns_200():
    event = {"requestContext": {"http": {"method": "GET", "path": "/"}}}
    context = MagicMock()

    response = lambda_handler(event, context)

    assert response["statusCode"] == 200
    assert response["headers"]["Content-Type"] == "application/json"


def test_lambda_handler_returns_hello_world():
    event = {"requestContext": {"http": {"method": "GET", "path": "/"}}}
    context = MagicMock()

    response = lambda_handler(event, context)
    body = json.loads(response["body"])

    assert body["message"] == "Hello, World!"
    assert "timestamp" in body
