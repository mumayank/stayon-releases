#!/usr/bin/env bash
# Repo-local pre-commit: keep raw captures, reports, large PNGs and personal data out.
set -euo pipefail

ROOT="$(git rev-parse --show-toplevel)"
cd "$ROOT"
STAGED="$(git diff --cached --name-only --diff-filter=ACM)"
[ -n "$STAGED" ] || exit 0

fail() { printf 'blocked: %s\n' "$*" >&2; exit 1; }

while IFS= read -r file; do
  [ -n "$file" ] || continue
  case "$file" in
    captures/*|source-shots/*|reports/*) fail "$file is a local capture or report; keep it out of git" ;;
    *.keystore|*.jks|*.properties|.env|*SECRETS*) fail "$file looks like a secret" ;;
    *.kt|*.kts|*.apk|*.aab|mapping.txt|*/mapping.txt) fail "$file does not belong in the public site repo" ;;
    *.png)
      size="$(wc -c < "$file" | tr -d ' ')"
      if [ "$size" -gt 400000 ] && [ "${file#assets/}" = "$file" ]; then
        fail "$file is a large PNG outside assets/"
      fi
      ;;
  esac
done <<< "$STAGED"

TEXT="$(printf '%s\n' "$STAGED" | grep -E '\.(html|css|js|md|json|svg|txt|yml|yaml)$' || true)"
if [ -n "$TEXT" ]; then
  TMP="$(mktemp -d)"
  trap 'rm -rf "$TMP"' EXIT
  printf '%s\n' "$TEXT" | while IFS= read -r file; do
    [ -n "$file" ] || continue
    mkdir -p "$TMP/$(dirname "$file")"
    cp "$file" "$TMP/$file"
  done
  SKILL="${SHOWCASE_SKILL:-$HOME/.agent-skills/skills/app-showcase-site}"
  python3 "$SKILL/scripts/scan-private.py" "$TMP"
fi

exit 0
