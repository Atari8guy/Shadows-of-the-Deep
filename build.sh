#!/bin/sh
# Build Shadows of the Deep: assets (Python 3 + Pillow), preprocess, MADS,
# the bosses' code overlays, then the 1MB Atarimax cartridge image
# (build/sotd.car + build/sotd.rom).
set -e
cd "$(dirname "$0")/tools" && python3 build_assets.py
cd ../cart && mads stub.asm -o:stub.bin && mads loader.asm -o:loader.bin
cd ../src && python3 ../tools/pp.py sotd.s sotd_pp.asm
mads sotd_pp.asm -o:../build/sotd.xex -l:../build/sotd.lst -t:../build/sotd.lab
cd .. && sh tools/build_ovl.sh build/sotd.lab
python3 tools/make_car.py build/sotd.xex build

# The whole-game XEX (build/sotd_full.xex): the levels crunched into extended
# RAM banks.  Its code sits at other addresses, so the overlays are assembled
# again against its labels, and the banks packed again with them.
python3 tools/make_xfull.py
cd src && mads -d:XFULL=1 sotd_pp.asm -o:../build/sotd_full.xex -l:../build/sotd_full.lst -t:../build/sotd_full.lab | grep -i "error" || true
cd .. && sh tools/build_ovl.sh build/sotd_full.lab
python3 tools/make_xfull.py
cd src && mads -d:XFULL=1 sotd_pp.asm -o:../build/sotd_full.xex -l:../build/sotd_full.lst -t:../build/sotd_full.lab | grep -i "error\|code\|xex" || true
cd ..
