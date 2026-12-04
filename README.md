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

---

## Validation & Verification

### Helm Chart Linting
```bash
helm lint charts/microshop
```
**Expected Output:**
```text
==> Linting charts/microshop
[INFO] Chart.yaml: icon is recommended

1 chart(s) linted, 0 chart(s) failed
```

### Cluster & Health Verification
After deploying the chart and running `./init-vault.sh`, verify that all pods are running and passing readiness/liveness probes:
```bash
kubectl get pods -n microshop
curl -i [http://microshop.local/api/health](http://microshop.local/api/health)
```

![Cluster Verification](cluster-cluster-verification.png)

## Security & Architecture Notes (Demo Environment)
- **Vault Secrets:** `init-vault.sh` reads `JWT_SECRET`, `INTERNAL_TOKEN`, and `ADMIN_PASSWORD` from environment variables and falls back to **development-only defaults** if unset. In production, always supply strong secrets via environment variables.
- **Database Credentials & Persistence:** PostgreSQL uses default demo credentials (`app/app`)  in `values.yaml` and runs with ephemeral storage (without a `PersistentVolumeClaim`) for lightweight evaluation and rapid teardown.
- **Network Isolation:** Enforced via default-deny `NetworkPolicy` rules restricting ingress to PostgreSQL (`5432`) strictly to backend microservices (blocking direct access from `gateway`), while allowing `gateway` and backend services access to Redis (`6379`) for rate limiting and token revocation checks.
