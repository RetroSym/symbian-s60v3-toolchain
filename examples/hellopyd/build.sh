#!/bin/sh
# Builds hellopyd.pyd (GCCE, release) into out/. Run ../../setup.sh once first.
set -e
cd "$(dirname "$0")"
. ../../env.sh
cd group
bldmake bldfiles
abld build gcce urel
cd ..
mkdir -p out
cp "${EPOCROOT}epoc32/release/gcce/urel/hellopyd.pyd" out/
ls -la out
