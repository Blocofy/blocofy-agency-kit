---
name: blocofy-theme-kit
description: Use when writing or editing Blocofy theme files - layout, section, partial, asset in Liquid, CSS, JS (TR - tema yaz, section oluştur, bölüm ekle, tema iskeleti, üstbilgi, altbilgi, chrome, header footer; ASCII - section olustur, bolum ekle, ustbilgi, altbilgi) - starting a theme from the skeleton, adding or fixing a section or its {% schema %}, mapping design-dna.json to CSS tokens, header/footer chrome, fonts, motion, or a section's accessibility.
compatibility: Needs a site folder connected with `blocofy agent setup`, the blocofy CLI 0.19+ (Node 22.20+), curl and network access; reads .blocofy-build/design-dna.json written by blocofy-orchestrator. Written for any Agent Skills client; tested in Claude Code.
---

# Blocofy Theme Kit

How to write Blocofy themes with this kit. Input: `.blocofy-build/design-dna.json`
(contract owned by blocofy-orchestrator). Output: a theme directory pushed into
a theme work via `blocofy-platform` recipes.

Terms: the **site folder** is the one folder connected to this site, with
its `AGENTS.md` (or `CLAUDE.md`), `.blocofy-build/` and `theme/`;
the agent works there. **`<skill-dir>`** is the folder this SKILL.md was
loaded from (your agent shows it when it loads the skill; if not:
`find ~ . -maxdepth 6 -type d -name blocofy-theme-kit -path '*skills*' 2>/dev/null | head -1`).
Other skills are named plainly ("load the `blocofy-platform` skill"); some
agents show a prefix, for example `agency-kit:blocofy-platform` in Claude
Code.

## Non-negotiables

1. **Original code only.** Reference sites inform structure and rhythm; every
   line of Liquid/CSS/JS is written fresh. No copied markup, no copied copy.
2. **Tokens first.** All colors/type/radii come from CSS custom properties in
   `asset/theme.css` `:root`, mapped from design-dna (`references/css-tokens.md`).
   No literal brand hex outside the token block.
3. **Prefix discipline.** Pick a 2-3 letter theme prefix (e.g. `xy-`) and use it
   for every class. New themes share **zero** section names with older themes
   on the same site, except deliberate alias sections.
4. **Sections are content-agnostic.** All copy/media arrive via `{% schema %}`
   settings/blocks with sensible presets — never hardcode client facts.
5. **Every section closes the checklist** (`references/section-checklist.md`):
   schema valid, empty-state safe, responsive, a11y, reduced-motion, no-JS.

## Default stack (declared in `layout/theme.liquid`)

- Motion: GSAP 3.13 + ScrollTrigger (CDN) is the kit default. Lenis 1.3.x
  (CDN + official bridge) is loaded only when the DNA has
  `motion.smooth_scroll: true`. `motion.intensity: low` means entrance
  reveals only (`references/motion-adapter.md`). `low` is chosen only when
  the client asks for a still site or the brief is utility-first; a
  corporate presentation site defaults to `medium` with one anchor scene.
  A single critique finding never removes the motion engine: fix the
  instance.
- Fonts: from the site's own address, never a third-party font host (a Google
  Fonts tag sends every visitor's IP to a third party before consent). The DNA
  names the faces (`typography.*`). Use the platform's `font_face` filter when
  it has the face, uploaded woff2 otherwise: `references/css-tokens.md`
  § Fonts.
- Styling: plain CSS custom properties by default; **Tailwind is allowed** when
  the project prefers it. Blocofy serves static assets, so compile locally
  (`tailwindcss` CLI → one built CSS pushed as `asset/theme.css`; the Play CDN
  is for prototyping only, never production). Either way, brand values still
  live as CSS custom properties / `@theme` tokens mapped from design-dna
  (`references/css-tokens.md`) — utilities consume tokens, never literals.
- Vanilla JS in `asset/app.js`; Alpine only if state genuinely demands it.

## Native UI first, and who wins on conflict

- **Interactive UI uses the platform primitive before custom JS**: `<dialog>`
  for modals, the Popover API for menus/drawers/tooltips, `<details>` for
  disclosure, native constraint validation for forms
  (`references/a11y-nojs.md` § Native UI primitives).
- **Browser support policy (default).** Baseline Widely available features
  are used freely. Newly available features are allowed only when they
  degrade gracefully or the fallback is ≤ 20 lines with no extra dependency;
  otherwise pick the older pattern. A line starting `**Browser Support:**`
  in the site folder's `AGENTS.md` (or `CLAUDE.md`) overrides this default.
- **Optional companion: the `modern-web-guidance` skill**
  (GoogleChrome/modern-web-guidance, installed separately). When it is
  installed, search it while writing dialogs, popovers, menus, form
  validation/autofill, tables and image priority. It never overrides this
  kit. Precedence, highest first: this skill's non-negotiables and token
  system → the motion adapter (**all scroll, reveal, parallax and pin motion
  stays on GSAP**, plus Lenis when the DNA asks for smooth scroll; do not
  replace it with CSS scroll-driven animations or View Transitions because a
  guide suggests it) → the a11y/no-JS gates →
  Modern Web Guidance for everything those leave open. If it is not
  installed, proceed without it.

## Build order for a new theme

0. Confirm the orchestrator's provenance decision (`themeOrigin` in STATE.md):
   greenfield = skeleton below; existing = pull OUR instance and skip step 1.
   Never base new design work on a pulled platform-default theme.
1. Copy `<skill-dir>/assets/skeleton/` → `theme/` in the site folder; set
   prefix, fonts, tokens.
2. Port the approved home comp (`.blocofy-build/concept/comp/`; on the
   prototype-first route, the signed-off prototype) scene by scene: one
   Liquid file per scene in the DNA's `scenes[]`, with markup, CSS and that
   scene's motion together. Presets stay neutral
   (non-negotiable 4); the comp's real copy and media go into the draft page
   document in the same pass (`blocofy-platform` pages-documents.md), so
   the preview is never a placeholder page. Sections the comp does not show
   come from `sections_sketch`. If the theme files or page documents are
   generated (a script, data files), keep one entry point,
   `.blocofy-build/theme-src/build`, and name it in STATE.md, so the next
   person regenerates instead of hand-editing generated output.
3. Chrome: header + footer sections (`areas`) + alias/legacy handling
   (`references/chrome-pattern.md`).
4. Motion is ported with each scene, not added afterwards. A final pass
   covers what spans scenes: smooth scroll, `ScrollTrigger.refresh`,
   performance. Unless the DNA has `motion.intensity: low`, a preview is
   not shown to anyone while its anchor scene is static. Recipes:
   `references/motion-adapter.md` (for depth consult the GSAP skills when
   installed, from greensock/gsap-skills: `gsap-scrolltrigger` for pin/scrub,
   `gsap-performance` before shipping; otherwise GSAP's own documentation).
5. Push into the theme work (`blocofy theme push theme --draft --work <wk_…>`;
   when to add `--prune`: `blocofy-platform`, top flow), then iterate
   with `blocofy theme dev` (it writes your files into the work as you save;
   `blocofy-platform`, step 5): its local view on `127.0.0.1` renders your local
   files with the draft's saved content, collection detail (dynamic template)
   pages included. Per-page preview links are for showing a page to someone
   else; they do not exist for dynamic template pages (platform SKILL §3).

## References

| File | Content |
|---|---|
| `references/section-anatomy.md` | Liquid + `{% schema %}` patterns, settings/blocks/presets, bindable fields, alias sections |
| `references/css-tokens.md` | design-dna.json → `:root` token mapping table, font loading rules |
| `references/chrome-pattern.md` | header/footer groups, order, update and remove, `partial/header\|footer` fallback, JS dedupe, legacy alias strategy |
| `references/motion-adapter.md` | what `motion.intensity` and `motion.smooth_scroll` switch on, hidden-state failsafe, Lenis↔ScrollTrigger bridge, CDN integrity rule, entrance/scrub/pin/counter/marquee recipes, video autoplay policy |
| `references/a11y-nojs.md` | reduced-motion contract, no-JS fallbacks, native UI primitives (dialog/popover/forms), contrast and focus rules |
| `references/section-checklist.md` | per-section definition of done |
| `assets/skeleton/` | minimal valid theme to copy as a starting point |
