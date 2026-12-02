#!/usr/bin/env bash
# Site verification: copy, privacy, screenshots and the audit gates.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SKILL="${SHOWCASE_SKILL:-$HOME/.agent-skills/skills/app-showcase-site}"
BUDGET="${SHOWCASE_BUDGET:-1100000}"

[ -f "$SKILL/scripts/audit.mjs" ] || {
  echo "app-showcase-site skill not found at $SKILL" >&2
  exit 2
}

command -v typos >/dev/null 2>&1 || {
  echo "typos-cli is required: brew install typos-cli" >&2
  exit 2
}
typos

python3 "$SKILL/scripts/copy-lint.py" "$ROOT/index.html"
python3 "$SKILL/scripts/scan-private.py" "$ROOT"

if [ ! -d "$HOME/.agent-skills/tools/showcase-audit/node_modules" ] && [ -z "${SHOWCASE_TOOLS:-}" ]; then
  echo "audit tools missing. Run: $SKILL/scripts/setup-tools.sh" >&2
  exit 2
fi

node "$SKILL/scripts/audit.mjs" --site "$ROOT" --out "$ROOT/reports" --budget "$BUDGET"

python3 -m http.server 4173 --directory "$ROOT" >/dev/null 2>&1 &
SERVER_PID=$!
trap 'kill "$SERVER_PID" 2>/dev/null || true' EXIT
sleep 1
node "$SKILL/scripts/audit.mjs" --site "$ROOT" --url http://127.0.0.1:4173/privacy/ --out "$ROOT/reports/privacy" --budget "$BUDGET"
