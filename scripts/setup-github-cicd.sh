#!/usr/bin/env bash
# Encode kind kubeconfig for GitHub Actions secret KUBE_CONFIG
set -euo pipefail

CLUSTER="${KIND_CLUSTER:-shop-prr}"
echo "Base64 kubeconfig for cluster: $CLUSTER"
echo "Add as repository secret KUBE_CONFIG at:"
echo "  https://github.com/MegaSlime-2407/finalSRE/settings/secrets/actions"
echo ""
kind get kubeconfig --name "$CLUSTER" | base64 | tr -d '\n'
echo ""
