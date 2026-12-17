#!/bin/sh
# Assemble each level's boss overlay (build/overlays.txt: "level source") against
# the main program's label table $1, giving build/levelN_ovl.bin.
set -e
cd "$(dirname "$0")/.."
python3 tools/make_syms.py "$1" > build/main_syms.inc
while read lv src; do
    [ -n "$lv" ] || continue
    (cd src && python3 ../tools/pp.py "$src" "${src%.s}_pp.asm" &&
     mads "${src%.s}_pp.asm" -o:../build/level${lv}_ovl.bin -l:../build/level${lv}_ovl.lst | grep -i "error\|overlay" || true)
    [ -s build/level${lv}_ovl.bin ] || { echo "overlay $src failed"; exit 1; }
done < build/overlays.txt
