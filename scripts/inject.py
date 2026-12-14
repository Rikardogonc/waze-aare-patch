#!/usr/bin/env python3
"""Inject the AARE guidance hooks into Waze's smali.

The patch has three touch points, all in Waze's classes5.dex (5.27/5.28):

  com/waze/i/b/a/k.smali  flush(III)                 -> done() + configure(rate, channels)
  com/waze/i/b/a/k.smali  handleBuffer(ByteBuffer)   -> feed(pcm)  (tee, buffer untouched)
  com/waze/i/b/a/w.smali  <init>(Application, ...)   -> init(context)

It is deliberately anchor based (method signatures, field names), not line based,
and idempotent: running it twice changes nothing.

Usage:
    python inject.py --smali work/smali
"""

import argparse
import re
import sys
from pathlib import Path

MARK = "AARE_PCM"

FLUSH_SIG = "flush(III)V"
BUFFER_SIG = "handleBuffer(Ljava/nio/ByteBuffer;)V"
CONSTRUCTOR_SIG = "<init>(Landroid/app/Application;"

FLUSH_SNIPPET = """\
    # AARE_PCM: prompt finished, then the stream format
    invoke-static {}, Lcom/waze/aare/NavigationPcmClient;->done()V
    invoke-static {p1, p2}, Lcom/waze/aare/NavigationPcmClient;->configure(II)V
"""

BUFFER_SNIPPET = """\
    # AARE_PCM: tee the guidance PCM without consuming Waze's buffer
    invoke-virtual {p1}, Ljava/nio/ByteBuffer;->duplicate()Ljava/nio/ByteBuffer;
    move-result-object v1
    invoke-virtual {v1}, Ljava/nio/ByteBuffer;->remaining()I
    move-result v0
    if-lez v0, :aare_skip_buffer
    new-array v0, v0, [B
    invoke-virtual {v1, v0}, Ljava/nio/ByteBuffer;->get([B)Ljava/nio/ByteBuffer;
    invoke-static {v0}, Lcom/waze/aare/NavigationPcmClient;->feed([B)V
    :aare_skip_buffer
"""

INIT_SNIPPET = """\
    # AARE_PCM: bind the guidance bridge once, from Waze's own context
    iget-object v0, p0, Lcom/waze/i/b/a/w;->a:Landroid/app/Application;
    invoke-static {v0}, Lcom/waze/aare/NavigationPcmClient;->init(Landroid/content/Context;)V
"""


def read(path: Path) -> str:
    return path.read_text(encoding="utf-8", errors="surrogateescape")


def write(path: Path, text: str) -> None:
    path.write_text(text, encoding="utf-8", errors="surrogateescape")


def method_range(lines, signature: str):
    """(start, end) line indexes of the method whose header contains [signature]."""
    starts = [i for i, line in enumerate(lines) if line.startswith(".method ") and signature in line]
    if len(starts) != 1:
        raise SystemExit("expected exactly one method %r, found %d" % (signature, len(starts)))
    start = starts[0]
    end = next((i for i in range(start + 1, len(lines)) if lines[i].startswith(".end method")), None)
    if end is None:
        raise SystemExit("no .end method for %r" % signature)
    return start, end


def registers(lines, start: int, end: int):
    """(total registers, registers used by the parameters) of the method, or (None, params)."""
    m = re.search(r"\((.*?)\)", lines[start])
    types = re.findall(r"\[?L[^;]+;|\[?[ZBSCIJFD]", m.group(1)) if m else []
    params = len(types) + (0 if " static " in lines[start] else 1)
    for i in range(start, end):
        m = re.match(r"\s*\.registers\s+(\d+)", lines[i])
        if m:
            return int(m.group(1)), params
        m = re.match(r"\s*\.locals\s+(\d+)", lines[i])
        if m:
            return int(m.group(1)) + params, params
    return None, params


def insert_after_prologue(lines, start: int, end: int, snippet: str) -> None:
    """Insert [snippet] right after .registers/.locals (the prologue stays first)."""
    for i in range(start, end):
        if re.match(r"\s*\.(registers|locals)\s+\d+", lines[i]):
            lines[i + 1:i + 1] = [""] + snippet.rstrip("\n").split("\n")
            return
    raise SystemExit("no .registers/.locals in method at line %d" % (start + 1))


def ensure_registers(lines, start: int, end: int, needed: int) -> None:
    """Raise .registers/.locals so the method has [needed] registers in total.

    Adding registers adds locals at the front: the p registers stay the last ones,
    so every existing p reference keeps meaning the same argument.
    """
    for i in range(start, end):
        m = re.match(r"(\s*\.(registers|locals)\s+)(\d+)", lines[i])
        if not m:
            continue
        total = int(m.group(3))
        if m.group(2) == "locals":
            # .locals counts the non-parameter registers only.
            _, params = registers(lines, start, end)
            total += params
        if total >= needed:
            return
        bump = needed - total
        lines[i] = "%s%d" % (m.group(1), int(m.group(3)) + bump)
        print("  raised %s %d -> %d (needs two scratch registers)"
              % (m.group(2), int(m.group(3)), int(m.group(3)) + bump))
        return
    raise SystemExit("no .registers/.locals in method at line %d" % (start + 1))


def patch(path: Path, edits) -> bool:
    """Apply [edits] to [path]; False when it was already patched (or absent)."""
    if not path.exists():
        return False
    text = read(path)
    if MARK in text:
        print("  %-40s already patched" % path.name)
        return False
    lines = text.split("\n")
    for edit in edits:
        edit(lines)
    write(path, "\n".join(lines))
    print("  %-40s patched" % path.name)
    return True


def flush_edit(lines):
    start, end = method_range(lines, FLUSH_SIG)
    insert_after_prologue(lines, start, end, FLUSH_SNIPPET)


def buffer_edit(lines):
    start, end = method_range(lines, BUFFER_SIG)
    total, params = registers(lines, start, end)
    # v0 and v1 are used by the snippet; with one object argument that means >= 4 registers.
    ensure_registers(lines, start, end, params + 2)
    insert_after_prologue(lines, start, end, BUFFER_SNIPPET)


def init_edit(lines):
    start, end = method_range(lines, CONSTRUCTOR_SIG)
    total, params = registers(lines, start, end)
    if total is not None and total <= params:
        raise SystemExit("constructor at line %d has no local register for the patch" % (start + 1))
    returns = [i for i in range(start, end) if re.match(r"\s*return-void\s*$", lines[i])]
    if not returns:
        raise SystemExit("no return-void in the constructor")
    at = returns[-1]
    lines[at:at] = INIT_SNIPPET.rstrip("\n").split("\n")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--smali", required=True, help="disassembled classes5 directory")
    args = parser.parse_args()
    root = Path(args.smali)
    k = root / "com" / "waze" / "i" / "b" / "a" / "k.smali"
    w = root / "com" / "waze" / "i" / "b" / "a" / "w.smali"
    print("injecting the AARE guidance hooks into %s" % root)
    changed = patch(k, [flush_edit, buffer_edit])
    changed = patch(w, [init_edit]) or changed
    if not changed:
        print("nothing to do (already patched, or the files are missing)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
