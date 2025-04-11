# devops-infra-tasks

# DevOps Infra Tasks

This repository contains Terraform configurations, application deployment manifests, Jenkins pipelines, and scripts related to DevOps automation.

---

##  Task 1: Terraform Infrastructure Setup

### Steps

```bash
cd terraform
terraform plan
terraform apply

##  Remaining tasks : 
.
├── devops-app-tasks
│   ├── app
│   │   ├── app.py
│   │   ├── Dockerfile
│   │   ├── requirements.txt
│   │   └── test_app.py
│   ├── jenkins
│   │   └── README.md
│   ├── Jenkinsfile
│   ├── kubernetes
│   │   ├── configmap.yaml
│   │   ├── deployment.yaml
│   │   ├── ingress.yaml
│   │   ├── namespace.yaml
│   │   ├── secret.yaml
│   │   └── service.yaml
│   ├── monitoring
│   │   ├── grafana-dashboard.json
│   │   ├── grafana-deployment.yaml
│   │   ├── grafana-ingress.yaml
│   │   ├── grafana-service.yaml
│   │   ├── namespace.yaml
│   │   ├── prometheus-configmap.yaml
│   │   ├── prometheus-deployment.yaml
│   │   ├── prometheus-rbac.yaml
│   │   └── prometheus-service.yaml
│   ├── README.md
│   └── scripts
│       ├── build-push.sh
│       ├── deploy-monitoring.sh
│       ├── deploy.sh
│       └── README.md
├── README.md
└── terraform
    ├── main.tf
    ├── modules
    │   ├── eks
    │   │   └── main.tf
    │   ├── s3
    │   │   └── main.tf
    │   ├── security
    │   │   └── main.tf
    │   └── vpc
    │       └── main.tf
    ├── outputs.tf
    ├── templates
    │   └── kubeconfig.tpl
    ├── terraform.tfvars
    └── variables.tf





