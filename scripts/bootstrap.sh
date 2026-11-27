#!/usr/bin/env bash
# Checks prerequisites and brings up the whole platform.
source "$(dirname "$0")/common.sh"
need docker terraform kubectl kind python3
log "Prereqs OK. Creating cluster + monitoring stack via Terraform..."
cd "$(dirname "$0")/../terraform"
terraform init -input=false
terraform apply -auto-approve
log "Platform ready: app :8080 | grafana :3000 | prometheus :9090"
