# finalSRE — ShopAPI Production Readiness

E-commerce microservice (FastAPI) with Terraform (kind), Prometheus/Grafana, HPA, and GitHub Actions CI/CD.

## Quick start (local)

```bash
./scripts/bootstrap.sh
```

Storefront: http://localhost:8080/

## CI/CD ([GitHub Actions](.github/workflows/ci-cd.yml))

On push to `main`:

1. **test** — Python smoke tests  
2. **build-and-push** — Docker image → `ghcr.io/megaslime-2407/finalsre/shop-api`  
3. **deploy** — `kubectl` rollout to cluster (requires secret)

### One-time GitHub setup

1. Repo: [MegaSlime-2407/finalSRE](https://github.com/MegaSlime-2407/finalSRE)
2. **Settings → Actions → General** — allow workflows to write packages.
3. After the first CI run, make the GHCR package **public**:  
   **Packages → finalsre/shop-api → Package settings → Change visibility**.

### Deploy after CI (local kind)

GitHub-hosted runners cannot reach a kind cluster on your laptop. After CI pushes the image:

```bash
./scripts/deploy-from-ci.sh          # uses current git SHA
# or
./scripts/deploy-from-ci.sh b758901  # specific commit from Actions
```

**PRR screenshot:** [Actions → CI/CD](https://github.com/MegaSlime-2407/finalSRE/actions) — green **test** + **build-and-push** jobs.

### Optional: deploy from Actions (cloud cluster)

Set repository variable `ENABLE_K8S_DEPLOY` = `true` and secret `KUBE_CONFIG` (base64 kubeconfig for a **reachable** cluster, not local kind).

### Optional: self-hosted runner on your Mac

Register a runner, then use workflow **Deploy to kind (self-hosted)** — see `.github/workflows/deploy-kind.yml`.

See [PRR_GUIDE.md](PRR_GUIDE.md) for observability screenshots and load testing.
