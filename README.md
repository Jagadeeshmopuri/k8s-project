# End-to-End Kubernetes Microservice Architecture

A practical, production-structured Kubernetes project featuring a containerized Python FastAPI service, modular Kubernetes manifests, Terraform IaC modules (VPC + EKS), and GitHub Actions CI/CD automation.

## Project Structure

- `app/` — FastAPI microservice (`src/main/app.py`), dependencies, and multi-stage `Dockerfile`
- `k8s/` — Modular manifests (`namespace`, `config`, `secret`, `pv`, `pvc`, `deployment`, `service`, `ingress`, `hpa`)
- `terraform/` — Reusable Terraform modules for AWS VPC and EKS provisioning
- `scripts/` — One-command deployment (`deploy.sh`) and teardown (`cleanup.sh`) scripts
- `.github/workflows/` — Automated Docker build, push, and Kubernetes rollout pipeline

## Quick Start (Local Kubernetes)

1. Build the container image:
   ```bash
   docker build -t k8s-demo-app:v1 ./app
   ```
2. Deploy all Kubernetes resources in dependency order:
   ```bash
   ./scripts/deploy.sh
   ```
3. Verify running resources:
   ```bash
   kubectl get all,cm,secret,pvc -n web-app-ns
   ```
4. Forward local port `8080` to test the API:
   ```bash
   kubectl port-forward svc/web-app-service 8080:80 -n web-app-ns
   ```

## Helm Deployment (Recommended)

- `helm/web-app/` — Reusable Helm chart with RBAC (`ServiceAccount`, `Role`) and `NetworkPolicy`

1. Install or upgrade the release:
   ```bash
   helm upgrade --install my-app ./helm/web-app -n web-app-ns --create-namespace
   ```
2. Roll back to a previous revision:
   ```bash
   helm rollback my-app 1 -n web-app-ns
   ```
3. Uninstall the release:
   ```bash
   helm uninstall my-app -n web-app-ns && kubectl delete ns web-app-ns
   ```
