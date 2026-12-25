# Chrome pattern (site-wide header/footer)

Chrome groups belong to the theme instance and are shared by every page.
The platform offers add, read, update and remove over MCP (see platform
`themes-instances.md`). Older instances may still carry prepended duplicates,
and add can fail outright for some sections, so keep the dedupe guard and the
partial fallback below.

## Standard flow for a new theme

1. Write `XyHeader.liquid` (`areas: ["header"]`) and `XyFooter.liquid`
   (`areas: ["footer"]`) with full presets.
2. New drafts inherit the previous theme's chrome entries (by type name).
   Ship **silent alias sections** for those legacy type names so nothing
   renders as an error (see section-anatomy).
3. Add your real chrome with `add_chrome_section {instance: <work.theme>,
   area, type, settings, blocks}`. It goes to the end; add
   `position: 0` to put it first.
   To change it later, use `update_chrome_section` instead of adding a copy. Every block in the body needs a
   stable, unique `id`; a block without one is refused. Keep the chrome
   body in a committed file (e.g. `.blocofy-build/theme-src/data/chrome.py`)
   so the ids survive the next change.
4. **Dedupe guard in the layout** (inherited entries and older prepend-to-update
   habits leave duplicates; keep it harmless):

```html
<script>
(function () {
  ['.xy-header', '.xy-footer'].forEach(function (sel) {
    document.querySelectorAll(sel).forEach(function (el, i) { if (i > 0) el.remove(); });
  });
})();
</script>
```

The first matching element wins, so a stray duplicate never shows twice.
The selectors must match the markup: the root element of the header body
carries the class `xy-header`, the footer's `xy-footer` (with your prefix).
If you name them differently, change the guard too.

## Sticky header

The platform wraps every section, chrome included, in its own `<div>`. That
wrapper is only as tall as the header, so `position: sticky` on the header
itself never sticks. Put it on the wrapper too; the first selector covers the
unwrapped partial fallback below:

```css
.xy-header, div:has(> .xy-header) { position: sticky; top: 0; z-index: 20; }
```

The class must be on the section's outermost element. Scroll the preview to
check it.

## Fallback: empty group → `partial/header` / `partial/footer`

When a group is empty, the platform renders `partial/header` /
`partial/footer` (if present) into `header_html` / `footer_html`. Use it when
chrome add fails (seen 2026-10-31: blockless section, 422 without `blocks`,
500 with `blocks: []`) or as a safety net for any theme:

```
partial/xy-header-body.liquid   ← the actual markup, takes explicit params
partial/header.liquid           ← {% render 'partial/xy-header-body', menu_handle: settings.header_menu %}
section/XyHeader.liquid         ← {% render 'partial/xy-header-body', menu_handle: props.menu %} + {% schema %}
```

- Fallback and chrome section render the same body partial, so the output is
  identical whichever path runs; adding the section to chrome later is a
  no-visual-change switch that just makes it editor-manageable.
- The body partial takes explicit params: `partial/header` passes
  `settings.*` (theme settings, since the fallback has no section settings of
  its own), the section passes `props.*` with defaults matching those theme
  settings. Don't make the section read theme settings — its editor fields
  would then do nothing.
- The fallback renders only for an **empty** group: delete inherited legacy
  entries first, or the alias sections keep the group non-empty.

## Layout contract

`layout/theme.liquid` must render `{{ header_html }}`, `{{ content_html }}`,
`{{ footer_html }}`, include the skip-link, the fonts (css-tokens.md § Fonts), token block
(`:root{ {{ theme_css }} }`), the dedupe guard before vendor scripts, and the
theme's own files through the asset filters:

```liquid
{{ 'theme.css' | asset_stylesheet_tag }}
{{ 'app.js' | asset_script_tag }}
```

Each filter prints the whole tag, so it goes outside `<style>` and `<script>`.
The live site gets a cached file; a draft preview gets the same bytes inline.
Liquid inside the file is not evaluated: values that need Liquid (theme
settings, `font_face`) belong in the layout.
