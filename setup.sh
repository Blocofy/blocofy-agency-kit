#!/usr/bin/env bash
# Blocofy Agency Kit setup helper.
#
#   bash setup.sh --agent <name> [--run] [--source <repo-or-folder>]
#       Checks the prerequisites and helps install the skills.
#       claude-code: installs the two Claude Code plugins.
#       Any other agent: prints the universal installer command (npx skills)
#       and runs it only if --run is also given.
#
#   bash setup.sh --site-folder <dir> --agent <name>
#       Prepares nothing any more: prints the command that connects <dir> to a
#       site with a browser sign-in, and exits 64.
#
# Without --agent the script assumes claude-code and says so.
# It installs no packages and edits no shell or system file: for everything
# that is missing it prints where to get it.
# Safe to re-run. Needs bash (macOS, Linux, Git Bash or WSL on Windows).
#
# Exit codes: 0 done, nothing missing. 1 a step failed. 2 a prerequisite is
# missing. 64 wrong arguments.
set -uo pipefail

usage() {
  cat <<'TXT'
Usage:
  bash setup.sh --agent <name> [--run] [--source <repo-or-folder>]
  bash setup.sh --help

Options:
  --agent <name>       Your agent. If left out, claude-code is assumed.
                       Known names: claude-code, codex, gemini-cli, copilot,
                       cursor, opencode, amp, windsurf. Another name is passed
                       to the universal installer as it is.
  --run                For agents other than claude-code: run the printed
                       "npx skills add" commands instead of only printing them.
  --source <src>       Install from this GitHub repository or local folder.
                       Default: the folder this script is in.

To connect a folder to a site:
  npx @blocofy/cli@latest agent setup <folder> --site <site> --agent <name>

Exit codes: 0 done, 1 a step failed, 2 a prerequisite is missing, 64 wrong arguments.
TXT
}

say()  { printf '\n%s\n' "$*"; }
ok()   { printf '  ok       %s\n' "$*"; }
miss() { printf '  MISSING  %s\n' "$*"; missing=$((missing + 1)); }
have() { command -v "$1" >/dev/null 2>&1; }
bad_args() { printf 'setup.sh: %s\n\n' "$*" >&2; usage >&2; exit 64; }
missing=0
failed=0

AGENT=""
AGENT_GIVEN=0
RUN=0
SOURCE_ARG=""
SITE_FOLDER=""
SITE_MODE=0
SITE_SLUG=""
while [ $# -gt 0 ]; do
  case "$1" in
    --agent)        [ $# -ge 2 ] || bad_args "--agent needs a name";          AGENT="$2"; AGENT_GIVEN=1; shift 2 ;;
    --agent=*)      AGENT="${1#*=}"; AGENT_GIVEN=1; shift ;;
    --source)       [ $# -ge 2 ] || bad_args "--source needs a value";        SOURCE_ARG="$2"; shift 2 ;;
    --source=*)     SOURCE_ARG="${1#*=}"; shift ;;
    --site-folder)  [ $# -ge 2 ] || bad_args "--site-folder needs a folder";  SITE_FOLDER="$2"; SITE_MODE=1; shift 2 ;;
    --site-folder=*) SITE_FOLDER="${1#*=}"; SITE_MODE=1; shift ;;
    --site-slug)    [ $# -ge 2 ] || bad_args "--site-slug needs a value";     SITE_SLUG="$2"; shift 2 ;;
    --site-slug=*)  SITE_SLUG="${1#*=}"; shift ;;
    --run)          RUN=1; shift ;;
    -h|--help)      usage; exit 0 ;;
    *)              bad_args "unknown argument: $1" ;;
  esac
done
if [ "$AGENT_GIVEN" -eq 1 ]; then
  [ -n "$AGENT" ] || bad_args "--agent needs a name"
  case "$AGENT" in -*) bad_args "--agent needs a name, got: $AGENT" ;; esac
else
  AGENT="claude-code"
fi

# One spelling per agent. The names on the right are the ones the universal
# installer (npx skills) uses.
case "$AGENT" in
  claude-code|claude)                 AGENT="claude-code" ;;
  codex|codex-cli)                    AGENT="codex" ;;
  gemini-cli|gemini)                  AGENT="gemini-cli" ;;
  copilot|copilot-cli|github-copilot) AGENT="github-copilot" ;;
  windsurf|devin)                     AGENT="windsurf" ;;
esac

if [ "$SITE_MODE" -eq 1 ]; then
  printf 'setup.sh no longer prepares a site folder. Nothing was written. Run this in your own terminal:\n' >&2
  [ -z "$SITE_FOLDER" ] || SITE_FOLDER="$(printf '%q' "$SITE_FOLDER")"
  printf '  npx @blocofy/cli@latest agent setup %s --site %s --agent %s\n' "${SITE_FOLDER:-<folder>}" "${SITE_SLUG:-<site>}" "$AGENT" >&2
  printf 'It opens the browser to sign you in and asks for no key.\n' >&2
  exit 64
fi

if [ "$AGENT_GIVEN" -eq 1 ]; then
  printf 'Agent: %s\n' "$AGENT"
else
  printf 'No --agent given: assuming claude-code. For another agent add --agent <name> (see --help).\n'
fi

# A copy of the kit next to this script installs from that folder; otherwise
# the public GitHub repository is used.
KIT_DIR="$(cd "$(dirname "$0")" && pwd)"
if [ -n "$SOURCE_ARG" ]; then SOURCE="$SOURCE_ARG"
elif [ -f "$KIT_DIR/.claude-plugin/marketplace.json" ]; then SOURCE="$KIT_DIR"
else SOURCE="Blocofy/blocofy-agency-kit"; fi

# One Node requirement for everything: the universal installer needs 22.20,
# and that also covers the Blocofy CLI and the QA scripts.
node_ok() {
  have node && node -e 'const [a,b]=process.versions.node.split(".").map(Number); process.exit(a>22||(a===22&&b>=20)?0:1)' 2>/dev/null
}

# -------------------------------------------------------------------- install
if [ "$AGENT" = "claude-code" ]; then
  [ "$RUN" -eq 0 ] || printf '\nNote: --run has no effect for claude-code; the plugins are installed either way.\n'
  say "1/3  Claude Code plugins (source: $SOURCE)"
  if ! have claude; then
    miss "claude CLI: install Claude Code first, https://claude.com/claude-code"
    failed=1
  else
    plugin_step() { # label, command...
      local label="$1"; shift
      local out
      if out="$("$@" 2>&1)"; then ok "$label"
      elif printf '%s' "$out" | grep -qiE 'already (added|installed|on disk|at the latest)'; then ok "$label (already there)"
      else printf '  FAILED   %s\n%s\n' "$label" "$(printf '%s' "$out" | tail -3 | sed 's/^/           /')"; failed=1
      fi
    }
    plugin_step "marketplace blocofy"        claude plugin marketplace add "$SOURCE"
    plugin_step "marketplace up to date"     claude plugin marketplace update blocofy
    plugin_step "plugin agency-kit@blocofy"  claude plugin install agency-kit@blocofy
    plugin_step "plugin up to date"          claude plugin update agency-kit@blocofy
    plugin_step "marketplace gsap-skills"    claude plugin marketplace add greensock/gsap-skills
    plugin_step "plugin gsap-skills"         claude plugin install gsap-skills@gsap-skills
  fi
else
  say "1/3  Skills for $AGENT through the universal installer (source: $SOURCE)"
  printf '  The six skills, for your user account:\n'
  printf "    npx skills add %q --skill '*' -a %s -g -y\n" "$SOURCE" "$AGENT"
  printf '  Motion companion (optional):\n'
  printf "    npx skills add greensock/gsap-skills --skill '*' -a %s -g -y\n" "$AGENT"

  if [ "$RUN" -eq 1 ]; then
    if ! have npx; then
      printf '  FAILED   npx not found (it comes with Node.js): https://nodejs.org\n'; failed=1
    elif ! node_ok; then
      printf '  FAILED   the installer needs node 22.20 or newer: https://nodejs.org\n'; failed=1
    else
      run_step() { # label, command...
        local label="$1"; shift
        printf '  running  %s\n' "$label"
        if "$@"; then ok "$label"; else printf '  FAILED   %s\n' "$label"; failed=1; fi
      }
      run_step "agency-kit skills for $AGENT" npx skills add "$SOURCE" --skill '*' -a "$AGENT" -g -y
      if [ "$failed" -eq 0 ]; then
        run_step "gsap-skills for $AGENT"     npx skills add greensock/gsap-skills --skill '*' -a "$AGENT" -g -y
      fi
    fi
  else
    printf '  Not run. Run the commands yourself, or run this script again with --run.\n'
  fi
fi

say "2/3  Tools the skills call"
if node_ok; then
  ok "node $(node --version)"
elif have node; then
  miss "node 22.20 or newer (found $(node --version)), for the universal installer, the Blocofy CLI and the QA scripts: https://nodejs.org"
else
  miss "node 22.20 or newer, for the universal installer, the Blocofy CLI and the QA scripts: https://nodejs.org"
fi
have curl && ok "curl" || miss "curl: your OS package manager"
cli=""; ! have blocofy || cli="$(blocofy --version 2>/dev/null | grep -oE '[0-9]+\.[0-9]+\.[0-9]+' | head -1)"
if [ -n "$cli" ] && [ "$(printf '0.19.0\n%s\n' "$cli" | sort -t. -k1,1n -k2,2n -k3,3n | head -1)" = "0.19.0" ]; then ok "blocofy CLI $cli"
else miss "Blocofy CLI 0.19 or newer (found ${cli:-none}): npm i -g @blocofy/cli@latest"; fi

say "3/3  Per site (not done in this run)"
cat <<TXT
  One site is one folder. Connect it from your own terminal:
    npx @blocofy/cli@latest agent setup <folder> --site <site> --agent $AGENT
  It opens the browser to sign you in, writes the Blocofy address for your
  agent, and asks for no key.
  Full steps: README.md, "Connect a site".
  Optional: an image-generation MCP server.
TXT

if [ "$failed" -ne 0 ]; then say "RESULT: an install step failed, see FAILED and MISSING above."; exit 1; fi
if [ "$AGENT" != "claude-code" ] && [ "$RUN" -eq 0 ]; then
  if [ "$missing" -ne 0 ]; then say "RESULT: skills NOT installed by this script (commands printed under 1/3); $missing prerequisite(s) missing, see MISSING above."; exit 2; fi
  say "RESULT: tools ready. Skills NOT installed by this script: run the commands printed under 1/3, or add --run."
  exit 0
fi
if [ "$missing" -ne 0 ]; then say "RESULT: skills installed; $missing prerequisite(s) missing, see MISSING above."; exit 2; fi
say "RESULT: ready."
