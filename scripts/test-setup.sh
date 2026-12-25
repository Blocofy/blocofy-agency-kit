#!/usr/bin/env bash
# Checks setup.sh and doctor.sh in temporary folders, with a fake `blocofy`. No network.
set -uo pipefail
KIT="$(cd "$(dirname "$0")/.." && pwd)"
DOCTOR="$KIT/plugins/agency-kit/skills/blocofy-platform/scripts/doctor.sh"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
for v in $(env | sed -n 's/^\(BLOCOFY_[A-Z_]*\)=.*/\1/p'); do unset "$v"; done
export HOME="$TMP/home"; mkdir -p "$HOME" "$TMP/bin"
fail=0
check() { # label, expected exit, actual exit, output, wanted regex, [unwanted regex]
  if [ "$2" != "$3" ] || ! printf '%s' "$4" | grep -qE -- "$5" || { [ -n "${6:-}" ] && printf '%s' "$4" | grep -qE -- "$6"; }; then
    printf '✗ %s (exit %s, wanted %s)\n%s\n' "$1" "$3" "$2" "$4"; fail=1
  else printf '✓ %s\n' "$1"; fi
}
fake_cli() { # version, exit code of `target --json`, [its error message]
  cat > "$TMP/bin/blocofy" <<CLI
#!/usr/bin/env bash
[ "\$1" = "--version" ] && { echo "$1"; exit 0; }
[ "\$1 \$2" = "target --json" ] && { [ "$2" = 0 ] && echo '{"target":{"site":{"id":"s1","slug":"shop","name":"Shop"}}}' || echo '{"error":{"code":"X","message":"${3:-signed out}"}}' >&2; exit $2; }
exit 9
CLI
  chmod +x "$TMP/bin/blocofy"
}
export PATH="$TMP/bin:$PATH"

for extra in "" "--site-slug shop"; do
  site='<site>'; [ -z "$extra" ] || site=shop
  # shellcheck disable=SC2086
  out=$(bash "$KIT/setup.sh" --site-folder "$TMP/new" --agent codex $extra 2>&1); code=$?
  check "setup.sh --site-folder $extra points at the CLI" 64 "$code" "$out" "npx @blocofy/cli@latest agent setup $TMP/new --site $site --agent codex"
  [ ! -e "$TMP/new" ] || { echo "✗ setup.sh created the folder"; fail=1; }
done

out=$(bash "$KIT/setup.sh" --site-folder "$TMP/my site" --agent codex 2>&1); code=$?
check "setup.sh quotes a folder with a space" 64 "$code" "$out" 'agent setup [^ ]*/my\\ site --site'
fake_cli 0.18.3 0; out=$(bash "$KIT/setup.sh" --agent codex 2>&1); code=$?
check "setup.sh reports an old CLI as missing" 2 "$code" "$out" 'MISSING .*0\.19.*0\.18\.3' 'ok +blocofy CLI'
fake_cli 0.19.0 0; out=$(bash "$KIT/setup.sh" --agent codex 2>&1); code=$?
check "setup.sh accepts CLI 0.19.0" 0 "$code" "$out" 'ok +blocofy CLI 0\.19\.0'
mkdir -p "$TMP/nogit/scripts"; cp "$KIT/scripts/keyless-lint.sh" "$TMP/nogit/scripts/"
out=$(LC_ALL=C bash "$TMP/nogit/scripts/keyless-lint.sh" 2>&1); code=$?
check "keyless-lint.sh fails outside a git checkout" 128 "$code" "$out" 'not a git repository' 'clean'

fake_cli 0.19.0 1
mkdir "$TMP/empty"; out=$(cd "$TMP/empty" && bash "$DOCTOR" 2>&1); code=$?
check "doctor.sh in an empty folder" 1 "$code" "$out" '✗ .*\.blocofy/project\.json'
check "doctor.sh names the missing MCP file" 1 "$code" "$out" '⚠ .*\.mcp\.json'

fake_cli 0.19.0 0
S="$TMP/site"; mkdir -p "$S/.blocofy"
echo '{"site_id":"s1","site_slug":"shop","platform_origin":"https://app.blocofy.com"}' > "$S/.blocofy/project.json"
mcp() { printf '{"mcpServers":{"blocofy":{"type":"http","url":"https://app.blocofy.com/mcp/%s"%s}}}\n' "$1" "${2:-}" > "$S/.mcp.json"; }
run() { out=$(cd "$S" && bash "$DOCTOR" 2>&1); code=$?; }
run
check "doctor.sh passes when the agent keeps MCP servers outside the folder" 0 "$code" "$out" '⚠ .*Windsurf'
mcp shop; run
check "doctor.sh in a connected folder" 0 "$code" "$out" 'DOCTOR: OK' '⚠'
check "doctor.sh says it cannot see the MCP sign-in" 0 "$code" "$out" 'get_site'
export BLOCOFY_API_TOKEN=CANARY; run; unset BLOCOFY_API_TOKEN
check "doctor.sh names an old variable, never its value" 0 "$code" "$out" '⚠ .*BLOCOFY_API_TOKEN' 'CANARY'
echo 'BLOCOFY_CLI_TOKEN=CANARY' > "$S/.env.local"; run; rm "$S/.env.local"
check "doctor.sh names an old .env.local entry, never its value" 0 "$code" "$out" '⚠ .*BLOCOFY_CLI_TOKEN' 'CANARY'
mcp shop ',"headers":{"Authorization":"Bearer CANARY"}'; run
check "doctor.sh warns about a key-based connection" 0 "$code" "$out" '⚠ .*key-based' 'CANARY'
check "doctor.sh says the key field may belong to another server" 0 "$code" "$out" '⚠ .*another server'
mcp shop ',"headers":{"Authorization":"Bearer blcf_live_CANARY"}'; run
check "doctor.sh reports a real key in the file, never its value" 0 "$code" "$out" '⚠ .*real key' 'CANARY'
mcp shop-other; run
check "doctor.sh refuses another site's address" 1 "$code" "$out" '✗ .*\.mcp\.json'
mcp shop; fake_cli 0.18.3 0; run
check "doctor.sh refuses an old CLI" 1 "$code" "$out" '✗ .*0\.19\.0'
fake_cli 0.19.0 1; run
check "doctor.sh reports a missing sign-in" 1 "$code" "$out" '✗ .*signed out.*agent setup'
fake_cli 0.19.0 1 "fetch failed"; run
check "doctor.sh shows the CLI's own reason and names the network" 1 "$code" "$out" '✗ .*fetch failed.*network'
export BLOCOFY_CONTEXT=CANARY; run; unset BLOCOFY_CONTEXT
check "doctor.sh names the old variable as the likely cause" 1 "$code" "$out" '✗ .*BLOCOFY_CONTEXT' 'CANARY|agent setup'


for f in "$KIT"/plugins/agency-kit/skills/blocofy-platform/assets/site-template/mcp/*.{json,jsonc,toml}; do
  ! grep -qiE 'headers|bearer|oauth|_TOKEN' "$f" || { echo "✗ template still holds a key field: $f"; fail=1; }
done
[ "$fail" -eq 0 ] && echo "✓ setup tests pass" || { echo "✗ setup tests FAILED"; exit 1; }
