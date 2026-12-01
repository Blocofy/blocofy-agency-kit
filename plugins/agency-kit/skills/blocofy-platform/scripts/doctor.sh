#!/usr/bin/env bash
# Phase 0 gate: validates the site's env, CLI presence and API reachability.
# Run from the site folder (where .env.local lives), through bash:
#   bash <skill-dir>/scripts/doctor.sh
set -uo pipefail

fail=0
say() { printf '%s\n' "$*"; }
# The key goes to curl as a header file, so it never shows in a process list.
auth() { printf 'Authorization: Bearer %s' "$BLOCOFY_API_TOKEN"; }

# doctor loads .env.local itself, so its pass does not prove the agent that
# called it has the keys. Say so when the caller's environment had none: an
# agent started from a desktop app, or from a terminal where .env.local was
# not loaded, gets 401 from the blocofy MCP server and cannot write.
if [ -z "${BLOCOFY_API_TOKEN:-}" ]; then
  say "⚠ BLOCOFY_API_TOKEN was not in the caller's environment. The checks below load .env.local themselves;"
  say "  your agent still has no keys. Load them in a terminal (set -a; . ./.env.local; set +a) and start the agent from it."
fi
if [ -f .env.local ]; then
  set -a; . ./.env.local; set +a
  say "✓ .env.local loaded"
else
  say "✗ .env.local not found in $(pwd)"; fail=1
fi

for v in BLOCOFY_URL BLOCOFY_CLI_TOKEN BLOCOFY_API_TOKEN; do
  if [ -z "${!v:-}" ]; then say "✗ $v missing"; fail=1; else say "✓ $v set"; fi
done
# The CLI reads these names for theme-work commands; without them a CLI push
# into a work is refused. MCP-only work does not need them.
for v in BLOCOFY_API_KEY BLOCOFY_API_URL; do
  [ -n "${!v:-}" ] && say "✓ $v set" || say "⚠ $v not set (needed for CLI theme-work commands; see the kit README)"
done

if command -v blocofy >/dev/null; then
  say "✓ blocofy CLI: $(blocofy --version 2>/dev/null | head -1 || echo present)"
else
  say "✗ blocofy CLI not on PATH"; fail=1
fi

API_HOST=${BLOCOFY_API_URL:-https://app.blocofy.com}; API_HOST=${API_HOST%/}

if [ -n "${BLOCOFY_API_TOKEN:-}" ]; then
  body=$(curl -s -m 15 -w '\n%{http_code}' "$API_HOST/api/v1/ping" \
    -H @<(auth)) || body=$'\n000'
  code=${body##*$'\n'}; json=${body%$'\n'*}
  if [ "$code" = "200" ]; then
    if command -v jq >/dev/null; then
      say "✓ API key belongs to: $(printf '%s' "$json" | jq -r '"\(.site.name // "?") (\(.site.domain // .site.slug // "?")), profile: \(.profile.label // "unprofiled")"')"
      say "  Confirm this is the site you mean (BLOCOFY_URL=${BLOCOFY_URL:-unset})."
      site_slug=$(printf '%s' "$json" | jq -r '.site.slug // empty')
      prof=$(printf '%s' "$json" | jq -r '.profile.label // empty')
      # The kit expects the "theme development" profile (drafts only). A key
      # that can publish is not an error, but the person should know.
      case "$prof" in
        *"Tema geliştirme"*|*"heme development"*|"") ;;
        *) say "⚠ this key's profile is \"$prof\"; the kit expects \"Tema geliştirme\" (theme development, cannot publish). Keep it only if the person chose it." ;;
      esac
    else
      say "✓ Admin API reachable (ping 200); install jq to see which site the key belongs to"
    fi
  elif [ "$code" = "401" ] || [ "$code" = "403" ]; then
    say "✗ Admin API rejected the key (HTTP $code): the key in .env.local is wrong, revoked or for another site"; fail=1
  else
    say "✗ Admin API check failed (HTTP $code)"; fail=1
  fi
fi

# MCP address: per site, <host>/mcp/<slug>. /api/v1/mcp answers 404.
if [ -n "${site_slug:-}" ]; then
  want="$API_HOST/mcp/$site_slug"
  for f in .mcp.json .github/mcp.json .codex/config.toml .gemini/settings.json \
           .cursor/mcp.json opencode.json opencode.jsonc .amp/settings.json; do
    [ -f "$f" ] || continue
    # Exact, quoted match: a bare prefix match would accept /mcp/<slug>-other.
    if grep -qF "\"$want\"" "$f"; then
      say "✓ $f points at $want"
    elif grep -qF "__SITE_SLUG__" "$f"; then
      say "✗ $f still holds the placeholder __SITE_SLUG__. Fix it with:"
      say "    sed -i.bak 's/__SITE_SLUG__/$site_slug/g' $f && rm -f $f.bak"
      say "  then restart the agent so it reads the new address"; fail=1
    else
      say "✗ $f does not point at $want (the MCP address is per site; /api/v1/mcp or another site's slug must be replaced)"; fail=1
    fi
  done
  mcode=$(curl -s -o /dev/null -m 15 -w '%{http_code}' -X POST "$want" \
    -H @<(auth) -H 'Content-Type: application/json' \
    -H 'Accept: application/json, text/event-stream' \
    -d '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26","capabilities":{},"clientInfo":{"name":"doctor","version":"1"}}}') || mcode=000
  case "$mcode" in
    2*) say "✓ MCP endpoint answers (HTTP $mcode)" ;;
    *)  say "✗ MCP endpoint $want answered HTTP $mcode"; fail=1 ;;
  esac
fi

# The CLI reads BLOCOFY_TOKEN. If it is unset or differs, the CLI falls back to
# its saved credentials, which may belong to another site.
if [ -n "${BLOCOFY_CLI_TOKEN:-}" ] && [ "${BLOCOFY_TOKEN:-}" != "${BLOCOFY_CLI_TOKEN}" ]; then
  say "✗ BLOCOFY_TOKEN is unset or differs from BLOCOFY_CLI_TOKEN (the CLI reads BLOCOFY_TOKEN)"; fail=1
fi

if [ -n "${BLOCOFY_URL:-}" ] && [ -n "${BLOCOFY_CLI_TOKEN:-}" ] && command -v blocofy >/dev/null; then
  if status_out=$(BLOCOFY_TOKEN=$BLOCOFY_CLI_TOKEN blocofy status 2>/dev/null); then
    printf '%s\n' "$status_out" | sed -n '1,2p'
  else
    say "✗ blocofy status failed"; fail=1
  fi
fi

# warn if an agent config file in the site folder carries a literal token
# (each agent keeps its MCP config in its own file; an unmatched glob is skipped)
for f in .mcp.json .github/mcp.json .codex/config.toml .gemini/settings.json \
         .cursor/mcp.json opencode.json opencode.jsonc .amp/settings.json \
         .devin/mcp_config*.json; do
  [ -f "$f" ] || continue
  if grep -qE '(blcf|bcf2?)_[A-Za-z0-9]' "$f"; then
    say "⚠ $f contains a LITERAL token — make it read the BLOCOFY_API_TOKEN environment variable (syntax per agent: kit README, \"Connect a site\") and rotate the token"
  fi
done

# The same mistake in an agent's user-level config exposes a key to every
# folder (and Codex prints the field in `codex mcp list`). Read-only check.
for f in "$HOME/.codex/config.toml" "$HOME/.gemini/settings.json" "$HOME/.cursor/mcp.json" \
         "$HOME/.config/opencode/opencode.json" "$HOME/.config/opencode/opencode.jsonc" \
         "$HOME/.copilot/mcp-config.json" "$HOME/.claude.json"; do
  [ -f "$f" ] || continue
  if grep -qE '(blcf_live|blcf_k2|bcf2?)_[A-Za-z0-9_-]{16,}' "$f"; then
    say "⚠ $f (your user-level agent config) contains what looks like a literal Blocofy key — replace it with the environment variable and rotate that key"
  fi
done

[ "$fail" = 0 ] && say "DOCTOR: OK" || { say "DOCTOR: FAILED"; exit 1; }
