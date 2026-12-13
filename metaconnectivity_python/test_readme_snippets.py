#!/usr/bin/env python
"""
test_readme_snippets.py - run the ```python blocks of <out>/README.md in order,
in one namespace, against the real data.

Blocks that import torch are skipped (PyTorch is not installed locally).
Files the snippets write (CACHE_DIR) go to a temporary folder, and the
feature-caching example is limited to 5 subjects.

python test_readme_snippets.py [--readme F:\\connectivity_dsk\\README.md]
"""

from __future__ import annotations

import argparse
import os
import re
import sys
import tempfile
import time
import traceback

import matplotlib

matplotlib.use("Agg")
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from camcan_fc_dfc_mc import DEFAULT_OUT                     # noqa: E402


def python_blocks(text):
    """(line number, code) of every ```python block."""
    out, lines, k = [], text.split("\n"), 0
    while k < len(lines):
        if lines[k].strip() == "```python":
            start, body = k + 1, []
            k += 1
            while lines[k].strip() != "```":
                body.append(lines[k])
                k += 1
            out.append((start + 1, "\n".join(body)))
        k += 1
    return out


def main(argv=None):
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("--readme", default=os.path.join(DEFAULT_OUT, "README.md"))
    a = p.parse_args(argv)
    with open(a.readme, encoding="utf-8") as f:
        blocks = python_blocks(f.read())
    tmp = tempfile.mkdtemp(prefix="readme_snippets_")
    ns, ok = {"__name__": "__readme__"}, True
    for line, code in blocks:
        if re.search(r"^\s*import torch", code, re.M):
            print(f"[skip] block at line {line}: needs PyTorch")
            continue
        code = re.sub(r'^CACHE_DIR = r".*"', lambda _: f'CACHE_DIR = r"{tmp}"', code, flags=re.M)
        code = code.replace('"mc_region_graphs_rest_W20s.npz"))', '"mc_region_graphs_rest_W20s.npz"), limit=5)')
        t = time.time()
        try:
            exec(compile(code, f"README.md:{line}", "exec"), ns)
            print(f"[ok]   block at line {line} ({time.time() - t:.1f} s)")
        except Exception:
            ok = False
            print(f"[FAIL] block at line {line}")
            traceback.print_exc()
    print(f"files written by the snippets: {sorted(os.listdir(tmp))} in {tmp}")
    print("[readme] ALL BLOCKS OK" if ok else "[readme] FAILURES")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
