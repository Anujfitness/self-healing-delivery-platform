#!/usr/bin/env bash
# Chaos: "kill" = delete a random pod, "errors" = inject 30% 5xx errors.
source "$(dirname "$0")/common.sh"
case "${1:-}" in
  kill)   pod=$(kubectl -n app get pods -o name | shuf -n1); log "deleting $pod"; kubectl -n app delete "$pod" ;;
  errors) kubectl -n app set env deploy/devops-app ERROR_RATE=0.3; log "error injection ON" ;;
  heal)   kubectl -n app set env deploy/devops-app ERROR_RATE=0;   log "error injection OFF" ;;
  *) die "usage: chaos.sh kill|errors|heal" ;;
esac
