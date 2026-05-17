#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

need() {
  command -v "$1" >/dev/null 2>&1 || {
    echo "Missing required command: $1" >&2
    exit 1
  }
}

need docker
need terraform
need kubectl
need kind

IMAGE="${SHOP_IMAGE:-shop-api:local}"

echo "==> Building ShopAPI image"
docker build -t "$IMAGE" ./app

echo "==> Provisioning kind cluster (Terraform)"
cd terraform
terraform init -input=false
terraform apply -auto-approve -target=kind_cluster.shop -var="shop_image=${IMAGE}"

echo "==> Loading image into kind"
kind load docker-image "$IMAGE" --name shop-prr

echo "==> Applying full stack"
terraform apply -auto-approve -var="shop_image=${IMAGE}"

echo "==> Cluster ready"
terraform output

echo ""
echo "Port-forward commands for screenshots:"
echo "  kubectl port-forward -n monitoring svc/kube-prometheus-stack-grafana 3000:80"
echo "  kubectl port-forward -n monitoring svc/kube-prometheus-stack-prometheus 9090:9090"
echo "  kubectl port-forward -n monitoring svc/kube-prometheus-stack-alertmanager 9093:9093"
echo ""
echo "Load test (after port-forward shop-api or use ingress on :8080):"
echo "  pip install locust"
echo "  locust -f locust/locustfile.py --host=http://localhost:8080 --users 200 --spawn-rate 20 --run-time 5m --headless"
echo ""
echo "Watch scaling:"
echo "  kubectl get hpa,pods -n shop -w"
