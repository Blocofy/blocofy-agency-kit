# Pre-publish checklist (human gate)

Run after the automated sweeps pass. The publish itself is a person's
approval, through the theme-work flow (`blocofy-platform`, step 9); never
publish on your own initiative.

## Automated inputs

- [ ] `site_readiness` (MCP) report reviewed; every `fail` resolved,
      every `warn` consciously accepted
- [ ] `site_status` health `ok` (no empty live instance). `pages_split` before
      go-live is expected; after it, see platform `themes-instances.md`
- [ ] Page check done (`blocofy-platform`, top flow, step 7): every page of the
      work is published and none has unpublished changes, except the pages
      listed for the person as closing (a draft page goes live empty)
- [ ] The preview link was created after the last file and page change
- [ ] Page sweep: all routes 200, 0 console errors, 0 unknown sections,
      each URL's own expected text found (`<url>::<text>` or `--expect-file`;
      text from that page's document, never header/footer), content check
      passed (no page that renders only its chrome)
- [ ] Dynamic template routes (collection detail pages) checked in the
      `blocofy theme dev` local view; no preview link exists for them
- [ ] Responsive + reduced-motion sweeps green

## Content honesty

- [ ] Zero placeholder text/media anywhere (search for REPLACE_, lorem, TODO)
- [ ] All metrics/claims verifiable or removed; no invented awards/quotes
- [ ] Client names only where the engagement is confirmed
- [ ] All media and fonts self-hosted on the site's CDN (no generation-service
      or third-party hotlinks, no request to a third-party font host)

## Hygiene

- [ ] Forms: correct form key, notify email set, consent link resolves,
      success redirect works. A temporary recipient ("for now" a personal
      address) is recorded in decisions.md with the date it must change
- [ ] Zero visible client-data slots (`[MÜŞTERİDEN: …]`, `[CLIENT: …]`):
      a slot is hidden in production or removed, never shown to visitors
- [ ] Legal pages present and linked (privacy, cookies)
- [ ] Navigation validated (`validate_navigation`); no draft-page links
- [ ] Redirects created for any changed URLs (301 map)
- [ ] SEO: titles/descriptions per page, OG image set, single h1 per page
- [ ] Alias/legacy sections documented with a removal plan
- [ ] Analytics/integrations as the client requested — nothing extra
- [ ] Every CDN `<script>`/`<link rel="stylesheet">` is version-pinned with
      `integrity` + `crossorigin` (the optional
      `bash <skill-dir>/scripts/legacy-scan-liquid.sh <theme-dir>` reports
      missing ones; it needs network access)

## After publish

- [ ] Smoke: `verify-page.mjs` on **every** route of content-model.json `pages`
      plus one entry per routed collection, each with its own expected text,
      on the live site. Password-protected or in maintenance: start the run
      with the link from `get_live_site_link` and stay on its host (SKILL.md,
      "The live site")
- [ ] Retro: generalizable lessons promoted from `.blocofy-build/NOTES.md` to the kit repo (PR)
