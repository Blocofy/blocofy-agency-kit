# Data binding: collections → sections

## In page documents (dynamic templates like `/blog/[slug]`)

Bind a section setting to the routed entry:

```text
"settings": {
  "heading": { "$bind": "entry.title" },
  "image":   { "$bind": "entry.data.cover" },
  "content": { "$bind": "entry.data.body" }
}
```

Only settings declared `"bindable": true` in the section schema accept binds.

## In Liquid (listing sections)

```liquid
{%- assign items = entries[props.collectionKey] -%}
{%- for item in items limit: props.limit -%}
  {{ item.title }} · {{ item.url }} · {{ item.data[props.imageField] }}
{%- endfor -%}
```

**The setting must be called `collectionKey`.** Declare it as
`{ "type": "collection", "id": "collectionKey", … }`; a `collectionField`
setting points at it with `"dependsOn": "collectionKey"`. The platform loads a
collection's entries for a section only through that id. Under any other id
(`collection`, `itemsKey`, …) the list is empty, with no error in the push,
the preview or the console. It can still look right on a page where another
section loads the same collection, so check the id, not only the preview.

A section that needs a second collection names it literally, as in
`entries['categories']` below; the key is then fixed in the theme.

Sorting: `| sort: '-id'` (newest) / `| sort: 'title'`.

### Rule-based lists: use a smart view

When a section shows entries **chosen by rules** that should stay current on
their own (featured entries, one category, the last 7 days, under a price),
create a **smart view** and read it, instead of filtering in Liquid:

```liquid
{%- for item in views['<view_key>'] limit: props.limit -%} … {%- endfor -%}
```

A section's collection picker also lists published views as a list source.
The owner can then change the rules in the panel (Content → Smart views)
without touching the theme; a `where`/`if` filter in Liquid they cannot.

- Call `list_smart_views` first and reuse a matching view.
- Create it with `status: 'published'`. A draft view renders an **empty list**
  with no error, and the section picker hides it.
- Use the `key` from the reply: keys are normalized (lowercase, `-` → `_`).
- Not for: a fixed hand-picked set (pick the entries on the section) or a
  filter only editors see in the panel (`create_content_view`).

### Grouping by relation: filter, don't nest

`where` works on a first-level relation path:

```liquid
{%- assign items = entries[props.collectionKey] -%}
{%- for cat in entries['categories'] -%}
  {%- assign in_cat = items | where: 'data.<relation>.id', cat.id -%}
  {%- for item in in_cat -%} … {%- endfor -%}
{%- endfor -%}
```

Replacing a nested category × item loop (inner `if item.data.<relation>.id ==
cat.id`) with this cuts render time sharply once a collection has a few
hundred entries. Use it for any menu/catalog grouped by a relation field.

### Image fields in entries

Media-library URLs (`/cdn/<id>/…`, `/assets/<id>`) written into entry `data`
(e.g. from an import script) are **normalized to media ids**; reading them back
returns the id, not the URL. External URLs are stored as-is. Always render
through `image_url`, which accepts both:
`{{ item.data.image | image_url: 'width=800&format=webp' }}`.
Need the URL when reading? `include_media: true` on `get_entry` / `list_entries`
adds a separate `media` object; `data` keeps the id.

## Section schema types that power the editor

| Type | Purpose |
|---|---|
| `collection` | picker for a collection key; its `id` must be `collectionKey` (see above) |
| `collectionField` + `dependsOn` | picker for a field of the chosen collection |
| `form` | picker for a form key |
| `richtext` | rich text; Liquid does not escape on its own, render with `{{ props.x \| sanitize_html }}` (theme kit `section-anatomy.md` lists the filter per field type) |
| any + `"bindable": true` | allows `$bind` in dynamic pages |

## Collection CRUD traps

- `update_collection` with `field_schema` **replaces the whole schema** —
  read it with `get_collection` first, modify, send the FULL list, check `removed_fields: []` in the reply.
- Entry `data` on update is also full-replace: `get_entry` → merge → `update_entry`.
- `multi_select` values must match the declared options; add options via a
  full-schema update before writing entries that use them.
- Collections with `content_page: true` give each entry its own routed page
  (`/key/[slug]` template).

## Relations, rows that point at entries, bulk import (verified 2026-11-29/30)

- **Relation and multi_relation values are numeric entry ids.** A slug or
  title string is accepted with 200 and stored as empty, with no error. Import
  in dependency order, keep a slug→id map, write cyclic relations in a second
  pass, and read every record back to verify.
- **Repeatable groups cannot hold relation sub-fields.** The workaround is a
  `select` with `options_from` (a collection) inside the group, storing the
  slug. Its picker in the panel lists only **published** entries (up to 100),
  so the rows look empty while the target entries are draft; a slug rename
  orphans the rows. Fill such rows on the day the targets are published.
- **Bulk entries:** `import_entries` (`dry_run: true` first) with every record
  `status: draft`; entries of routed collections stay draft until the theme
  that renders them is live (`live-writes.md`).
- **Id maps are not secrets.** Keep the slug→id map and the media registry
  (`media_id`, `media_url` per file) in `.blocofy-build/` and commit them; only
  preview links belong in the gitignored `session/` folder. A
  handover without the map cannot update relations.
