# Production Readiness Review — Runbook

## Prerequisites

- Docker, kind, kubectl, Terraform >= 1.5, Python 3.12

## Step 1 — Infrastructure (Terraform)

```bash
./scripts/bootstrap.sh
```

Or manually:

```bash
docker build -t shop-api:local ./app
cd terraform && terraform init && terraform apply -var="shop_image=shop-api:local"
kind load docker-image shop-api:local --name shop-prr
```

**Deliverable:** `terraform/` with state in `terraform/terraform.tfstate` (local backend).

## Step 2 — CI/CD

1. Push this repo to GitHub.
2. Enable GitHub Packages (GHCR) for the repo.
3. Add secret `KUBE_CONFIG` (base64-encoded kubeconfig from `kind get kubeconfig --name shop-prr`).
4. Push to `main` — workflow builds, pushes image, deploys.

**Screenshots:** GitHub Actions run (test → build-and-push → deploy).

## Step 3 — Observability

```bash
kubectl port-forward -n monitoring svc/kube-prometheus-stack-grafana 3000:80
kubectl port-forward -n monitoring svc/kube-prometheus-stack-prometheus 9090:9090
kubectl port-forward -n monitoring svc/kube-prometheus-stack-alertmanager 9093:9093
```

- Grafana: http://localhost:3000 (admin / password from `terraform.tfvars`)
- Dashboard: **Shop API - SLI Dashboard**
- Prometheus → Alerts / Alertmanager UI for firing rules

**Screenshots:** Grafana SLI panels, Prometheus targets, Alertmanager alert.

## Step 4 — SLOs, scaling, load test

SLO definitions: `sre/slos.yaml`

```bash
# Terminal 1
kubectl get hpa,pods -n shop -w

# Terminal 2
./scripts/load-test.sh
```

**Screenshots:** HPA `REPLICAS` increasing during Locust run; Grafana replica panel.

## Teardown

```bash
cd terraform && terraform destroy -auto-approve
kind delete cluster --name shop-prr
```
