"""Minimal Dart lexer helpers: strip comments while keeping strings and line numbers."""
import os
import re

ROOT = '/Users/sevimm/Documents/Projects/vocalart-astra'
PKG = 'resonia'


def strip_comments(src):
    """Replace comment bodies with spaces (newlines kept) so line numbers stay valid.

    Strings are kept verbatim. Handles '', "", ''' ''', \"\"\" \"\"\", raw strings, nested
    block comments. Interpolation inside strings is not parsed recursively (good enough
    for directive / token scanning).
    """
    out = []
    i = 0
    n = len(src)
    while i < n:
        c = src[i]
        if c == '/' and i + 1 < n and src[i + 1] == '/':
            j = src.find('\n', i)
            if j == -1:
                j = n
            out.append(' ' * (j - i))
            i = j
            continue
        if c == '/' and i + 1 < n and src[i + 1] == '*':
            depth = 1
            j = i + 2
            while j < n and depth:
                if src.startswith('/*', j):
                    depth += 1
                    j += 2
                elif src.startswith('*/', j):
                    depth -= 1
                    j += 2
                else:
                    j += 1
            seg = src[i:j]
            out.append(re.sub(r'[^\n]', ' ', seg))
            i = j
            continue
        if c in ('"', "'"):
            raw = i > 0 and src[i - 1] == 'r' and (i < 2 or not (src[i - 2].isalnum() or src[i - 2] == '_'))
            triple = src.startswith(c * 3, i)
            q = c * 3 if triple else c
            j = i + len(q)
            while j < n:
                if not raw and src[j] == '\\':
                    j += 2
                    continue
                if src.startswith(q, j):
                    j += len(q)
                    break
                if not triple and src[j] == '\n':
                    j += 1
                    break
                j += 1
            out.append(src[i:j])
            i = j
            continue
        out.append(c)
        i += 1
    return ''.join(out)


def iter_strings(src_nc):
    """Yield (line, text, quote) for string literals in comment-stripped source."""
    i = 0
    n = len(src_nc)
    line = 1
    while i < n:
        c = src_nc[i]
        if c == '\n':
            line += 1
            i += 1
            continue
        if c in ('"', "'"):
            raw = i > 0 and src_nc[i - 1] == 'r'
            triple = src_nc.startswith(c * 3, i)
            q = c * 3 if triple else c
            j = i + len(q)
            start_line = line
            while j < n:
                if not raw and src_nc[j] == '\\':
                    j += 2
                    continue
                if src_nc.startswith(q, j):
                    break
                if src_nc[j] == '\n':
                    if not triple:
                        break
                    line += 1
                j += 1
            body = src_nc[i + len(q):j]
            yield start_line, body, q
            i = j + len(q)
            continue
        i += 1


DIRECTIVE_RE = re.compile(r'(?<![\w$.])(import|export|part)\s+(?!of\b)([^;]*);', re.S)
URI_RE = re.compile(r"""(['"])([^'"]+)\1""")


def directives(path):
    with open(path, encoding='utf-8') as f:
        src = f.read()
    nc = strip_comments(src)
    res = []
    for m in DIRECTIVE_RE.finditer(nc):
        body = m.group(2)
        if not body.lstrip().startswith(("'", '"')):
            continue
        line = nc.count('\n', 0, m.start()) + 1
        for um in URI_RE.finditer(body):
            res.append((m.group(1), um.group(2), line))
    return res


def resolve(from_path, uri):
    if uri.startswith('dart:'):
        return None
    if uri.startswith('package:'):
        rest = uri[len('package:'):]
        pkg, _, p = rest.partition('/')
        if pkg != PKG:
            return None
        return os.path.normpath(os.path.join(ROOT, 'lib', p))
    return os.path.normpath(os.path.join(os.path.dirname(from_path), uri))


def dart_files(sub):
    out = []
    base = os.path.join(ROOT, sub)
    for d, _, fs in os.walk(base):
        for f in fs:
            if f.endswith('.dart'):
                out.append(os.path.join(d, f))
    return sorted(out)


def rel(p):
    return os.path.relpath(p, ROOT)


def line_count(p):
    with open(p, encoding='utf-8') as f:
        return len(f.read().splitlines())
