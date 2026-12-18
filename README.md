# harness-demo

Minimal Express app shipped through a Harness pipeline: build → deploy to dev → smoke test → promote to prod.

| Path | What |
| --- | --- |
| `app/` | Express API. `GET /` returns `{ env, appVersion, message }` |
| `chart/` | Helm chart (Deployment + NodePort Service) |
| `scripts/clusters-up.sh` | Creates two k3d clusters: `dev` (localhost:8081) and `prod` (localhost:8082) |
| `scripts/delegates-up.sh` | Installs a Harness delegate in each cluster (reads `.env`, see `.env.example`) |
| `.harness/` | Pipeline, service, environments, connectors and trigger YAML |

## Run it

```bash
./scripts/clusters-up.sh
cp .env.example .env   # fill in account id + delegate token
./scripts/delegates-up.sh
```

Then create the Harness entities from `.harness/` (replace `default_project`, `HARNESS_DEMO_GH_CLASSIC`, `INTERVIEW_DEMO_GHCR`) and push to `main`.

```bash
curl localhost:8081   # dev
curl localhost:8082   # prod
```
