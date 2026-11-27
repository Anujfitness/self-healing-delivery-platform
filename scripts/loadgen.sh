#!/usr/bin/env bash
# Generates traffic so Grafana has something to show. Usage: loadgen.sh [seconds]
source "$(dirname "$0")/common.sh"
END=$((SECONDS + ${1:-120}))
while (( SECONDS < END )); do
  for _ in {1..10}; do curl -s -o /dev/null "http://localhost:8080/work" & done; wait
  sleep 0.5
done
log "load finished"
