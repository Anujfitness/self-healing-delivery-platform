# Self-Healing Delivery Platform (Linux · Shell · Python · Docker · K8s · Jenkins · Terraform · Prometheus · Grafana)

Ek local, free, end-to-end platform: Terraform cluster + monitoring banata hai, Jenkins app ko
test/scan/build/deploy karta hai, Prometheus metrics leta hai, Grafana dikhata hai, aur Python watcher
error badhne par auto-rollback karta hai.

## Architecture
```
git push -> Jenkins: flake8+pytest -> docker build -> Trivy -> kind load -> deploy.sh -> smoke test
                                                                   |            (fail => rollout undo)
Terraform -> kind cluster (1 cp + 2 workers) + kube-prometheus-stack + Grafana dashboard (ConfigMap)
Flask app (/metrics) -> ServiceMonitor -> Prometheus -> Grafana + PrometheusRule alerts
tools/autoheal.py -> queries Prometheus -> 5xx > 5% x3 => kubectl rollout undo
```

## Prerequisites
docker, kind, kubectl, terraform >= 1.6, python3.

## Run
```bash
make up        # Terraform: cluster + Prometheus + Grafana (5-10 min)
make build     # docker build + load into kind
make deploy    # deploy to namespace "app"
make jenkins   # Jenkins at http://localhost:8081 -> new Pipeline job -> point to this repo
```
URLs: app http://localhost:8080 | Grafana http://localhost:3000 (admin/admin123) | Prometheus http://localhost:9090

## Demo (interview me ye dikhao)
```bash
make load                 # terminal 1: traffic, Grafana me graphs
make heal-watch           # terminal 2: self-healing watcher
./scripts/chaos.sh errors # terminal 3: 30% errors inject -> alert fire -> auto rollback
./scripts/chaos.sh kill   # random pod delete -> K8s self-heal, zero downtime (3 replicas)
```
Cleanup: `make down`

## Kya kya hai
| Skill | Kahan |
|---|---|
| Linux/Shell | scripts/*.sh (strict mode, trap, rollback, smoke test, chaos) |
| Python | app/app.py (Flask + metrics), tools/autoheal.py (stdlib only) |
| Docker | multi-stage, non-root, healthcheck, gunicorn |
| Kubernetes | probes, limits, securityContext, HPA, rolling update, ServiceMonitor, PrometheusRule |
| Jenkins | Jenkinsfile: 6 stages, Trivy gate, post-failure rollback, Jenkins itself in Docker |
| Terraform | kind cluster + helm_release + dashboard-as-code |
| Prometheus/Grafana | RED metrics, 3 alerts, provisioned dashboard |

## Improvements (aur hard banana ho to)
Remote Terraform state, EKS module, Argo CD, Argo Rollouts canary, Loki logs, Alertmanager -> Slack, Kyverno policies.
