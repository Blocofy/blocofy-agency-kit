# Pages and PageDocuments

## PageDocument v2 shape

```text
{ "version": 2, "sections": [
  { "id": "unique-id", "type": "SectionType", "settings": { … },
    "blocks": [ { "id": "unique-id-2", "type": "block-type", "settings": { … } } ],
    "hidden": false }
] }
```

- Every section and every block needs its own `id`, unique in the document; a
  document with a missing or repeated `id` is refused.
- `type` must match a section filename in the target theme instance
  (`section/SectionType.liquid`). Unknown type renders an error box for
  visitors ("unknown section") — see theme-kit alias pattern for migrations.
- Dynamic template pages (`/blog/[slug]`) bind entry fields:
  `"heading": {"$bind": "entry.title"}`, `"image": {"$bind": "entry.data.cover"}`.

## Send the document on its own

`update_page { id, document }` **and nothing else**; SEO fields, title and slug
go in a second call. Observed on the older interface: a request that carried
`document` together with SEO fields answered success but created no draft. Check
the result with `get_page { id, document: "draft" }`: `document_source` must be
`draft`, and the sections must be the ones you sent.

`document` is a JSON object, not a string. The platform adds an empty `blocks`
list where there is none, and `rel="noopener noreferrer"` to links that open a
new tab; the rest comes back as sent (seen 2026-12-24: four sections, nested
blocks, `$bind` and `$tpl`, Turkish text).

## Lifecycle

- Create: `create_page {title, slug, document, theme_instance: <work.theme>}` →
  starts as `draft`. The site's plan limits the number of pages (different URLs
  and languages, theme copies not counted twice). When the limit is reached,
  reuse a page copy of the work, or ask the person; do not repeat the call.
- Publish: `publish_page {id, confirm: true}`. Scheduling is on `update_page`:
  `published_at` (future = scheduled/hidden) and `unpublish_at` (auto-hide).
- A page created without `theme_instance` binds to the **live** theme. In a
  build, edit the work's own page copies first and create only what has no copy
  (see themes-instances.md).
- Close a page: `update_page {id, status: "draft"}`. Deleting is a person's
  step in the panel (trash, restorable ~30 days).
- Read: `get_page {id, document: "published" | "draft"}`.
