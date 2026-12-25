#!/usr/bin/env bash
# Fails if a step that asks for a pasted key comes back into the kit.
# Access is by browser sign-in (CLI and MCP); see README.md, "Connect a site".
set -euo pipefail
cd "$(dirname "$0")/.."
git rev-parse --git-dir >/dev/null

PATTERN='BLOCOFY_(API_TOKEN|CLI_TOKEN|TOKEN|API_KEY)|\.env\.local|api\.sh|push-rest\.py|work-pages\.py|Authorization: Bearer|bearer_token_env_var'
P=plugins/agency-kit/skills/blocofy-platform
found=0
while IFS= read -r f; do
  [ -f "$f" ] || continue
  case "$f" in
    scripts/keyless-lint.sh) continue ;;   # the patterns themselves
    scripts/test-setup.sh) continue ;;     # feeds old names to doctor.sh on purpose
    "$P/scripts/doctor.sh") continue ;;    # names the leftovers it looks for
    "$P/assets/site-template/gitignore")   # an old key file must stay out of git
      hits=$(grep -nE "$PATTERN" "$f" | grep -vE '^[0-9]+:\.env\.local(\.\*)?$' || true) ;;
    README.md)                             # two sections may speak about keys
      hits=$(awk -v p="$PATTERN" '/^## /{skip=($0=="## Moving from 0.6"||$0=="## Advanced: API keys")} !skip && $0~p{print NR":"$0}' "$f") ;;
    *) hits=$(grep -nE "$PATTERN" "$f" || true) ;;
  esac
  [ -z "$hits" ] || { printf '%s\n' "$hits" | sed "s|^|$f:|"; found=1; }
done < <(git ls-files --cached --others --exclude-standard)
[ "$found" -eq 0 ] || { echo "✗ Keyless lint FAILED: the lines above ask for or use a pasted key." >&2; exit 1; }
echo "✓ Keyless lint clean."
