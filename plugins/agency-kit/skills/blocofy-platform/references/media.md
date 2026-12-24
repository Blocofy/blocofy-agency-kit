# Media uploads

## Upload recipe

```bash
blocofy media upload hero.png --alt "What the image shows"
blocofy media upload images/*.webp --json
```

- **A file is public the moment it is uploaded**, before anything is
  published. Do not upload client material that is not meant to be seen.
- `--alt` takes one file at a time. For many files, set the text afterwards
  with `update_media` (MCP).
- `--json` prints `id` and `url` per file: write them to
  `.blocofy-build/media-registry.json` at once, so nothing is uploaded twice.
- Files are sent one by one; if one fails the rest still go and the exit code
  is 1. Send only the failed ones again, after the check below.
- **Never repeat an upload blind after a 502 or a network error.** Look in
  `list_media` first: the file may already be there, and a repeat makes a
  duplicate.
- The command sends images, video, PDF and fonts (woff2), up to 50 MB each. An
  image already on the web, or attached to the chat, goes through
  `upload_media` (MCP) with `alt`. Office files: the person adds them in the
  panel's media library.
- **SVG upload is gated per site** (`svg_upload_disabled` until enabled). Site
  logo / favicon / `og_image` never accept SVG
  (`svg_not_supported_for_field`). Rasterize logos/marks to PNG (2× the largest
  display size; separate light/dark variants if needed).

## CDN URL pattern

```
https://<site URL>/cdn/<file.id>/<filename>
```

Use these self-hosted URLs in section settings and page documents — never
hotlink external/generation-service URLs in anything that could ship (they
expire and leak provenance).

## In Liquid

Image settings pass through the `image_url` filter, which accepts both media
IDs and full CDN URLs:

```liquid
{{ props.image | image_url: 'width=2200&format=webp' }}
```

Entry image fields come back as media ids even if a URL was written (see
`binding.md`); `image_url` handles both.

## CDN first-resize 502

The first request for a new size/format variant can return **502 once**
while the CDN generates it; the next request succeeds (2026-10-31). This
is about CDN GETs only (see the upload rule above). Two guards:

- **Theme side:** one delayed retry per image, never a loop. A capture-phase
  listener in `app.js` covers every `<img>`, including lazy ones:

```js
document.addEventListener('error', function (e) {
  var img = e.target;
  if (!img || img.tagName !== 'IMG' || img.dataset.retried || !img.currentSrc) return;
  img.dataset.retried = '1';
  setTimeout(function () {
    var bust = (img.currentSrc.indexOf('?') === -1 ? '?' : '&') + 'r=1';
    img.removeAttribute('srcset');           // else the browser re-picks the failed candidate
    img.src = img.currentSrc + bust;
  }, 1200);
}, true);
```

- **After publish:** cache-warm pass — fetch each rendered page, collect every
  `src`, `srcset` candidate and `data-img`-style lazy URL, GET each once and
  report non-200s. Re-run until zero failures before calling the launch done.
