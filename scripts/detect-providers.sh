#!/usr/bin/env bash
# BAK provider detection — two-step proof: pinned (providers.toml) AND
# resolved on disk. Writes ~/.config/bak/providers.json (advisory only:
# detected-at + version + status + canonical path; never cached as truth
# across sessions — re-verified on any routed-skill resolve failure).
#
# Precedence per provider: explicit pin -> plugin-channel install -> manual
# clone. Report ONE canonical path; record shadow copies. `version` is
# captured from plugin.json when the provider ships one (pstack); null means
# the providers.toml pin is the only version truth (skills.sh installs carry
# no ref metadata).
set -euo pipefail

BAK_DIR="$HOME/.config/bak"
OUT="$BAK_DIR/providers.json"
NOW="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
PROVIDERS_TOML="$(cd "$(dirname "$0")/.." && pwd)/manifest/providers.toml"

mkdir -p "$BAK_DIR"

# --- per-provider detection functions. Return 0 = present, 1 = absent. ----

detect_mattpocock() {
  # canonical: ~/.agents/skills (universal, editable)
  for s in tdd triage to-spec to-tickets handoff setup-matt-pocock-skills code-review; do
    if [ -f "$HOME/.agents/skills/$s/SKILL.md" ] || [ -f "$HOME/.claude/skills/$s/SKILL.md" ]; then
      return 0
    fi
  done
  # plugin-channel shadow copies (recorded, never canonical)
  ls "$HOME"/.claude/plugins/cache/*mattpocock*/ 2>/dev/null | grep -q . && { echo "shadow"; return 0; }
  ls "$HOME"/.codex/plugins/*mattpocock*/ 2>/dev/null | grep -q . && { echo "shadow"; return 0; }
  return 1
}

detect_pstack() {
  # plugin-channel ONLY. Marker signature: name=="pstack" AND skills/poteto-mode present.
  local best=""
  for f in "$HOME"/.cursor/plugins/*/.cursor-plugin/plugin.json \
           "$HOME"/.claude/plugins/cache/cursor-plugins/pstack/*/.claude-plugin/plugin.json \
           "$HOME"/.codex/plugins/*/plugin.json; do
    [ -f "$f" ] || continue
    if grep -q '"name"[[:space:]]*:[[:space:]]*"pstack"' "$f" 2>/dev/null; then
      d="$(dirname "$f")"
      [ -d "$d/skills/poteto-mode" ] && { best="$d"; break; }
    fi
  done
  if [ -n "$best" ]; then
    echo "$best"
    return 0
  fi
  # manual clone fallback (classified, never canonical). Prefer a plugin-root
  # clone (carries plugin.json + version) over a bare skills-dir copy.
  for d in "$HOME"/.agents/skills/pstack "$HOME"/.claude/skills/pstack "$HOME"/.cursor/skills/pstack; do
    [ -f "$d/plugin.json" ] || [ -f "$d/.cursor-plugin/plugin.json" ] && { echo "manual-clone:$d"; return 0; }
  done
  for d in "$HOME"/.agents/skills/poteto-mode "$HOME"/.claude/skills/poteto-mode "$HOME"/.cursor/skills/poteto-mode; do
    [ -d "$d" ] && { echo "manual-clone:$d"; return 0; }
  done
  return 1
}

# --- main -----------------------------------------------------------------

results=()

# version_from <path> — read "version" out of a plugin.json near the
# canonical path; prints null when the provider ships no version metadata.
version_from() {
  local v=""
  for vf in "$1/plugin.json" "$1/.cursor-plugin/plugin.json" "$1/.claude-plugin/plugin.json"; do
    if [ -f "$vf" ]; then
      v=$(grep -o '"version"[[:space:]]*:[[:space:]]*"[^"]*"' "$vf" | head -1 | sed 's/.*"\([0-9][^"]*\)"/\1/')
      break
    fi
  done
  echo "${v:-null}"
}

check_provider() {
  local id="$1" fn="$2" out version
  if out="$("$fn" 2>/dev/null)"; then
    local status="present" path="$out"
    [ -z "$path" ] && path="$HOME/.agents/skills"
    case "$out" in
      shadow*) status="shadow-copy"; path="plugin cache" ;;
      manual-clone:*) status="manual-clone"; path="${out#manual-clone:}" ;;
    esac
    version="$(version_from "$path")"
    results+=("$(python3 -c 'import json,sys
print(json.dumps({"id":sys.argv[1],"status":sys.argv[2],"canonical_path":sys.argv[3],"version":None if sys.argv[4]=="null" else sys.argv[4],"detected_at":sys.argv[5]}))' \
      "$id" "$status" "$path" "$version" "$NOW")")
  else
    results+=("$(python3 -c 'import json,sys
print(json.dumps({"id":sys.argv[1],"status":"absent","canonical_path":None,"version":None,"detected_at":sys.argv[2]}))' \
      "$id" "$NOW")")
  fi
}

# Only check providers pinned in providers.toml (skip builtin + comments).
while IFS= read -r line; do
  id="${line%% *}"
  case "$id" in
    mattpocock) check_provider mattpocock detect_mattpocock ;;
    pstack) check_provider pstack detect_pstack ;;
  esac
done < <(grep -vE '^\s*(#|$)' "$PROVIDERS_TOML")

printf '%s\n' "${results[@]}" | python3 -c 'import json,sys
print(json.dumps({"providers":[json.loads(l) for l in sys.stdin if l.strip()]}, indent=2))' > "$OUT"

echo "Provider detection complete -> $OUT"
cat "$OUT"
