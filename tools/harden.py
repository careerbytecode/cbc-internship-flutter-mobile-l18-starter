"""Your security fixes as small, repeatable edits (Level 11 Guardian). Each one checks first, so running it twice changes
nothing, and a fresh copy of your repo gets every fix again. Usage: python tools/harden.py (applies all 3)."""
import os

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def _edit(rel, test, old, new):
    p = os.path.join(ROOT, rel); s = open(p, encoding="utf-8").read()
    if test in s:
        return False
    assert old in s, f"{rel}: the line to change was not found"
    open(p, "w", encoding="utf-8").write(s.replace(old, new, 1))
    return True


def dupkeys():
    """Day 3: a body with the same key twice is refused (400) instead of quietly keeping the last one (lib/strict_json.dart)."""
    out = []
    for rel, old in (("lib/web.dart", "raw = jsonDecode(utf8.decode(bytes));"), ("lib/f_batch.dart", "items = jsonDecode(utf8.decode(body));"),
                     ("lib/f_hook.dart", "final ev = jsonDecode(utf8.decode(body)) as Map;")):
        out.append(_edit(rel, "import 'strict_json.dart';", "import 'dart:convert';\n", "import 'dart:convert';\nimport 'strict_json.dart';   // v2.5: duplicate keys refused\n"))
        out.append(_edit(rel, old.replace("jsonDecode", "strictDecode"), old, old.replace("jsonDecode", "strictDecode")))
    return any(out)


def secure():
    """Day 6: lib/secure.dart on every answer: 5 headers, the wrong-key lockout, no inputs for strangers."""
    a = _edit("lib/web.dart", "import 'secure.dart';", "import 'check.dart';\n", "import 'check.dart';\nimport 'secure.dart';   // v2.5\n")
    b = _edit("lib/web.dart", "secureHeaders(req);", "      req.response.add(maybeGzip(req, body));",
              "      secureHeaders(req);   // v2.5: security headers on every answer\n      req.response.add(maybeGzip(req, body));")
    c = _edit("lib/web.dart", "gate(req, keyHash)", "  final m = req.method, p = req.uri.path;\n",
              "  final m = req.method, p = req.uri.path;\n  final locked = gate(req, keyHash);   // v2.5: 10 wrong keys from one address = that address waits\n  if (locked != null) return locked;\n")
    d = _edit("lib/web.dart", "noInputs(store.recent(10))", "html(title, fields, store.recent(10))", "html(title, fields, noInputs(store.recent(10)))")
    e = _edit("lib/v2.dart", "import 'secure.dart';", "import 'feature.dart';\n", "import 'feature.dart';\nimport 'secure.dart';   // v2.5\n")
    f = _edit("lib/v2.dart", "forStrangers(", "  return h != null ? h(store, req.uri.queryParameters, headers, bytes) : f.handle(store, req.uri.queryParameters, bytes);\n",
              "  final r = await (h != null ? h(store, req.uri.queryParameters, headers, bytes) : f.handle(store, req.uri.queryParameters, bytes));\n"
              "  return forStrangers(f, req, keyHash, r);   // v2.5: no inputs for strangers\n")
    return any((a, b, c, d, e, f))


def config():
    """Day 9: .env.example lists names only (no values), so nobody copies a real value into git."""
    p = os.path.join(ROOT, ".env.example"); lines = open(p, encoding="utf-8").read().splitlines()
    new = [l.split("=", 1)[0] + "=" if "=" in l and not l.startswith("#") else l for l in lines]
    if new == lines:
        return False
    open(p, "w", encoding="utf-8").write("\n".join(new) + "\n")
    return True


STEPS = {"dupkeys": dupkeys, "secure": secure, "config": config}


def apply(*names):
    """Applies the named fixes (all if none; dupkeys and secure only once their files are in). Returns the names that changed a file now."""
    need = {"dupkeys": "lib/strict_json.dart", "secure": "lib/secure.dart"}
    names = names or tuple(n for n in STEPS if n not in need or os.path.exists(os.path.join(ROOT, need[n])))
    return [n for n in names if STEPS[n]()]


if __name__ == "__main__":
    done = apply()
    print("changed now:", ", ".join(done) or "nothing (all fixes were already in)")
    need = {"dupkeys": "lib/strict_json.dart", "secure": "lib/secure.dart"}
    ready = sum(1 for n in STEPS if n not in need or os.path.exists(os.path.join(ROOT, need[n])))
    print(f"harden: {ready} of {len(STEPS)} security fixes in")
