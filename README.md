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

1. Push this repo to [MegaSlime-2407/finalSRE](https://github.com/MegaSlime-2407/finalSRE).
2. **Settings → Actions → General** — allow workflows to write packages.
3. **Settings → Secrets → Actions** — add `KUBE_CONFIG`:
   ```bash
   kind get kubeconfig --name shop-prr | base64 | pbcopy
   ```
4. **Settings → Environments** — create `production` (optional; used by deploy job).
5. Make the GHCR package **public** (or configure imagePullSecrets) so kind can pull:
   - After first workflow run: **Packages → finalsre/shop-api → Package settings → Change visibility**.

See [PRR_GUIDE.md](PRR_GUIDE.md) for observability screenshots and load testing.
