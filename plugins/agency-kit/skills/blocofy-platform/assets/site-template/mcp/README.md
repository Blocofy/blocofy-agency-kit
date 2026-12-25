# Blocofy connection files

One file per agent. Copy yours into the site folder under the name below. If
that file already exists, add the `blocofy` entry to it by hand. Full
reference: the kit README, "Connect a site".

| Your agent | Copy this file | To this path in the site folder |
|---|---|---|
| Claude Code, Copilot CLI | `claude-code--copilot.mcp.json` | `.mcp.json` |
| Codex CLI | `codex.config.toml` | `.codex/config.toml` |
| Gemini CLI | `gemini.settings.json` | `.gemini/settings.json` |
| Cursor | `cursor.mcp.json` | `.cursor/mcp.json` |
| OpenCode | `opencode.jsonc` | `opencode.jsonc` |
| Amp | `amp.settings.json` | `.amp/settings.json` |

- `npx @blocofy/cli@latest agent setup <folder> --site <site> --agent <agent>` writes
  the right file for you. These copies are for doing it by hand.
- The address is per site: replace `__SITE_SLUG__` with the first part of the
  site's `.myblocofy.com` address. Restart the agent afterwards.
- The files hold only an address. The agent signs in through the browser, so
  never add a key or a header.
- OpenCode reads servers directly under `mcp`. If it answers "Invalid input
  mcp.servers", your file still has the older kit's shape: use this one.
