#!/usr/bin/env bash
# Shared helpers: logging + strict mode
set -Eeuo pipefail
log()  { printf '[%s] %s\n' "$(date +%H:%M:%S)" "$*"; }
die()  { log "ERROR: $*" >&2; exit 1; }
need() { for c in "$@"; do command -v "$c" >/dev/null || die "missing dependency: $c"; done; }
trap 'log "failed at line $LINENO"' ERR
