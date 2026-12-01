#!/usr/bin/env python3
"""Write theme files into a draft theme over REST (no CLI needed).

Use it for a theme work started over MCP (`start_theme_work`): the CLI's
`theme push --work` is refused for such a work, because the work belongs to
the API key that started it. This script writes with that same API key.

Usage (from the site folder, BLOCOFY_API_TOKEN in the environment):
  python3 <skill-dir>/scripts/push-rest.py <work theme handle> [--dir theme] [--all] [path-filter ...]

- Walks <dir>/{layout,section,block,partial,asset,template,config}.
- Sends only files changed since the last successful run (hash cache in
  .blocofy-build/session/push-cache-<handle>.json). --all, or a path filter
  such as `section/UiHero`, sends regardless of the cache.
- Path rule (verified 2026-11-30): Liquid files are sent without the
  extension (`section/UiHero`); assets and config keep their names
  (`asset/theme.css`). Body: {"path", "content"}.
- Prints server warnings (`warnings` / `asset.warnings`), exits 1 on any error.
- Refuses the live theme: writing there changes what visitors see.
Uses curl (python urllib is blocked by Cloudflare on app.blocofy.com).
"""
import hashlib, json, os, subprocess, sys, tempfile

BASE = "https://app.blocofy.com/api/v1"
DIRS = ["layout", "section", "block", "partial", "asset", "template", "config"]


def curl(method, path, body_file=None):
    tok = os.environ.get("BLOCOFY_API_TOKEN")
    if not tok:
        sys.exit("BLOCOFY_API_TOKEN is not set: load .env.local in this terminal first")
    cmd = ["curl", "-s", "-m", "120", "-X", method, BASE + path,
           "-H", "Authorization: Bearer " + tok, "-H", "Accept: application/json"]
    if body_file:
        cmd += ["-H", "Content-Type: application/json", "--data-binary", "@" + body_file]
    r = subprocess.run(cmd, capture_output=True, text=True)
    return r.returncode, r.stdout or ""


def main():
    argv = sys.argv[1:]
    if not argv or argv[0].startswith("-"):
        print(__doc__, file=sys.stderr); sys.exit(2)
    theme, rest = argv[0], argv[1:]
    root, send_all, filters = "theme", False, []
    i = 0
    while i < len(rest):
        if rest[i] == "--dir": root = rest[i + 1]; i += 2; continue
        if rest[i] == "--all": send_all = True
        else: filters.append(rest[i])
        i += 1

    _, out = curl("GET", "/themes?limit=100")
    try:
        live = (json.loads(out).get("live") or {}).get("id")
    except ValueError:
        sys.exit("could not read /themes: " + out[:200])
    if theme == live:
        sys.exit("refused: %s is the LIVE theme. Write into a theme work's own theme." % theme)

    session = os.path.join(".blocofy-build", "session"); os.makedirs(session, exist_ok=True)
    cache_f = os.path.join(session, "push-cache-%s.json" % theme)
    cache = json.load(open(cache_f)) if os.path.exists(cache_f) else {}
    bad = sent = 0
    for d in DIRS:
        p = os.path.join(root, d)
        if not os.path.isdir(p):
            continue
        for n in sorted(os.listdir(p)):
            if n.startswith("."):
                continue
            rel = d + "/" + n
            if filters and not any(f in rel for f in filters):
                continue
            content = open(os.path.join(p, n), encoding="utf-8").read()
            h = hashlib.sha256(content.encode()).hexdigest()
            if not send_all and not filters and cache.get(rel) == h:
                continue
            path = d + "/" + (n[:-7] if n.endswith(".liquid") else n)
            with tempfile.NamedTemporaryFile("w", suffix=".json", delete=False, dir=session, encoding="utf-8") as t:
                json.dump({"path": path, "content": content}, t, ensure_ascii=False); tp = t.name
            code, out = curl("PUT", "/themes/%s/assets" % theme, tp)
            os.unlink(tp)
            ok = code == 0 and '"error"' not in out[:300]
            warn = ""
            try:
                j = json.loads(out)
                w = j.get("warnings") or (j.get("asset") or {}).get("warnings")
                if w: warn = " WARN " + json.dumps(w, ensure_ascii=False)[:600]
            except ValueError:
                ok = False
            print(("ok  " if ok else "ERR ") + path + warn + ("" if ok else " " + out[:600]))
            sent += 1
            if ok: cache[rel] = h
            else: bad += 1
    json.dump(cache, open(cache_f, "w"), indent=0)
    print("%d sent, %d failed" % (sent, bad))
    sys.exit(1 if bad else 0)


if __name__ == "__main__":
    main()
