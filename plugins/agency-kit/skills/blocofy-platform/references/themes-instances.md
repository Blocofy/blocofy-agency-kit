# Themes, instances and the draft→live flow

## Model

- One **live** instance + a limited number of drafts per site (see SKILL.md §2). Theme settings, chrome
  layouts and the page set are all **per instance**.
- Creating a draft clones the current pages into draft-owned copies. The
  renderer resolves `theme_instance == live_theme_instance` — so anything you
  publish *inside a draft instance* stays invisible to visitors.
- A page's `theme_instance` cannot be changed later. To stage content for a
  new theme, edit the draft instance's own page copies (list pages and match by
  `theme_instance` handle), never the live instance's pages.

## The default-theme trap

New sites ship with a platform default theme. `theme pull` exists to sync a
theme **we already own** — pulling the default and iterating on it anchors the
design to the default's structure and is the most common recurring mistake.
For any new creative build, start from the theme-kit skeleton and push it
into a theme work; the orchestrator's provenance gate
(continue / takeover / greenfield) decides which mode applies.

## Build flow (safe default)

```text
start_theme_work { intent, idempotency_key }                       MCP: wk_…, work.theme
blocofy theme work resume <wk_…>                                   saves the work in the folder
blocofy theme push theme --draft --work <wk_…> --prune --dry-run   what would change, nothing written
blocofy theme push theme --draft --work <wk_…> --prune             write into the work
blocofy theme dev theme                                            local view of the draft
pages, page check, preview link, approval                          MCP: order and rules in SKILL.md
```

A work is a private copy of the current live theme, so a brand-new theme and
a one-line fix use the same steps. It belongs to the MCP connection that
started it; the same person's CLI sign-in may write files into it. Going live
is the person's approval, never a CLI step by the agent.

**Changing an existing theme.** The folder must hold the whole theme before a
`--prune` push. If `theme/` is missing or old, pull the **work's** copy first:
`blocofy theme pull theme --instance <work.theme>`. Without `--instance` the
command reads the live theme, and pushing that into a resumed work undoes what
the work already holds. A pull overwrites local edits and leaves extra local
files in place, so commit first. Then read the `--dry-run` plan: files you did
not mean to remove must not be in it.

`blocofy theme push <dir> --draft --name "…"` without a work creates a "CLI
draft" that only a person can publish from the panel. It has no approval
link, so the kit does not use it.

- `theme dev` (CLI 0.18+) renders a **draft** theme locally: your local files
  plus that draft's saved pages, entries and settings, on `127.0.0.1` only.
  It never renders the live theme. Its old remote Preview URL is retired; to
  show a draft page to someone else, create a preview link (platform SKILL
  §3). Older CLI versions behave differently: check `blocofy --version`.
- For the person who does run it: `theme publish` has **no `--yes` flag**
  (only `push --live` / `push --instance <live handle>` take it). An agent
  runs neither — it requests approval on the theme work.
- CLI syncs `layout/ section/ block/ partial/ asset/ template/` +
  `config/settings_schema.json`. Pages and other config are cloud-side.

## Chrome (site-wide header/footer groups)

- Read: `list_chrome_sections {instance}`. Add: `add_chrome_section
  {instance, area: "header"|"footer", type, settings, blocks}`.
- **Order:** a new section goes to the end. To put it first, add it, read the
  section ids and the version with `list_chrome_sections`, then
  `update_chrome_section {instance, area, section_id, position: 0,
  expected_version}` (worked 2026-12-24; `position: 0` in the add call was
  ignored that day).
- `update_chrome_section` merges `settings` (a `null` key deletes it) and
  replaces `blocks` (**every block needs a stable `id`**, otherwise it is
  refused). `expected_version` rejects stale writes.
  `remove_chrome_section` removes one.
- **Add can fail for a blockless section** (2026-10-31). Don't block the build
  on it — use the platform fallback below.
- **Fallback:** an empty header/footer group renders `partial/header` /
  `partial/footer` (if the theme ships them) into `header_html` /
  `footer_html`. Keep the markup in one body partial rendered by both the
  chrome section and the fallback partial, so moving to chrome later changes
  nothing visible (theme-kit chrome pattern).
- The fallback renders only when the group is **empty**. Inherited legacy
  entries (rendered by silent alias sections) keep it non-empty and the header
  disappears → remove them (`remove_chrome_section`) first.
- New drafts inherit the live theme's chrome entries **by type name**. If your
  theme lacks those legacy types, visitors of a published theme would see
  "unknown section" boxes → ship silent alias sections (theme-kit).

## Publish gates

- Server refuses to publish an instance with no pages.
- The live site shows each page's **published** revision. A page that is draft,
  or has `has_unpublished_changes: true`, inside the work goes live empty or
  stale when the work is published, and fixing it afterwards is a live write
  that needs its own approval (seen 2026-11-30). Before
  `request_publish_approval`, do the page check in `SKILL.md`. Publishing pages
  of a draft theme needs no stop.
- `pages_split` (readiness) = published pages exist in more than one theme.
  Before go-live it is expected. After go-live it means the previous live
  theme still has published pages: list them; unpublishing or deleting them
  is a live write and the person's call. Until then record it as an accepted
  warning.
- Live-instance writes need `allow_live: true` and go site-wide instantly —
  an agent never sends them; use a theme work and request approval.
- Atomic multi-part release: `validate_release` (theme+pages+navigation) when a coordinated cutover is needed. Applying it
  (`apply_release`) is a person's step, not an agent's.
