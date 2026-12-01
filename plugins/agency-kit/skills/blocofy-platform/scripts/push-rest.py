#!/usr/bin/env python3
"""Write theme files into a draft theme over REST (no CLI needed).

Use it for a theme work started over MCP (`start_theme_work`): the CLI's
`theme push --work` is refused for such a work, because the work belongs to
the API key that started it. This script writes with that same API key.

Usage (from the site folder, BLOCOFY_API_TOKEN in the environment):
  python3 <skill-dir>/scripts/push-rest.py <work theme handle> [--dir theme] [--all] [path-filter ...]

- Walks <dir>/{layout,section,block,partial,asset,template,config} (top level
  of each folder; sub-folders and dot files are skipped).
- Sends only files changed since the last successful run (hash cache in
  .blocofy-build/session/push-cache-<handle>.json). --all, or a path filter
  such as `section/XyHero`, sends regardless of the cache.
- Path rule (verified 2026-11-30): Liquid files are sent without the
  extension (`section/XyHero`); assets and config keep their names
  (`asset/theme.css`). Body: {"path", "content"}.
- Text files only. A binary file (font, image) is reported and skipped:
  upload media through the media library instead (references/media.md).
- A file deleted locally is NOT deleted on the server; remove it in the panel
  or over the API on purpose.
- Prints server warnings (`warnings` / `asset.warnings`), exits 1 on any error.
- Refuses the live theme, and refuses to run when it cannot tell which theme
  is live: writing there changes what visitors see.
API host: $BLOCOFY_API_URL (default https://app.blocofy.com).
Uses curl (python urllib is blocked by Cloudflare on app.blocofy.com). The key
goes to curl on stdin, never on its command line.
"""
import hashlib, json, os, subprocess, sys, tempfile

sys.dont_write_bytecode = True
BASE = os.environ.get("BLOCOFY_API_URL", "https://app.blocofy.com").rstrip("/") + "/api/v1"
DIRS = ["layout", "section", "block", "partial", "asset", "template", "config"]


def curl(method, path, body_file=None):
    """Returns (http_status, body). http_status 0 means curl itself failed."""
    tok = os.environ.get("BLOCOFY_API_TOKEN")
    if not tok:
        sys.exit("BLOCOFY_API_TOKEN is not set: load .env.local in this terminal first")
    cmd = ["curl", "-sS", "-m", "120", "-K", "-", "-X", method, BASE + path,
           "-H", "Accept: application/json", "-w", "\n%{http_code}"]
    if body_file:
        cmd += ["-H", "Content-Type: application/json", "--data-binary", "@" + body_file]
    cfg = 'header = "Authorization: Bearer %s"\n' % tok
    r = subprocess.run(cmd, input=cfg, capture_output=True, text=True)
    body, _, code = (r.stdout or "").rpartition("\n")
    try:
        status = int(code)
    except ValueError:
        status = 0
    if r.returncode != 0 and status == 0:
        body = body or (r.stderr or "").strip()
    return status, body


def usage(msg=None):
    if msg:
        print("push-rest.py: " + msg, file=sys.stderr)
    print(__doc__, file=sys.stderr)
    sys.exit(2)


def main():
    argv = sys.argv[1:]
    if not argv or argv[0].startswith("-"):
        usage()
    theme, rest = argv[0], argv[1:]
    root, send_all, filters = "theme", False, []
    i = 0
    while i < len(rest):
        a = rest[i]
        if a == "--dir":
            if i + 1 >= len(rest):
                usage("--dir needs a folder")
            root = rest[i + 1]; i += 2; continue
        if a == "--all":
            send_all = True
        elif a.startswith("-"):
            usage("unknown option " + a)
        else:
            filters.append(a)
        i += 1
    if not os.path.isdir(root):
        usage("no theme folder at %s (run from the site folder, or pass --dir)" % root)

    status, out = curl("GET", "/themes?limit=100")
    try:
        live = (json.loads(out).get("live") or {}).get("id")
    except ValueError:
        live = None
    if status != 200 or not live:
        sys.exit("refused: could not read the live theme from /themes (HTTP %s): %s" % (status, out[:200]))
    if theme == live:
        sys.exit("refused: %s is the LIVE theme. Write into a theme work's own theme." % theme)

    session = os.path.join(".blocofy-build", "session"); os.makedirs(session, exist_ok=True)
    cache_f = os.path.join(session, "push-cache-%s.json" % theme)
    cache = {}
    if os.path.exists(cache_f):
        try:
            with open(cache_f, encoding="utf-8") as fh:
                cache = json.load(fh)
        except ValueError:
            cache = {}
    bad = sent = skipped = 0
    for d in DIRS:
        p = os.path.join(root, d)
        if not os.path.isdir(p):
            continue
        for n in sorted(os.listdir(p)):
            fp = os.path.join(p, n)
            if n.startswith(".") or not os.path.isfile(fp):
                continue
            rel = d + "/" + n
            if filters and not any(f in rel for f in filters):
                continue
            try:
                with open(fp, encoding="utf-8") as fh:
                    content = fh.read()
            except UnicodeDecodeError:
                print("skip " + rel + " (binary; upload it through the media library)")
                skipped += 1
                continue
            h = hashlib.sha256(content.encode()).hexdigest()
            if not send_all and not filters and cache.get(rel) == h:
                continue
            path = d + "/" + (n[:-7] if n.endswith(".liquid") else n)
            with tempfile.NamedTemporaryFile("w", suffix=".json", delete=False, dir=session, encoding="utf-8") as t:
                json.dump({"path": path, "content": content}, t, ensure_ascii=False); tp = t.name
            try:
                status, out = curl("PUT", "/themes/%s/assets" % theme, tp)
            finally:
                os.unlink(tp)
            ok = 200 <= status < 300
            warn = ""
            try:
                j = json.loads(out)
                if isinstance(j, dict):
                    if j.get("error"):
                        ok = False
                    w = j.get("warnings") or (j.get("asset") or {}).get("warnings")
                    if w:
                        warn = " WARN " + json.dumps(w, ensure_ascii=False)[:600]
            except ValueError:
                ok = False
            print(("ok  " if ok else "ERR ") + path + warn + ("" if ok else " HTTP %s %s" % (status, out[:600])))
            sent += 1
            if ok:
                cache[rel] = h
            else:
                bad += 1
    with open(cache_f, "w", encoding="utf-8") as fh:
        json.dump(cache, fh, indent=0)
    print("%d sent, %d failed%s" % (sent, bad, ", %d binary skipped" % skipped if skipped else ""))
    sys.exit(1 if bad else 0)


if __name__ == "__main__":
    main()
