# End-to-End Kubernetes & Helm Microservice Architecture

A complete, modular cloud-native reference architecture demonstrating containerized microservice deployment, persistent storage, Kubernetes RBAC & NetworkPolicies, parameterized Helm charts with 1-click rollbacks, and multi-cloud Terraform blueprints.

---

## Business Motto & Real-World Use Case

> **"Self-healing, scalable, and repeatable microservice delivery—eliminating manual server configuration drift and enabling instant rollbacks when updates fail."**

### What Business Problem Does This Solve?
Traditional applications break easily when traffic spikes, containers crash, or engineers manually edit server settings across environments. This architecture solves those challenges by:
- **Ensuring Continuous Uptime:** Uses Kubernetes `Deployments` and `HorizontalPodAutoscalers` (HPA) to automatically restart crashed containers and scale replicas during traffic surges.
- **Simplifying Releases & Undos:** Packages raw Kubernetes manifests into a reusable **Helm** chart so teams can deploy updates or execute 1-click rollbacks (`helm rollback`) safely.
- **Separating Secrets & Infrastructure:** Keeps sensitive credentials out of code (`Secrets`), persists stateful data across restarts (`PV`/`PVC`), and defines cloud clusters repeatably via **Terraform**.

---

## Tech Stack & Main Functionality (Plain-English Reference)

- **Python & FastAPI (`app/`):** Lightweight microservice serving REST endpoints and reading dynamic runtime settings from environment variables.
- **Docker (`app/Dockerfile`):** Packages the application and runtime dependencies into a portable image (`k8s-demo-app:v1`) for consistent execution across local and cloud clusters.
- **Kubernetes Core Manifests (`k8s/`):**
  - **Namespace:** Isolates project workloads cleanly inside `web-app-ns`.
  - **ConfigMap & Secret:** Separates non-sensitive settings from sensitive credentials.
  - **PersistentVolume (PV) & PersistentVolumeClaim (PVC):** Provides durable storage so data survives Pod restarts.
  - **Deployment & HPA:** Maintains desired replica counts with self-healing and scales Pods automatically based on CPU load.
  - **Service & Ingress:** Exposes stable internal load balancing (`ClusterIP`) and external HTTP routing.
- **Helm Chart & Security (`helm/web-app/`):** Parameterizes all manifests into reusable templates with dynamic namespaces, **RBAC** (`ServiceAccount`, `Role`, `RoleBinding`), and **NetworkPolicy** ingress restrictions.
- **GitHub Actions (`.github/workflows/ci-cd.yml`):** Automatically builds the Docker image and validates Kubernetes YAML syntax on every push to `main`.
- **Terraform (`terraform/`):** Infrastructure-as-Code templates for provisioning AWS (VPC + EKS) and Azure (AKS) clusters.

---

## Complete Step-by-Step Execution Guide

### Step 1: Build the Docker Image
```bash
docker build -t k8s-demo-app:v1 ./app
```

### Step 2: Deploy Using Raw Kubernetes Manifests (Option A)
```bash
# 1. Apply resources in dependency order
kubectl apply -f k8s/namespace/
kubectl apply -f k8s/config/ -f k8s/secret/ -f k8s/storage/
kubectl apply -f k8s/deployment/ -f k8s/service/

# 2. Verify all running resources
kubectl get all,pvc -n web-app-ns

# 3. Test self-healing by deleting a Pod and watching Kubernetes recreate it
kubectl delete pod -l app=web-app -n web-app-ns --wait=false
kubectl get pods -n web-app-ns

# 4. Clean up raw manifest deployment before trying Helm
kubectl delete ns web-app-ns --ignore-not-found
```

### Step 3: Deploy, Scale & Roll Back Using Helm (Option B — Recommended)
```bash
# 1. Install Revision 1 (includes RBAC ServiceAccount, Role & NetworkPolicy)
helm upgrade --install my-app ./helm/web-app -n web-app-ns --create-namespace
kubectl get all,sa,role,networkpolicy -n web-app-ns

# 2. Open local tunnel to test the live endpoint
kubectl port-forward svc/my-app-service 8080:80 -n web-app-ns &
curl http://127.0.0.1:8080
pkill -f "kubectl port-forward" 2>/dev/null || true

# 3. Upgrade to Revision 2 (scale replicas to 3 on the fly)
helm upgrade my-app ./helm/web-app -n web-app-ns --set replicaCount=3
kubectl get pods -n web-app-ns

# 4. View release history & perform a 1-click rollback to Revision 1
helm history my-app -n web-app-ns
helm rollback my-app 1 -n web-app-ns
```

### Step 4: Validate Terraform Cloud Blueprints (Dry-Run)
```bash
terraform -chdir=terraform/azure-aks init -backend=false
terraform -chdir=terraform/azure-aks validate
```

### Step 5: Clean Up Local Cluster & Docker Cache
```bash
helm uninstall my-app -n web-app-ns --ignore-not-found
kubectl delete ns web-app-ns --ignore-not-found
kubectl delete pv app-pv --ignore-not-found
```
