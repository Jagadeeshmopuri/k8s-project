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

### 1. Application & Containerization (`app/`)
- **Python & FastAPI:** Lightweight microservice serving REST endpoints and reading dynamic runtime settings from environment variables.
- **Docker:** Packages the application and runtime dependencies into a portable image (`k8s-demo-app:v1`) for consistent execution across local and cloud clusters.

### 2. Core Kubernetes Building Blocks (`k8s/`)
- **Namespace:** Isolates project workloads cleanly inside `web-app-ns`.
- **ConfigMap & Secret:** Separates non-sensitive application configuration from encrypted/opaque credentials.
- **PersistentVolume (PV) & PersistentVolumeClaim (PVC):** Provides durable storage so application data survives Pod restarts.
- **Deployment & HorizontalPodAutoscaler (HPA):** Maintains desired replica counts with self-healing and scales Pods automatically based on CPU utilization.
- **Service & Ingress:** Exposes stable internal load balancing (`ClusterIP`) and external HTTP path routing.

### 3. Helm Packaging & Security Hardening (`helm/web-app/`)
- **Helm Chart (`Chart.yaml`, `values.yaml`, `templates/`):** Parameterizes all Kubernetes manifests for dynamic namespace deployments, live scaling, and versioned rollbacks.
- **RBAC (`ServiceAccount`, `Role`, `RoleBinding`):** Enforces least-privilege access so Pods only hold permissions strictly required to run.
- **NetworkPolicy:** Restricts inbound Pod traffic exclusively to the application's target port (`8080`).

### 4. CI/CD & Cloud Infrastructure (`.github/workflows/`, `terraform/`)
- **GitHub Actions (`ci-cd.yml`):** Automatically builds the Docker image and validates Kubernetes YAML syntax on every push to `main`.
- **Terraform (`terraform/`):** Infrastructure-as-Code templates for provisioning AWS (VPC + EKS) and Azure (AKS) clusters.

---

## Step-by-Step Commands (Quick Reference)

### 1. Build the Docker Image
```bash
docker build -t k8s-demo-app:v1 ./app
```

### 2. Deploy Using Raw Kubernetes Manifests
```bash
kubectl apply -f k8s/namespace/ -f k8s/config/ -f k8s/secret/ -f k8s/storage/ -f k8s/deployment/ -f k8s/service/
kubectl get all,pvc -n web-app-ns
```

### 3. Deploy, Scale & Roll Back Using Helm (Recommended)
```bash
# Install release
helm upgrade --install my-app ./helm/web-app -n web-app-ns --create-namespace
kubectl get all,sa,role,networkpolicy -n web-app-ns

# Scale replicas dynamically & test 1-click rollback
helm upgrade my-app ./helm/web-app -n web-app-ns --set replicaCount=3
helm history my-app -n web-app-ns
helm rollback my-app 1 -n web-app-ns
```

### 4. Clean Up Local Cluster Resources
```bash
helm uninstall my-app -n web-app-ns --ignore-not-found
kubectl delete ns web-app-ns --ignore-not-found
```
