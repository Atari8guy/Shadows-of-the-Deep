"""Tiny preprocessor: '@name' local labels are scoped to the preceding global label.

usage: pp.py in.s out.asm
"""
import re
import sys

src, dst = sys.argv[1], sys.argv[2]
out = []
scope = 'g'
import os


def lines(path):
    """the file's lines, with icl'd .inc files of our own (not ../build) inlined"""
    for ln in open(path).read().split('\n'):
        m = re.match(r"^\s+icl\s+'([^'/]+\.inc)'", ln)
        if m and os.path.exists(os.path.join(os.path.dirname(path) or '.', m.group(1))):
            yield from lines(os.path.join(os.path.dirname(path) or '.', m.group(1)))
        else:
            yield ln


for ln in lines(src):
    code = ln.split(';')[0]
    m = re.match(r'^([A-Za-z_][A-Za-z0-9_]*)\b', ln)
    if m and not ln.startswith('.') and '=' not in code:
        scope = m.group(1)
    ln = re.sub(r'@([A-Za-z_]\w*)', lambda mm: scope + '_' + mm.group(1), ln)
    out.append(ln)
open(dst, 'w').write('\n'.join(out))
