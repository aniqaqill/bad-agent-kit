#!/usr/bin/env bash
# Privacy-scrub gate — fails if personal literals leak into shippable files.
# Run: bash scripts/scrub.sh   (also runs in CI + prepublishOnly)
#
# The public GitHub identity (aniqaqill, npm owner, repo URLs) is intentional
# and never blocked. Blocked: home-path literals, Windows user paths, vault
# names, and email/private-handle forms.
set -euo pipefail

cd "$(dirname "$0")/.."

# Checked in every file.
BLOCKED_PATTERNS=(
  '/home/[a-z]'
  '/mnt/c/Users/aniqa'
  'memory-vault'
  'aniqaqil@'
)

# Blocked everywhere EXCEPT CHANGELOG.md, which documents these patterns.
BLOCKED_PATTERNS_DOCUMENTED=(
  'aniqaqil06'
  '@gmail'
)

FAILED=0
for pattern in "${BLOCKED_PATTERNS[@]}"; do
  hits=$(grep -rEn --exclude-dir=.git --exclude=scrub.sh --exclude=*.tar.gz "$pattern" . || true)
  if [ -n "$hits" ]; then
    echo "SCRUB FAIL: pattern '$pattern' found:"
    echo "$hits"
    FAILED=1
  fi
done
for pattern in "${BLOCKED_PATTERNS_DOCUMENTED[@]}"; do
  hits=$(grep -rEn --exclude-dir=.git --exclude=scrub.sh --exclude=CHANGELOG.md --exclude=*.tar.gz "$pattern" . || true)
  if [ -n "$hits" ]; then
    echo "SCRUB FAIL: pattern '$pattern' found:"
    echo "$hits"
    FAILED=1
  fi
done

if [ "$FAILED" -ne 0 ]; then
  echo "Privacy-scrub gate failed. Replace literals with \$HOME or generic paths."
  exit 1
fi
echo "Privacy-scrub gate passed."
