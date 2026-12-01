#!/usr/bin/env python3
"""Pre-approval gate: are all pages of a draft theme published?

Publishing a theme work makes its theme live, but each page shows its own
**published** revision. A page that is still draft, or has unpublished
changes, inside the work goes live empty or stale. Run this before
`request_publish_approval`.

Usage (from the site folder, BLOCOFY_API_TOKEN in the environment):
  python3 <skill-dir>/scripts/work-pages.py <theme handle>            # report, exit 1 if not clean
  python3 <skill-dir>/scripts/work-pages.py <theme handle> --publish  # publish the unclean ones, then re-check

--publish refuses to run when the handle is the live theme: publishing a page
of the live theme is a live write and needs the person's yes (live-writes.md).
Publishing a page of a draft theme needs no stop.
Uses curl (python urllib is blocked by Cloudflare on app.blocofy.com).
Exit codes: 0 clean, 1 pages not clean, 2 usage or API error.
"""
import json, os, subprocess, sys

BASE = "https://app.blocofy.com/api/v1"


def call(method, path, body=None):
    tok = os.environ.get("BLOCOFY_API_TOKEN")
    if not tok:
        sys.exit("BLOCOFY_API_TOKEN is not set: load .env.local in this terminal first")
    cmd = ["curl", "-s", "-m", "60", "-X", method, BASE + path,
           "-H", "Authorization: Bearer " + tok, "-H", "Accept: application/json"]
    if body is not None:
        cmd += ["-H", "Content-Type: application/json", "--data-binary", json.dumps(body)]
    out = subprocess.run(cmd, capture_output=True, text=True).stdout
    try:
        return json.loads(out or "{}")
    except ValueError:
        print("API answered non-JSON for %s %s: %s" % (method, path, out[:200]), file=sys.stderr)
        sys.exit(2)


def pages_of(theme):
    # The list endpoint ignores theme_instance as a filter (checked 2026-12-01),
    # so page through everything and filter here.
    out, page = [], 1
    while True:
        d = call("GET", "/pages?limit=100&page=%d" % page)
        ps = d.get("pages") or []
        out += [p for p in ps if p.get("theme_instance") == theme]
        total = (d.get("meta") or {}).get("total_count", 0)
        if not ps or page * 100 >= total:
            return out
        page += 1


def unclean(p):
    return p.get("status") != "published" or p.get("has_unpublished_changes")


def main():
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    if len(args) != 1:
        print(__doc__, file=sys.stderr)
        sys.exit(2)
    theme, publish = args[0], "--publish" in sys.argv
    live = (call("GET", "/themes?limit=100").get("live") or {}).get("id")
    if not live:
        sys.exit("could not read the live theme from /themes")
    ps = pages_of(theme)
    if not ps:
        print("no pages found for theme %s (a theme with no pages cannot be published)" % theme)
        sys.exit(1)
    bad = [p for p in ps if unclean(p)]
    for p in ps:
        print("%s %-8s %-11s %-40s %s" % ("✗" if unclean(p) else "✓", p["id"], p.get("status"),
              p.get("path") or p.get("slug") or "?", "unpublished changes" if p.get("has_unpublished_changes") else ""))
    if bad and publish:
        if theme == live:
            sys.exit("refused: %s is the LIVE theme. Publishing its pages is a live write: ask the person first." % theme)
        for p in bad:
            r = call("POST", "/pages/%s/publish" % p["id"], {})
            print("  published %s" % p["id"] if "error" not in r else "  FAILED %s: %s" % (p["id"], str(r.get("error"))[:200]))
        bad = [p for p in pages_of(theme) if unclean(p)]
    print("%s: %d pages, %d not clean%s" % (theme, len(ps), len(bad), " (LIVE theme)" if theme == live else ""))
    sys.exit(1 if bad else 0)


if __name__ == "__main__":
    main()
