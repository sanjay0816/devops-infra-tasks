# Monitoring Setup Instructions

This directory contains all the necessary files to set up monitoring for our application using Prometheus and Grafana.

## Components

1. **Prometheus**: Collects and stores metrics from our application
2. **Grafana**: Visualizes metrics with dashboards

## Custom Metrics Exposed

Our application exposes the following custom metrics:

1. **Request Latency**: Measures how long requests take to process
2. **HTTP Error Count**: Tracks the number of HTTP errors by response code
3. **Memory Usage**: Tracks simulated memory usage by endpoint

## Deployment

### Prerequisites

- Running EKS cluster
- `kubectl` configured to access your cluster
- Application deployed with Prometheus annotations

### Deployment Steps

1. Deploy the monitoring stack:
   ```bash
   cd scripts
   ./deploy-monitoring.sh

Configure Grafana data source:

Login to Grafana (default creds: admin/admin)
Go to Configuration > Data Sources > Add data source
Select Prometheus
Set URL to http://prometheus-service.monitoring.svc.cluster.local:9090
Click "Save & Test"


Import the dashboard:

In Grafana, go to Dashboards > Import
Click "Upload JSON file" and select grafana-dashboard.json
Select the Prometheus data source
Click "Import"



Testing Metrics
To generate some metrics for testing:

Normal requests:
bashCopycurl http://<app-url>/
curl http://<app-url>/health
curl http://<app-url>/secret

Error metrics:
bashCopycurl http://<app-url>/error/404
curl http://<app-url>/error/500

Latency metrics:
bashCopycurl http://<app-url>/latency/0.5
curl http://<app-url>/latency/2


Accessing Dashboards

Prometheus: Access via port-forward or ingress at /prometheus
Grafana: Access via port-forward or ingress at /grafana

Alerts
To set up alerting:

In Grafana, go to Alerting > Alert Rules
Create a new alert rule:

For example, alert when average request latency exceeds 2 seconds
Or when error count increases suddenly



Troubleshooting
If metrics aren't showing up:

Check if pods have the correct annotations:
bashCopykubectl get pods -n demo-app -o yaml | grep -A 3 annotations

Verify Prometheus can reach your app:
bashCopykubectl port-forward svc/prometheus-service 9090:9090 -n monitoring
Then open http://localhost:9090/targets in your browser
Check Prometheus logs:
bashCopykubectl logs -l app=prometheus -n monitoring
