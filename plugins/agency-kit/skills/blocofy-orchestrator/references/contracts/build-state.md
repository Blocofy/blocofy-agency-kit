# Contract: STATE.md (contractVersion 1)

Single writer: the orchestrator. Human-readable markdown so anyone can open it
and see where the build stands.

```markdown
# Build State — <site folder name>
contractVersion: 1
updated: YYYY-MM-DD HH:MM

## Target
- Theme work: <wk_… or "not started">   ← started over MCP; every theme write goes into it
- Draft theme instance: <handle of the work's theme, or "not created">
- Theme dir: theme/
- Pages that close when this goes live: <URLs shown to the human, or "none">
- themeOrigin: skeleton | existing:<handle>   ← provenance gate decision

## Phases
| # | Phase | Status | Artifact | Gate note |
|---|---|---|---|---|
| 0 | Bootstrap | done|active|pending | STATE.md | doctor OK @date |
| 1 | Brief | … | brief.md | … |
| 2 | Design DNA | … | design-dna.json | … |
| 3 | Content model | … | content-model.json | … |
| 4 | Theme build | … | draft <handle> | … |
| 5 | Content & media | … | pages/entries/media | … |
| 6 | QA | … | NOTES.md#qa | … |
| 7 | Publish | … | live | HUMAN APPROVAL: … |

## Open items
- …

## Live
- Live theme: <handle> (published YYYY-MM-DD, work wk_…)
- Build entry point: .blocofy-build/theme-src/build   ← the one command that regenerates theme/ and page documents

## Works
| Work | Theme | Started | Purpose | Status |
|---|---|---|---|---|
| wk_… | <handle> | YYYY-MM-DD | … | open | approval requested | published | abandoned |

## Log
- YYYY-MM-DD: <what changed, where, who approved>

## Session cache pointers (gitignored files, informational)
- preview links: .blocofy-build/session/ (check each link's expiry before trusting it)
```

Rules: bump `updated:` on every write. After launch, every change (a fix,
a new page, a price update) gets a Works row when it needs a theme work and
a Log line either way; STATE.md is how the next person or agent finds out
what is live. Past ~150 lines, move finished Works rows and old Log lines to
`.blocofy-build/STATE-archive.md` and keep a pointer. Statuses only move forward via gate checks; "done" requires the gate
note to name its evidence (date + what was verified). Reopening a phase
demotes every later phase to pending.
