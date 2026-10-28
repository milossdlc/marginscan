#!/usr/bin/env bash
# Harness: definicija „gotovo" za marginscan. Pokreće se pre svakog push-a (Claude hook)
# i u GitHub Actions. Ovde su samo provere koje trenutno prolaze.
set -euo pipefail
cd "$(dirname "$0")/.."
step() { echo "▶ $*"; "$@"; }
step npm run check
step npm test
step npm run build
echo "✓ verify prošao"
