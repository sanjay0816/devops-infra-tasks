import pytest
import os
from app import app as flask_app

@pytest.fixture
def app():
    return flask_app

@pytest.fixture
def client(app):
    return app.test_client()

def test_index(client):
    response = client.get('/')
    assert response.status_code == 200
    data = response.get_json()
    assert 'status' in data
    assert 'app' in data
    assert 'environment' in data

def test_health(client):
    response = client.get('/health')
    assert response.status_code == 200
    data = response.get_json()
    assert data['status'] == 'OK'

def test_secret(client):
    # Test with default secret message
    response = client.get('/secret')
    assert response.status_code == 200
    data = response.get_json()
    assert 'secret_message' in data

def test_environment_variables(client):
    # Test with custom environment variables
    os.environ['APP_NAME'] = 'Test App'
    os.environ['APP_ENV'] = 'testing'
    
    response = client.get('/')
    assert response.status_code == 200
    data = response.get_json()
    assert data['app'] == 'Test App'
    assert data['environment'] == 'testing'
    
    # Reset environment variables
    os.environ.pop('APP_NAME', None)
    os.environ.pop('APP_ENV', None)
