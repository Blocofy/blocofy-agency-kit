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
API host: $BLOCOFY_API_URL (default https://app.blocofy.com).
Uses curl (python urllib is blocked by Cloudflare on app.blocofy.com). The key
goes to curl on stdin, never on its command line.
Exit codes: 0 clean, 1 pages not clean, 2 usage or API error.
"""
import json, os, subprocess, sys

sys.dont_write_bytecode = True
BASE = os.environ.get("BLOCOFY_API_URL", "https://app.blocofy.com").rstrip("/") + "/api/v1"
PAGE = 100


def call(method, path, body=None):
    tok = os.environ.get("BLOCOFY_API_TOKEN")
    if not tok:
        print("BLOCOFY_API_TOKEN is not set: load .env.local in this terminal first", file=sys.stderr)
        sys.exit(2)
    cmd = ["curl", "-sS", "-m", "60", "-K", "-", "-X", method, BASE + path,
           "-H", "Accept: application/json"]
    cfg = 'header = "Authorization: Bearer %s"\n' % tok
    if body is not None:
        cmd += ["-H", "Content-Type: application/json", "--data-binary", json.dumps(body)]
    r = subprocess.run(cmd, input=cfg, capture_output=True, text=True)
    if r.returncode != 0:
        print("curl failed for %s %s: %s" % (method, path, (r.stderr or "").strip()[:200]), file=sys.stderr)
        sys.exit(2)
    try:
        return json.loads(r.stdout or "{}")
    except ValueError:
        print("API answered non-JSON for %s %s: %s" % (method, path, r.stdout[:200]), file=sys.stderr)
        sys.exit(2)


def api_error(d, what):
    if isinstance(d, dict) and d.get("error"):
        print("API error while %s: %s" % (what, json.dumps(d.get("error"), ensure_ascii=False)[:300]), file=sys.stderr)
        sys.exit(2)


def pages_of(theme):
    # The list endpoint ignores theme_instance as a filter (checked 2026-12-01),
    # so page through everything and filter here.
    out, page = [], 1
    while True:
        d = call("GET", "/pages?limit=%d&page=%d" % (PAGE, page))
        api_error(d, "listing pages")
        ps = d.get("pages") or []
        out += [p for p in ps if p.get("theme_instance") == theme]
        total = (d.get("meta") or {}).get("total_count")
        done = len(ps) < PAGE if total is None else page * PAGE >= total
        if not ps or done:
            return out
        page += 1


def unclean(p):
    return p.get("status") != "published" or p.get("has_unpublished_changes")


def main():
    args = sys.argv[1:]
    flags = [a for a in args if a.startswith("-")]
    pos = [a for a in args if not a.startswith("-")]
    if len(pos) != 1 or any(f != "--publish" for f in flags):
        print(__doc__, file=sys.stderr)
        sys.exit(2)
    theme, publish = pos[0], "--publish" in flags
    d = call("GET", "/themes?limit=100")
    api_error(d, "reading themes")
    live = (d.get("live") or {}).get("id")
    if not live:
        print("could not read the live theme from /themes", file=sys.stderr)
        sys.exit(2)
    ps = pages_of(theme)
    if not ps:
        print("no pages found for theme %s (wrong handle? a theme with no pages cannot be published)" % theme)
        sys.exit(1)
    bad = [p for p in ps if unclean(p)]
    for p in ps:
        print("%s %-8s %-11s %-40s %s" % ("✗" if unclean(p) else "✓", p.get("id"), p.get("status"),
              p.get("path") or p.get("slug") or "?", "unpublished changes" if p.get("has_unpublished_changes") else ""))
    if bad and publish:
        if theme == live:
            print("refused: %s is the LIVE theme. Publishing its pages is a live write: ask the person first." % theme,
                  file=sys.stderr)
            sys.exit(1)
        for p in bad:
            r = call("POST", "/pages/%s/publish" % p["id"], {})
            err = r.get("error") if isinstance(r, dict) else None
            print("  FAILED %s: %s" % (p["id"], str(err)[:200]) if err else "  published %s" % p["id"])
        bad = [p for p in pages_of(theme) if unclean(p)]
    print("%s: %d pages, %d not clean%s" % (theme, len(ps), len(bad), " (LIVE theme)" if theme == live else ""))
    sys.exit(1 if bad else 0)


if __name__ == "__main__":
    main()
