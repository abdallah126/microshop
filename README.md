# Microshop Microservices on Kubernetes (Helm & HashiCorp Vault)

Production-style deployment of the **Microshop** microservices architecture on Kubernetes using **Helm**, **HashiCorp Vault**, **Calico Network Policies**, and **NGINX Ingress**.

## Architecture Overview

- **Services:** `gateway`, `user-service`, `product-service`, `order-service`, `notification-service` (Node.js)
- **Databases:** PostgreSQL 16 (with automated multi-database initialization) & Redis 7
- **Secrets Management:** HashiCorp Vault Agent Injector (dynamic injection via `/vault/secrets/config`)
- **Security:** Zero-Trust Calico `NetworkPolicy` rules (`default-deny-all` with least-privilege ingress rules)
- **Resource Governance & Scaling:** Namespace `ResourceQuota`, `LimitRange`, and `HorizontalPodAutoscaler` (HPA) on the Gateway
- **Packaging:** Umbrella Helm Chart under `charts/microshop`

## Project Structure

    .
    ├── charts/
    │   └── microshop/
    │       ├── Chart.yaml
    │       ├── values.yaml
    │       └── templates/
    │           ├── backend-services.yaml
    │           ├── config.yaml
    │           ├── databases.yaml
    │           ├── gateway-ingress.yaml
    │           └── security-scaling.yaml
    ├── k8s/
    ├── init-vault.sh
    └── README.md

## Quick Start Deployment

1. **Initialize Vault policies, Kubernetes auth, and secrets:**

       ./init-vault.sh

2. **Deploy the application via Helm:**

       helm install microshop ./charts/microshop -n microshop --create-namespace

3. **Verify deployment and health endpoint:**

       kubectl get pods -n microshop
       curl -s http://microshop.local/api/health
