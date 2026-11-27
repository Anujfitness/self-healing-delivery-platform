#!/usr/bin/env bash
# Smoke test: N requests, fail if success ratio < threshold.
source "$(dirname "$0")/common.sh"
URL="${1:-http://localhost:8080}"; N="${2:-30}"; MIN="${3:-95}"
ok=0
for _ in $(seq "$N"); do
  code=$(curl -s -o /dev/null -w '%{http_code}' --max-time 3 "$URL/work" || echo 000)
  [[ $code == 200 ]] && ok=$((ok+1))
done
pct=$(( ok * 100 / N ))
log "success: $ok/$N ($pct%)"
(( pct >= MIN )) || die "smoke test below ${MIN}%"
