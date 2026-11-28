#!/bin/sh
# One-time setup of a Symbian C++ toolchain for S60 3rd Edition FP2 (+ optional FP1)
# (S60 3.2, e.g. Nokia N79 / N85 / E75 / 6220c) on a modern x86_64 Linux,
# using GnuPoc (https://www.martin.st/symbian/). Everything is installed
# inside this directory; nothing goes to the system or to $HOME.
#
#   csl-gcc/      CodeSourcery GCCE 3.4.3 (arm-none-symbianelf) + native
#                 SDK tools (elf2e32, rcomp, bmconv, uidcrc, ...)
#   s60_32/       the S60 3.2 SDK (EPOCROOT), patched for Linux
#   gnupoc-bin/   bldmake / abld wrappers
#   compat-bin/   host gcc/g++ wrappers (old C/C++ standard) used while building
#
# Archives come from downloads/ (fetched by fetch.sh, checked against SHA256SUMS).
# Host needs: unshield, perl, make, gcc/g++, flex, bison, zlib, unzip, curl,
#             and 32-bit glibc (the 2005 compiler binaries are i686).
# Safe to run again: every step is skipped when it is already done.
set -e
cd "$(dirname "$0")"
TOP=$(pwd)
for t in unshield perl make gcc g++ unzip curl; do
  command -v $t >/dev/null || { echo "missing host tool: $t (see README.md, 'Host packages')"; exit 1; }
done

# 0. the archives
sh ./fetch.sh

# 1. compiler (prebuilt 32-bit Linux binaries)
[ -x csl-gcc/bin/arm-none-symbianelf-gcc ] || {
  mkdir -p csl-gcc; tar xjf downloads/gnu-csl-arm-2005Q1C-arm-none-symbianelf-i686-pc-linux-gnu.tar.bz2 -C csl-gcc; }
csl-gcc/bin/arm-none-symbianelf-gcc --version | head -1 || {
  echo "the i686 compiler does not run: install 32-bit glibc (lib32-glibc / libc6:i386)"; exit 1; }

# 2. native SDK tools (elf2e32, rcomp, makesis, ...) built from GnuPoc source.
# That code is from ~2010: wrap the host compilers with old-standard flags.
mkdir -p compat-bin
printf '#!/bin/sh\nexec /usr/bin/g++ -std=gnu++98 -fpermissive -w -fcommon "$@"\n' > compat-bin/g++
printf '#!/bin/sh\nexec /usr/bin/gcc -std=gnu89 -w -fcommon -Wno-error=implicit-function-declaration -Wno-error=int-conversion -Wno-error=incompatible-pointer-types "$@"\n' > compat-bin/gcc
cp compat-bin/g++ compat-bin/c++; cp compat-bin/gcc compat-bin/cc
chmod +x compat-bin/*
export PATH="$TOP/compat-bin:$PATH"
[ -d gnupoc/gnupoc-package-1.22 ] || { mkdir -p gnupoc; tar xzf downloads/gnupoc-package-1.22.tar.gz -C gnupoc; }
# makesis is skipped: it needs OpenSSL 1.0 (ensymble makes .sis files anyway).
# petran/bmconv/rcomp are built separately below; make-3.81 is not needed.
if [ ! -x csl-gcc/bin/elf2e32 ]; then
  T=gnupoc/gnupoc-package-1.22/tools
  grep -v 'makesis-4' $T/install_eka2_tools | grep -v 'petran-1.1.0 &&' | grep -v 'bmconv-1.1.0-2 &&' |
    grep -v 'rcomp-7.0.1 &&' | grep -v 'make-3.81' > $T/install_eka2_tools_nosis
  ln -sf /usr/bin/make "$TOP/csl-gcc/bin/extmake"   # patched make 3.81 is only for icon makefiles
  # bmconv: "pointer > 0" is a hard error in current GCC, even with -fpermissive
  sed -i 's/(foundPath > 0)/(foundPath != 0)/' $T/bmconv-1.1.0-2/src/pbmcomp.cpp
  [ -x csl-gcc/bin/uidcrc ] || (cd $T/petran-1.1.0 && make && cp e32uid/uidcrc "$TOP/csl-gcc/bin")
  [ -x csl-gcc/bin/bmconv ] || (cd $T/bmconv-1.1.0-2 && make && cp src/bmconv "$TOP/csl-gcc/bin")
  [ -x csl-gcc/bin/rcomp ] || (cd $T/rcomp-7.0.1 && make && cp src/rcomp "$TOP/csl-gcc/bin")
  (cd $T && sed -i 's#\$0 != "./install_eka2_tools"#0 = 1#' install_eka2_tools_nosis && sh ./install_eka2_tools_nosis "$TOP/csl-gcc")
fi

# 3. the S60 3.2 SDK, unpacked (unshield) and patched for Linux
[ -d s60_32/epoc32 ] || (cd gnupoc/gnupoc-package-1.22/sdks &&
  ./install_gnupoc_s60_32 "$TOP/downloads/S60_3rd_FP2_SDK_v1_1_1.zip" "$TOP/s60_32")
[ -x gnupoc-bin/abld ] || (cd gnupoc/gnupoc-package-1.22/sdks && ./install_wrapper "$TOP/gnupoc-bin")
# the wrapper looks for the compiler in ~/csl-gcc; point it here
sed -i "s#^EKA2TOOLS=.*#EKA2TOOLS=$TOP/csl-gcc/bin#" gnupoc-bin/gnupoc-common.sh
# old SDK perl uses defined(%hash) / defined(@array), an error in modern perl
find s60_32/epoc32/tools -name "*.pm" -o -name "*.pl" | xargs perl -pi -e 's/\bdefined\s*\(\s*([%@])/(\1/g; s/\bdefined\s+([%@])/\1/g'

# 3b. the S60 3.1 (3rd Edition FP1, Nokia N82/N95/E61...) SDK, second EPOCROOT.
# Optional compile-time check that code uses no FP2-only API (skip with WITH_FP1=0)
if [ "${WITH_FP1:-1}" = 1 ] && [ ! -d s60_31/epoc32 ]; then
  sh ./fetch.sh S60_3rd_sdk_fp1.zip
  (cd gnupoc/gnupoc-package-1.22/sdks &&
    ./install_gnupoc_s60_31 "$TOP/downloads/S60_3rd_sdk_fp1.zip" "$TOP/s60_31")
  find s60_31/epoc32/tools -name "*.pm" -o -name "*.pl" | xargs perl -pi -e 's/\bdefined\s*\(\s*([%@])/(\1/g; s/\bdefined\s+([%@])/\1/g'
  # plain C (PyS60 modules) cannot use the magic-value initializer in e32def.h; same fix as FP2
  sed -i 's/^static const char\* const KSuppressPlatSecDiagnostic = KSuppressPlatSecDiagnosticMagicValue;/static const char* const KSuppressPlatSecDiagnostic = (const char*)1;/' s60_31/epoc32/include/e32def.h
  if [ ! -f s60_31/epoc32/include/python/Python.h ] && [ -d pys60-sdk-src/files ]; then
    cp -r pys60-sdk-src/files/epoc32/include/python s60_31/epoc32/include/
    cp pys60-sdk-src/files/epoc32/release/armv5/lib/python222*.dso s60_31/epoc32/release/armv5/lib/
  fi
fi

# 4. PyS60 1.4.5 SDK plugin: headers and python222.dso (for native .pyd modules)
if [ ! -f s60_32/epoc32/include/python/Python.h ]; then
  mkdir -p pys60-sdk-src && cd pys60-sdk-src
  unzip -qo ../downloads/PyS60_1.4.5.zip PythonForS60_1_4_5_SDK_3rdEd.zip
  unzip -qo PythonForS60_1_4_5_SDK_3rdEd.zip
  mkdir -p files && unzip -qo PythonForS60_SDK_3rdEd/sdk_files.zip -d files
  cp -r files/epoc32/include/python ../s60_32/epoc32/include/
  cp files/epoc32/release/armv5/lib/python222*.dso ../s60_32/epoc32/release/armv5/lib/
  if [ -d ../s60_31/epoc32 ]; then
    cp -r files/epoc32/include/python ../s60_31/epoc32/include/
    cp files/epoc32/release/armv5/lib/python222*.dso ../s60_31/epoc32/release/armv5/lib/
  fi
  cd ..
fi

# 5. ECam advanced settings (CCameraAdvancedSettings: flash modes incl. video light),
#    from the FP2 API Plug-In Pack (not in the public SDK)
if [ ! -f s60_32/epoc32/include/ecamadvancedsettings.h ]; then
  mkdir -p apipack/x/adv && unzip -qo downloads/S60_3rd_Ed_SDK_FP2_API_Plug-In_Pack_LLA_1_3.zip \
    SymbianOnboardCameraAdvancedSettingsAPI.zip -d apipack
  unzip -qo apipack/SymbianOnboardCameraAdvancedSettingsAPI.zip -d apipack/x/adv
  cp apipack/x/adv/epoc32/include/* s60_32/epoc32/include/
  cp apipack/x/adv/epoc32/release/armv5/lib/* s60_32/epoc32/release/armv5/lib/
fi

# env.sh: source it to get the toolchain in a shell
cat > env.sh <<EOF
# source this file:  . $TOP/env.sh
export EPOCROOT=$TOP/s60_32/
export PATH=$TOP/gnupoc-bin:$TOP/csl-gcc/bin:\$PATH
EOF
cat > env-fp1.sh <<EOF
# source this file for the S60 3rd FP1 (3.1) SDK:  . $TOP/env-fp1.sh
export EPOCROOT=$TOP/s60_31/
export PATH=$TOP/gnupoc-bin:$TOP/csl-gcc/bin:\$PATH
EOF
echo "Symbian toolchain ready: EPOCROOT=$TOP/s60_32/   (. ./env.sh to use it)"
