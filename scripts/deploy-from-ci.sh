#!/usr/bin/env bash
# Deploy the image built by GitHub Actions to your local kind cluster.
set -euo pipefail

SHA="${1:-$(git rev-parse HEAD)}"
IMAGE="ghcr.io/megaslime-2407/finalsre/shop-api:${SHA}"
CLUSTER="${KIND_CLUSTER:-shop-prr}"
export PATH="/opt/homebrew/bin:${PATH}"

echo "==> Pulling ${IMAGE}"
docker pull "$IMAGE"

echo "==> Loading into kind (${CLUSTER})"
kind load docker-image "$IMAGE" --name "$CLUSTER"

echo "==> Updating deployment"
kubectl apply -f k8s/namespace.yaml
kubectl apply -f k8s/deployment.yaml
kubectl apply -f k8s/service.yaml
kubectl apply -f k8s/hpa.yaml
kubectl set image deployment/shop-api shop-api="$IMAGE" -n shop
kubectl rollout status deployment/shop-api -n shop --timeout=180s
kubectl get pods,hpa,svc -n shop

echo "==> Storefront: http://localhost:8080/"
