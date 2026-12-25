---
name: blocofy-platform
description: Use when touching a Blocofy site through its MCP tools or CLI (TR - Blocofy, tema, taslak, yayınla, sayfa belgesi, medya yükle) - before any write, when choosing between them, when a call is refused, and when deciding whether a change needs a person's approval (tema push, tema çalışması, sayfa belgesi, medya yükleme, taslak/canlı tema, preview, publish, koleksiyon/kayıt CRUD).
compatibility: Needs a Blocofy site, a site folder connected with `blocofy agent setup`, the blocofy MCP server and the blocofy CLI 0.19+ (Node 22.20+), bash and network access. Written for any Agent Skills client; tested in Claude Code.
---

# Blocofy Platform Operations

Single source of truth for **how to touch Blocofy**. Other skills link here;
never re-derive these mechanics.

## Terms

- **Site folder**: the one folder connected to this site. It holds
  `.blocofy/project.json`, the agent's MCP config, `AGENTS.md` (or `CLAUDE.md`), `.blocofy-build/` and the
  theme. The agent is started there and every command is run from there.
- **`<skill-dir>`**: the folder this SKILL.md was loaded from. Your agent shows
  it when it loads the skill; if it does not, find it with
  `find ~ . -maxdepth 6 -type d -name blocofy-platform -path '*skills*' 2>/dev/null | head -1`.
  Scripts are always run through the interpreter:
  `bash <skill-dir>/scripts/…`.
- **Other skills** are named plainly ("load the `blocofy-qa` skill"); some
  agents show a prefix, for example `agency-kit:blocofy-qa` in Claude Code.
- **MCP tools**: "`site_status` (MCP)" means the `site_status` tool of the
  MCP server registered as `blocofy`. Agents prefix tool names differently,
  so match on the bare tool name.

## Theme changes: drafts are free, live goes through one door

An agent never changes what visitors see on its own. A person approves after
seeing a preview. This applies to every theme change (files, settings,
appearance, sections), small fixes included.

**Channel rule: theme files and local images go through the CLI; everything
else goes through MCP.** Both are signed in through the browser. The work is
started over MCP and the CLI pushes files into it.

Every theme change, in this order:

1. `list_theme_works` (MCP). A matching open work that is not `stale`: `resume_theme_work`, and
   do not ask anyone to sign in again, because a new sign-in cannot reach a
   work an earlier one started. Never pick a work by name.
2. No matching work: **ask before starting one**, "When you approved the MCP
   sign-in, was Yayınla (Publish) ticked under Sayfalar (Pages)?" If not, or if
   the person is unsure, have them sign the agent in again now; later it costs
   the whole work. Do not renew the sign-in while another work is open or
   waiting for approval: finish or cancel that one first. Which boxes: `references/auth-tokens.md`. Then
   `start_theme_work` with an `idempotency_key`. Record `work.id` (`wk_…`) and
   `work.theme`.
3. `blocofy theme work resume <wk_…>` saves the work in this folder.
4. Files: `blocofy theme push theme --draft --work <wk_…> --prune --dry-run`,
   read the plan, then the same command without `--dry-run`. A work starts as
   a copy of the live theme; `--prune` removes the files your folder does not
   have, **from the work's copy only**. The live theme does not change. For a
   change to an existing theme or a resumed work, make sure the folder holds
   the **work's** current files first (`references/themes-instances.md`);
   otherwise the push overwrites newer files and `--prune` drops the rest.
5. `blocofy theme dev theme` shows the draft locally. **It also writes your
   local theme files into the work, at start and on every save**: do step 4's
   folder check first, and stop it before you give the preview link. To look
   without writing: `blocofy theme dev theme --no-sync --instance <work.theme>`.
6. Pages, over MCP, in the work's theme: `create_page` with
   `theme_instance: <work.theme>`, `update_page`, then `publish_page`
   (visitors see nothing yet). The work also holds copies of the live pages:
   update the copy that has the same URL instead of creating a second one. Set
   a copy that has no place on the new site to
   `update_page { id, status: "draft" }`.
7. **Page check before approval:** walk `list_pages` to the end (below). Every
   page of the work's theme is published with nothing pending, except the ones
   you set to draft in step 6. Give the person that list: those pages close
   when the work goes live. A page left draft by accident goes live empty.
8. Give the preview link **after the last file and page change**:
   `create_preview_link` with `instance: <work.theme>` and a `page`, or
   `kind: "browse"` for the whole site (§3).
9. When the person says it is good: `request_publish_approval` and give them
   the approval link. If they told you in their own words to put it live,
   `publish_approved_work` with that exact sentence; it publishes only where
   the site owner allowed that, otherwise it returns the approval link too. On
   `content_changed` the work changed after the preview: give a new link and
   ask again. Links you open for your own checks count as shown too, so
   Blocofy cannot catch this case for you: if anything changed since the link
   the person looked at, send a new one and wait for a new sentence.
10. Say "live" only after `get_publish_status` says `published`, then run the
    post-publish smoke (`blocofy-qa`).

| Situation | Do |
|---|---|
| Small fix (one file, one setting) | Same flow. There is no shortcut. |
| A change is wanted after approval was requested | The work is sealed and refuses writes. `reopen_theme_work { work_id, expected_state_version }` (the `state_version` from `get_theme_work`), make the change, give a **new** preview link, request approval again. The old approval link stops working. |
| `work_stale`, or a work that comes back with `stale: true` | Start a new work and re-apply the change. Never force the old one. |
| The MCP connection was renewed (sign-in ended, or a permission was missing) | The old work is out of reach. Start a new work, push the files again (step 4's folder check applies), then redo the header and footer sections, the theme settings and the pages. The person closes the old work in the panel. |
| `work_forbidden` on a CLI push | The CLI sign-in is another person's, the MCP sign-in that started the work has ended (row above), or a key or the panel started it. No command shows the person: ask which Blocofy account they used for each sign-in. Have the same person sign in to both, or start a new work over MCP. |
| No shell (a chat app) | Write theme files one by one with `write_theme_asset` into `work.theme`. Tell the person it is slow and that a full theme is better built from a folder. Local images cannot be sent this way: `upload_media` takes a public URL or a file attached to the chat. |
| `publish_theme`, `deploy_theme`, `apply_release`, live `update_appearance`, `update_theme_settings` with `allow_live`, `blocofy theme push --live`, `blocofy theme publish` | Never on your own initiative, even if the sign-in allows it. They belong to a person in the panel or an owner-named CI job. |

**Page check.** Call `list_pages { includeTemplates: true, limit: 100, page: 1 }`,
then the next page until you have read `meta.total_count` rows; the list covers
every theme of the site and has no theme filter. Keep the rows whose
`theme_instance` is `work.theme`. A row is unfinished when `status` is not
`published` **or** `has_unpublished_changes` is true; check both, a draft can
report false for the second. One answer of 100 rows is about 80 KB: note the
work's rows and move on.

## Writes outside a theme work: the agent is the stop

Collection entries, collection schemas, menus, site settings, forms, the SEO
fields and publish state of pages in the live theme, and every delete take
effect when the request returns. The platform shows no preview and asks no
one. Before any of them: tell the human what changes, where it shows, that it
is live on save, and how it is undone; then wait for a yes that names that
write. Table and wording: `references/live-writes.md`.

## 0. Access (read this first, every session)

Access is by browser sign-in, once for the CLI and once for MCP. There is no
key to ask for, store or load.

- Run `bash <skill-dir>/scripts/doctor.sh` from the site folder at the start
  of a build (Phase 0 gate). Then call `get_site` (MCP) and check that both
  name the same site. Read that name back to the person before any write.
- The folder is not connected, or the CLI is signed out: ask the person to run
  `npx @blocofy/cli@latest agent setup . --site <site> --agent <agent>` in their own
  terminal. It opens the browser. MCP is signed out: ask them to sign the
  agent in again (how, per agent: kit README, "Connect a site").
- Never ask for a key, a token or a sign-in code, and never work around a
  missing sign-in. If the person offers a key, decline it.
- The CLI takes the site from `.blocofy/project.json`. `BLOCOFY_*` variables in
  the terminal, left from the old setup, conflict with it and the CLI refuses
  to run (`TARGET_CONTEXT_CONFLICT`); the doctor names them.
- A site folder uses the site's own MCP address (`/mcp/<slug>`). If the
  `blocofy` tools you have ask for a `site` argument or offer `list_sites`,
  you are on the account address (`mcp.blocofy.com/mcp`): name the site in
  every call and follow `references/auth-tokens.md`, "Two MCP addresses".

## 1. Operation → channel matrix

Channels: **MCP** (tools of the server registered as `blocofy`; see Terms) and
**CLI** (`blocofy`). Verify dates show when a row was last confirmed.

| Operation | Channel | Why / trap | Verified |
|---|---|---|---|
| Read docs, site DNA, status, readiness | MCP | read-only, reliable | 2026-07 |
| Site DNA update | MCP | `update_site_dna`. A record that is not empty is a write with no preview → `references/live-writes.md` | 2026-11 |
| Theme files push/pull/dev | CLI | into a theme work with `--draft --work <wk_…>` (flow above); going live is the approval flow, not `theme publish` | 2026-12-24 |
| Single theme file without a shell | MCP | `write_theme_asset {instance, path, content}`: Liquid without extension (`section/XyHero`), assets with it (`asset/theme.css`); read `warnings` in the answer | 2026-12 |
| Theme settings of the draft | MCP | `update_theme_settings` with `instance: <work.theme>`, never `allow_live` | 2026-12 |
| Local images, video, PDF | CLI | `blocofy media upload <file…>`. **The file is public at once.** → `references/media.md` | 2026-12-24 |
| Image already on the web, or attached to the chat | MCP | `upload_media`, with `alt` | 2026-12 |
| Draft preview link | MCP | `create_preview_link`: `instance`, `page` or `kind: "browse"`, `ttl_seconds` → §3 | 2026-12 |
| Look at the live site, also behind a site password | MCP | `get_live_site_link`, optional `path`; read permission is enough, 15 minutes, no drafts → `blocofy-qa`, "The live site" | 2026-12-25 |
| Page **document** create/update | MCP | `create_page` / `update_page` with `document` as an object. Send `document` on its own, SEO and other fields in a second call → `references/pages-documents.md` | 2026-12-24 (`update_page`) |
| Page publish / unpublish | MCP | `publish_page {id, confirm: true}`; `update_page {id, status: "draft"}`. In the live theme both are live writes → `references/live-writes.md`. No tool deletes a page: the person does it in the panel | 2026-12-24 |
| Chrome (header/footer) | MCP | `add_chrome_section`, `update_chrome_section`, `remove_chrome_section`. `position: 0` in the add call puts a section first; without it the section goes to the end. **Every block needs a stable `id`.** → `references/themes-instances.md` | 2026-12-24 |
| Collections / entries CRUD | MCP | `update_collection` `field_schema` is **replace-on-save**: read, merge, send the FULL list. Read an entry before changing its `data` and send all of it. Media-library URLs in `data` come back as media ids → `references/binding.md`. Published entries and schema changes are live on save → `references/live-writes.md` | 2026-12 |

## 2. Core model (why drafts are safe)

- A site has one **live** theme instance and a limited number of drafts (a
  count on some sites, a storage allowance on others; the refusal names the
  limit, for example `quota_exceeded`. Do not retry it: tell the human, who
  decides what to delete). Creating a
  draft also clones the page set; **pages are bound to a theme instance**
  (`theme_instance` on the page, not PATCHable).
- Renderer serves only pages whose instance == live pointer. So: publishing
  pages *inside a draft instance* is invisible to visitors — build freely there.
- Publishing a theme swaps the live pointer atomically (files + pages + settings).
  The server refuses to publish an instance with no pages. Each page then shows
  its own **published** revision: a page still draft, or with unpublished
  changes, inside the work goes live empty or stale (seen 2026-11-30): do the
  page check at the top before asking for approval.
- Editing the LIVE instance (chrome, assets) requires explicit `allow_live` —
  an agent does not do this; it goes through a theme work and a person's
  approval (table at the top).

## 3. Preview

The CLI signed preview (`theme dev` Preview URL, `?preview=<jwt>`) is
**retired on the server** (verified 2026-10-31). Draft preview is now a
per-page link:

```text
create_preview_link { "instance": "<work.theme>", "page": "<page handle>" }
create_preview_link { "instance": "<work.theme>", "kind": "browse", "start": "<page handle>" }
list_preview_links · revoke_preview_link { "id": "<link id>", "confirm": true }
```

- **Page link**: one page, 24h by default (`ttl_seconds` up to 7 days).
  Navigating to another route from it shows live content. **Browse link**: the
  person can move between the draft's pages; 1h by default, up to 30 days.
  1h is short for a review: set `ttl_seconds` to the days the person needs.
- The `url` is returned **once** — store it under `.blocofy-build/session/`.
  Anyone with the link can open the draft: check that `.gitignore` has that
  folder, and add the line if it is missing.
- After expiry or revoke the link **silently serves live content** — check
  link age before debugging "my changes vanished".
- A link shows the theme files and theme settings as they were when a link
  for that theme was last created. After any `theme push` or theme-settings
  change, create one new link: per the platform docs that also brings the
  theme's older links up to date. Page content is read fresh on every open.
- No link for a theme with files still in draft state, or for dynamic
  template pages; max 50 active links per site.
- **Dynamic template pages** (collection detail routes): run
  `blocofy theme dev <dir>` (it writes into the work: step 5 at the top). It
  serves your local files with the draft's saved content on `127.0.0.1`, collection detail pages included. It never
  shows the live site and forms are not submitted from it.
- Collection lists on a link show only **published** entries (draft/scheduled
  entries appear only in the editor preview). While the site itself is in
  draft or maintenance status, links don't show the draft.

## 4. References (load on demand)

| File | Content |
|---|---|
| `references/auth-tokens.md` | the two browser sign-ins, what each may do, the two MCP addresses, preview-link lifecycle |
| `references/api-transport.md` | error codes, which calls are safe to repeat |
| `references/pages-documents.md` | PageDocument v2 shape, document-on-its-own rule, publish/trash lifecycle |
| `references/themes-instances.md` | draft/live model, instance-page binding, chrome endpoints, publish flow |
| `references/media.md` | upload recipe, allowed files, CDN URL pattern, first-resize 502 retry + cache warm |
| `references/live-writes.md` | writes with no preview: what they are, the four-line stop, what needs no stop |
| `references/binding.md` | `{"$bind": "entry.data.x"}`, `entries[key]` in Liquid, smart views (`views[key]`) for rule-based lists, relation `where` filter, bindable schema types |

## 5. Script

- `bash <skill-dir>/scripts/doctor.sh`, from the site folder: checks the CLI
  version and sign-in, the folder's site and the MCP address in the agent's
  config, and names leftovers of the old key-based setup without printing their
  values. Reads only. Exit 0 = ready.
