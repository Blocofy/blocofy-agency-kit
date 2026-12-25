#!/usr/bin/env bash
# Phase 0 gate: is this folder connected to its Blocofy site?
# Run from the site folder, through bash:
#   bash <skill-dir>/scripts/doctor.sh
# Checks the CLI, its browser sign-in, the folder's binding and the MCP address.
# Reads only; never prints a value of an old key. Exit codes: 0 ready, 1 something is missing.
set -uo pipefail

fail=0
say() { printf '%s\n' "$*"; }
bad() { say "✗ $*"; fail=1; }
field() { node -e 'let s="";process.stdin.on("data",d=>s+=d).on("end",()=>{try{let v=JSON.parse(s);for(const k of process.argv[1].split("."))v=v?.[k];if(v!=null)console.log(v)}catch{}})' "$1"; }

# Old variables conflict with the folder's own site: the CLI then refuses to run.
OLD_VARS="BLOCOFY_URL BLOCOFY_TOKEN BLOCOFY_API_URL BLOCOFY_API_KEY BLOCOFY_API_TOKEN BLOCOFY_CLI_TOKEN BLOCOFY_CONTEXT"
set_vars=""
for v in $OLD_VARS; do [ -z "${!v:-}" ] || set_vars="$set_vars $v"; done

setup_hint="ask the person to run in their own terminal: npx @blocofy/cli@latest agent setup . --site <site> --agent <agent>"

# 1. The CLI (0.19.0 is the first version with agent setup and media upload)
if ! command -v blocofy >/dev/null; then
  bad "blocofy CLI not on PATH: npm i -g @blocofy/cli@latest"
else
  v=$(blocofy --version 2>/dev/null | grep -oE '[0-9]+\.[0-9]+\.[0-9]+' | head -1)
  if [ -n "$v" ] && [ "$(printf '0.19.0\n%s\n' "$v" | sort -t. -k1,1n -k2,2n -k3,3n | head -1)" = "0.19.0" ]; then
    say "✓ blocofy CLI $v"
  else
    bad "blocofy CLI ${v:-?} is too old, 0.19.0 or newer is needed (agent setup through npx does not update it): npm i -g @blocofy/cli@latest"
  fi
fi

# 2. The folder's site
slug=""
if [ -f .blocofy/project.json ]; then
  slug=$(field site_slug < .blocofy/project.json)
  if [ -n "$slug" ]; then say "✓ this folder belongs to: $slug"; else bad ".blocofy/project.json does not name a site; $setup_hint"; fi
else
  bad ".blocofy/project.json not found in $(pwd): this folder is not connected; $setup_hint"
fi

# 3. The CLI sign-in, checked against the platform
if command -v blocofy >/dev/null && [ -n "$slug" ]; then
  if target=$(blocofy target --json 2>/dev/null); then
    say "✓ CLI signed in to: $(printf '%s' "$target" | field target.site.name) ($(printf '%s' "$target" | field target.site.slug)). Confirm this is the site the person means."
  elif [ -n "$set_vars" ]; then
    bad "the CLI refused this folder. Likely cause: old variables in this terminal ($(echo $set_vars)). Open a new terminal without them and run this again."
  else
    why=$(blocofy target --json 2>&1 >/dev/null | tail -1 | field error.message)
    bad "the CLI could not confirm this site: ${why:-no reason given}. A network error: allow network access for this command and run it again. A missing sign-in: $setup_hint"
  fi
fi

# 4. The MCP address: per site, <platform>/mcp/<site>
MCP_FILES=".mcp.json .codex/config.toml .gemini/settings.json .cursor/mcp.json opencode.jsonc opencode.json .amp/settings.json"
found=0; wrong=0
for f in $MCP_FILES; do
  [ -f "$f" ] || continue
  if grep -qE '(blcf|bcf2?)_[A-Za-z0-9]' "$f"; then
    say "⚠ $f contains a real key. Ask the person to delete it and close that key in the panel; if the file was ever committed, the key has leaked."
  fi
  # Quoted, whole match: /mcp/<site>-other must not pass.
  if [ -n "$slug" ] && grep -qE "/mcp/$slug[\"']" "$f"; then
    found=1; say "✓ $f points at /mcp/$slug"
    if grep -qiE '"headers"|http_headers|bearer_token' "$f"; then
      say "⚠ $f has a header or key field. In the blocofy entry it is the old key-based connection: delete that entry and run agent setup again. In another server's entry: ignore this."
    fi
  elif grep -qE '/mcp(/|["'\''])' "$f" && grep -q blocofy "$f"; then
    wrong=1; bad "$f has a blocofy entry that does not point at /mcp/${slug:-<site>}"
  fi
done
if [ "$found" -eq 0 ] && [ "$wrong" -eq 0 ]; then
  say "⚠ no MCP file here points at /mcp/${slug:-<site>} (looked in: $MCP_FILES). Normal for an agent that keeps MCP servers outside the folder (Devin, Windsurf): get_site must then answer with this site. Any other agent: $setup_hint"
fi

# 5. Leftovers of the key-based setup: names only.
for v in $OLD_VARS; do
  [ -z "${!v:-}" ] || say "⚠ $v is set in this terminal. It is from the old setup and can conflict with the browser sign-in: open a new terminal without it."
  if [ -f .env.local ] && grep -qE "^[[:space:]]*(export[[:space:]]+)?$v=" .env.local; then
    say "⚠ .env.local still has $v. Do not load that file any more; the person can delete the line and close the old key in the panel."
  fi
done

say "ℹ The agent's own MCP sign-in cannot be checked from here: call the MCP tool get_site and compare the site name. If it is refused, sign the agent in again."
[ "$fail" = 0 ] && say "DOCTOR: OK" || { say "DOCTOR: FAILED"; exit 1; }
