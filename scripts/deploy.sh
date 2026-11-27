#!/usr/bin/env bash
# Usage: deploy.sh <image:tag>
# Rolling deploy; auto-rollback if rollout does not become healthy.
source "$(dirname "$0")/common.sh"
need kubectl
IMAGE="${1:?usage: deploy.sh image:tag}"
NS=app; DEP=devops-app

kubectl apply -f "$(dirname "$0")/../k8s/"
log "Deploying $IMAGE"
kubectl -n "$NS" set image deploy/"$DEP" app="$IMAGE"
if ! kubectl -n "$NS" rollout status deploy/"$DEP" --timeout=120s; then
  log "Rollout FAILED -> rolling back"
  kubectl -n "$NS" rollout undo deploy/"$DEP"
  kubectl -n "$NS" rollout status deploy/"$DEP" --timeout=120s
  exit 1
fi
log "Deploy successful"
