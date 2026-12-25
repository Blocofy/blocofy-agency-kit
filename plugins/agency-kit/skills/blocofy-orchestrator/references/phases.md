# Phase details

Common frame per phase: read input artifacts fresh from disk → load the
named skill(s) → capture step → verify exit gate → update STATE.md →
one-paragraph report to the human.

## When `site-build-method` calls this orchestrator

On the prototype-first route the method has already done discovery, concept
and sign-off. Phases 1–3 here do not repeat them: write `brief.md`,
`design-dna.json` and `content-model.json` from the method's `capture-map.md`,
run each phase's gate on the result, and quote the client's pick from the
method's sign-off file in `decisions[0]`. The direction board and the home
comp are not rebuilt: the signed-off prototype is the approved comp. Write
`scenes[]` from the prototype's home page as it was signed off. The comp
lines of the Phase 2 gate (the bar score, the `scenes[]` count and ground
rules) do not reopen a sign-off; note any shortfall in NOTES.md and tell the
person. Phases 0 and 4–7 run as written, and wherever they say "the approved
comp" or `.blocofy-build/concept/comp/`, read the signed-off prototype.

## Phase 0 — Bootstrap

- From the site folder run
  `bash <skill-dir>/../blocofy-platform/scripts/doctor.sh` (CLI, sign-in, folder, MCP address;
  `<skill-dir>`: `SKILL.md`, Terms).
  Then call `get_site` (MCP). Both must name the same site: read that name back to the human
  and get a yes that it is the right site before anything is written. If the
  doctor fails, or the tools of the `blocofy` MCP server are not available, stop: show the
  output and point the human at the kit README, "Connect a site". Do not
  work around a missing sign-in and do not ask for a key.
- `list_theme_works` (MCP) first. Only when there is no open work to resume:
  ask whether Yayınla was ticked under Sayfalar (Pages) when the MCP sign-in
  was approved (`blocofy-platform`, top flow, step 2). If not, it is renewed
  now, before a theme work exists. Never renew it while a work is open.
- `blocofy` MCP server: `read_site_dna` (brand truth), `site_status`
  (instances, page split).
- Check that the five sibling kit skills are present (`SKILL.md`, Terms).
- Check whether the GSAP skills are available. Missing → tell the person:
  `npx skills add greensock/gsap-skills` (Claude Code:
  `claude plugin install gsap-skills@gsap-skills`). Not a blocker: without
  them, use GSAP's own documentation. Phases 1 and 2 have no skill
  prerequisite.
- Prepare the folder (`SKILL.md`, Step 0) and write STATE.md.
- **Theme provenance gate** (SKILL.md): decide continue / takeover /
  greenfield from STATE.md + `blocofy status`; write `themeOrigin` into
  STATE.md. Greenfield explicitly means: skeleton copy, NOT a pull of the
  platform default.
- Pass on the doctor's warnings about leftovers of the old key-based setup.

## Phase 1 — Brief & discovery

Two routes:
- **Reference route** (user supplied site URL(s)): run the recon in
  `reference-recon.md` (structure, tech signals, section rhythm, type,
  colour, screenshots). The output feeds analysis — the build is original
  code, copy and assets, and paid templates/themes must be flagged for
  licensing before anything ships. No external skill is required.
- **Greenfield route**: guided brief — site kind (corporate presence,
  catalogue, lead tool, or a mix, and which company sections it needs),
  the vector logo and brand colours, business lines, audience, competitors,
  page inventory, tone, constraints. Real facts only; unknowns become
  questions, not assumptions.
If the client has no usable identity (no vector logo, no settled colours),
creating one is a separate engagement: record `identity: pending` in
STATE.md, say so to the person, and Phase 2 waits until the approved
identity files are in the site folder. The concept is never drawn around a
placeholder logo.
Write `brief.md`: sitemap, per-page purpose, references, known real content
sources (existing site to migrate? client assets?).

## Phase 2 — Concept / design DNA

Full procedure, tables and gate: `concept-process.md`. In short:

- Give each specialist brief (art direction always) to a separate agent
  (`SKILL.md`, Terms) together with `brief.md`. The
  art-direction specialist returns the design read and the three dials. Their
  output is input to the board, not the concept itself. No external design
  skill is required.
- Read `creative-direction.md` first: where the idea comes from with no
  reference, the taste pairs, what every direction defines, the bar.
- **Concept budget:** open the spend gate in this phase, once, for the board
  and the comp together (`blocofy-media` ground rule 2). Do not plan a
  concept round around "no new spend".
- **Direction board and home comp:** a complete static home page for the
  recommended direction (all scenes, real copy, produced imagery, motion
  live) plus one or two alternatives as first screen and scene strip. The
  client picks in words. A first screen alone, or a written description, is
  never shown for approval.
- **Coverage matrix:** how the picked concept shows on every surface (header,
  inner page heads, hover, forms, footer, 404, share image, covers).
- **Capture step (orchestrator's own duty):** translate into
  `design-dna.json` per the v2 contract — palette with roles + on-accent
  color, type trio, shape/layout, signature element, motion policy,
  `visual_language` (concept, vocabulary, families), first `decisions[]`
  entries, section vocabulary sketch.
- **Family boards** per asset family (`blocofy-media` `asset-system.md`);
  each client pick becomes that family's `style_ref`.
- **Independent review** by a separate agent that did not work on the
  concept (`SKILL.md`, Terms). Record in STATE.md whether the review was
  independent.
- Sync a human-readable summary into the server Site DNA (`update_site_dna`, MCP) so the concept survives machines.
  If the server record is not empty, show the human what would be replaced
  and wait for a yes (`blocofy-platform` `references/live-writes.md`).
- Gate: `concept-process.md` → Gate.

**Revision:** when the client changes direction later (any phase), reopen
Phase 2 for the affected fields only: `decisions[]` entry with their words,
DNA fields updated, `meta.revision` raised, in the same turn. A new area that
should be "like" an approved one follows `concept-process.md` → New area.

## Phase 3 — Content model

- From brief + DNA section sketch, decide each section's data source:
  static settings, a collection (the contract's `fields`, sent to the
  platform as `field_schema`), a form, or globals.
- Design collections editor-first (labels, field types, content_page routes).
- Write `content-model.json`; create/patch collections over MCP
  (`create_collection`, `update_collection`; full-schema replace rule!). A new collection is safe to create. Changing
  an existing collection's schema, a menu the live theme uses, a form or a
  site setting is a write with no preview: use the stop in `blocofy-platform`
  `references/live-writes.md`. Gate: no section left with "TBD" data source.

## Phase 4 — Theme build

- Every theme write goes into a **theme work** (`blocofy-platform` SKILL.md,
  top table). Resume the work recorded in STATE.md, or start one and record
  its handle (`wk_…`) there. A work starts as a private copy of the live
  theme and is what the human approves in Phase 7.
- Honor `themeOrigin` from STATE.md:
  - `skeleton` → fresh local dir from theme-kit skeleton, pushed into the
    work with `blocofy theme push theme --draft --work <wk_…> --prune`. Run it
    with `--dry-run` first: it lists what is created, updated and removed.
    `--prune` removes the old theme's files from the work's copy only.
  - `existing:<handle>` → work in the recorded theme dir (pull that theme
    if missing locally) and push into the work the same way.
- Load the `blocofy-theme-kit` skill: tokens from DNA → port the approved
  home comp scene by scene, each with its motion and its real copy and
  media → chrome + aliases → cross-scene motion pass (consult the GSAP
  skills when installed, otherwise GSAP's documentation).
- Verify through preview links of the work (platform SKILL §3), regenerated
  after each push or settings change. Collection detail pages have no
  preview link: check them in `blocofy theme dev`, which serves the draft
  locally.
- Gate: per-section checklist green on preview (collection detail routes in
  `theme dev`); the home page on the preview matches the approved comp with
  real copy, real media and motion, and has zero placeholders; zero unknown
  sections on the draft's page routes.

## Phase 5 — Content & media

- The home page already carries its real content from Phase 4; this phase
  covers the inner pages, entries and remaining media.
- Page documents for the work's own page copies, over MCP (platform
  pages-documents.md; the document goes on its own). Copies with no place on
  the new site are set to draft and listed for the human.
- Real copy from brief sources; migrate existing client content where owned.
- `blocofy-media` set list per family (from content, `asset-system.md`) →
  generate → register in `media-registry.json` → upload
  (`blocofy media upload`) → wire CDN URLs.
- Gate: grep for placeholder markers returns nothing; every media URL is
  on the site's CDN.

## Phase 6 — QA

- Load the `blocofy-qa` skill: page sweep (all routes), interaction sweep, responsive
  sweep, reduced-motion pass. Fix-and-rerun until green.
- Write the QA report section into `.blocofy-build/NOTES.md`.

## Phase 7 — Publish & retro

- Present the readiness checklist result, the preview link (created after the
  last change) and the list of pages that will close.
- Go live through the platform approval flow (`blocofy-platform`, theme works):
  request approval and give the user the approval link, or pass on their own
  words as that flow describes (step 9). A person approves either way.
  The agent never runs `theme publish`, `publish_theme` or `apply_release`
  itself. Smoke the live domain only after the work is `published`.
- Retro: append lessons to `.blocofy-build/NOTES.md`; ask which lessons should be
  promoted to the kit repo (PR) — client-specific details stay behind.
