from flask import Flask, jsonify, request
import os
import time
from prometheus_flask_exporter import PrometheusMetrics

app = Flask(__name__)
metrics = PrometheusMetrics(app)

# Static information as metric
metrics.info('app_info', 'Application info', version='1.0.0')

# Get configuration from environment variables
APP_NAME = os.environ.get('APP_NAME', 'DevOps Demo App')
APP_ENV = os.environ.get('APP_ENV', 'dev')
SECRET_MESSAGE = os.environ.get('SECRET_MESSAGE', 'Default secret message')

# Custom metrics
request_latency = metrics.histogram(
    'request_latency_seconds', 'Request latency in seconds',
    buckets=[0.1, 0.5, 1.0, 2.0, 5.0]
)

error_counter = metrics.counter(
    'http_errors_total', 'Total HTTP Errors',
    labels={'code': lambda: request.view_args.get('code', 500)}
)

memory_usage = metrics.gauge(
    'memory_usage', 'Memory usage in MB',
    labels={'route': lambda: request.path}
)

@app.route('/')
@request_latency
def index():
    memory_usage.labels(route='/').set(50)  # Simulated memory usage
    return jsonify({
        'status': 'healthy',
        'app': APP_NAME,
        'environment': APP_ENV
    })

@app.route('/health')
@request_latency
def health():
    memory_usage.labels(route='/health').set(10)  # Simulated memory usage
    return jsonify({
        'status': 'OK'
    })

@app.route('/secret')
@request_latency
def secret():
    memory_usage.labels(route='/secret').set(15)  # Simulated memory usage
    return jsonify({
        'secret_message': SECRET_MESSAGE
    })

@app.route('/error/<int:code>')
@error_counter
def error(code):
    memory_usage.labels(route='/error').set(100)  # Simulated high memory usage
    return jsonify({'error': f'Simulated error with code {code}'}), code

@app.route('/latency/<float:seconds>')
@request_latency
def latency(seconds):
    # Simulate latency
    time.sleep(seconds)
    memory_usage.labels(route='/latency').set(30 + seconds * 10)  # Simulated memory usage
    return jsonify({'latency': f'Simulated latency of {seconds} seconds'})

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=8080)
