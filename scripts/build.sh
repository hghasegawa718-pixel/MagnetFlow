#!/usr/bin/env bash
# Compatibility entry: checkout tests + business DEX only, never sign or install.
set -euo pipefail
exec bash "$(dirname "${BASH_SOURCE[0]}")/check-local.sh" "$@"
