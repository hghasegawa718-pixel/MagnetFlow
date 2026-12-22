#!/usr/bin/env bash
# Compatibility entry; keep the release patches and command parsing in one place.
set -euo pipefail
exec bash "$(dirname "${BASH_SOURCE[0]}")/../deploy.sh" "$@"
