#!/usr/bin/env bash
# BAK usage stats — npm downloads, GitHub traffic, and repo signals in one
# deterministic table. Run any time: bash scripts/npm-stats.sh
# Signals: real humans show up as cloners/referrers/discussions; npm download
# counts include CDN + mirror sync, so read the post-publish baseline, not the
# publish-day spike.
set -euo pipefail

REPO="aniqaqill/bad-agent-kit"
OWNER="${REPO%%/*}"
NAME="${REPO##*/}"

echo "== npm registry =="
latest=$(curl -s -H 'Accept: application/vnd.npm.install-v1+json' https://registry.npmjs.org/bad-agent-kit | jq -r '.["dist-tags"].latest')
echo "latest published : $latest"
echo "package.json     : $(node -p "require('./package.json').version")"

echo
echo "== downloads (api.npmjs.org) =="
curl -s "https://api.npmjs.org/downloads/point/last-week/bad-agent-kit"  | jq -r '"last week  : \(.downloads)"'
curl -s "https://api.npmjs.org/downloads/point/last-month/bad-agent-kit" | jq -r '"last month : \(.downloads)"'
echo "busiest days (last month):"
curl -s "https://api.npmjs.org/downloads/range/last-month/bad-agent-kit" \
  | jq -r '.downloads | sort_by(-.downloads)[:5][] | "  \(.day)  \(.downloads)"'

echo
echo "== github traffic (14d) =="
gh api "repos/$REPO/traffic/views"   --jq '"unique visitors : \(.uniques)  (\(.count) views)"'
gh api "repos/$REPO/traffic/clones"  --jq '"unique cloners  : \(.uniques)  (\(.count) clones)"' 2>/dev/null \
  || echo "unique cloners  : (needs push access)"
echo "referrers:"
gh api "repos/$REPO/traffic/popular/referrers" --jq '.[] | "  \(.referrer)  \(.uniques) unique"' 2>/dev/null \
  || echo "  (none recorded)"

echo
echo "== repo signals =="
gh api "repos/$REPO" --jq '"stars \(.stargazers_count) · forks \(.forks_count) · watchers \(.subscribers_count) · open issues \(.open_issues_count)"'
gh api graphql -f query='query{repository(owner:"'"$OWNER"'",name:"'"$NAME"'"){discussions{totalCount}}}' \
  --jq '.data.repository | "discussions total  : \(.discussions.totalCount)"' 2>/dev/null || true
