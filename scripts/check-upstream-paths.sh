#!/usr/bin/env bash
# Upstream path-existence check — fail loudly when a pinned skill path moved
# or was deleted upstream, verified AT THE PINNED REF (never HEAD). Used by
# both the CI providers job and the local pre-push hook.
set -euo pipefail

cd "$(dirname "$0")/.."

# Resolve repo + ref per provider from the pin of record (providers.toml).
pin_repo() { grep -E "^$1 " manifest/providers.toml | awk '{print $2}' | sed 's/^github://'; }
pin_ref()  { grep -E "^$1 " manifest/providers.toml | awk '{print $3}'; }

FAILED=0
while IFS='|' read -r provider src path rest; do
  provider="${provider// /}"; src="${src// /}"; path="${path// /}"
  [ -z "$provider" ] && continue
  case "$provider" in
    mattpocock|pstack) ;;
    *) continue ;;
  esac
  repo="$(pin_repo "$provider")"
  ref="$(pin_ref "$provider")"
  if [ -z "$repo" ] || [ -z "$ref" ]; then
    echo "NO PIN: $provider has no providers.toml row — refusing to check HEAD."
    FAILED=1
    continue
  fi
  code=$(curl -s -o /dev/null -w '%{http_code}' --max-time 15 "https://raw.githubusercontent.com/$repo/$ref/$path/SKILL.md")
  if [ "$code" != "200" ]; then
    echo "STALE PIN: $provider $path at ref $ref (HTTP $code)"
    FAILED=1
  fi
done < <(grep -vE '^\s*(#|$)' manifest/upstream-sources.txt | grep -v '^local:')

if [ "$FAILED" -ne 0 ]; then
  echo "Upstream path check failed — update manifest/upstream-sources.txt."
  exit 1
fi
echo "Upstream path check passed (verified at pinned refs)."
