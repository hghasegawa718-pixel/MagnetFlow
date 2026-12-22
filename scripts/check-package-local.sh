#!/usr/bin/env bash
# One pipeline up to the signing boundary. Never accept an install or signing command.
set -euo pipefail
[[ $# == 0 ]] || { echo 'Usage: bash scripts/check-package-local.sh' >&2; exit 2; }
exec bash "$(dirname "${BASH_SOURCE[0]}")/../deploy.sh" check-package
