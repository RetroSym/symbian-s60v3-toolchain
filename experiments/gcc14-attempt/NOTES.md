# Experiment: modern GCC 14 for arm-none-symbianelf (stopped, not needed)

Date: 2026-11-21, made for RetroTele's native crypto module. The aim was a current
compiler instead of the 2005 GCCE 3.4.3. It was dropped because GCCE 3.4.3
from this repo builds every module that was needed (RetroTele `tgnative.pyd`,
RetroTorch `torchhw.pyd`).

## What was done

Sources (checksums in [`SHA256SUMS`](SHA256SUMS), both still on the GNU mirrors):
- https://ftp.gnu.org/gnu/binutils/binutils-2.29.1.tar.xz
- https://ftp.gnu.org/gnu/gcc/gcc-14.2.0/gcc-14.2.0.tar.xz

`$WORK` below is the work folder (it had `dl/`, `build/`, `gcc/`).

**binutils 2.29.1: built and installed fine** (`arm-none-symbianelf-as`, `ld`, `objcopy` ...):

```sh
../binutils-2.29.1/configure --target=arm-none-symbianelf --prefix=$WORK/gcc \
  --disable-nls --disable-shared --disable-werror --disable-gdb
make && make install
```

2.29.1 is the last binutils release that still knows the `arm-*-symbianelf` target.

**GCC 14.2.0: configured, build stopped part-way** (killed during the in-tree GMP build, not a compiler error):

```sh
../gcc-14.2.0/configure --target=arm-none-symbianelf --prefix=$WORK/gcc \
  --enable-languages=c,c++ --without-headers --with-newlib \
  --disable-hosted-libstdcxx --disable-libstdcxx-pch --disable-nls --disable-shared \
  --disable-multilib --disable-threads --disable-libssp --disable-libgomp \
  --disable-libquadmath --disable-libatomic --with-arch=armv5t --with-float=soft \
  --with-pkgversion="RetroTele GCCE"
make all-gcc
```

GCC 14 still has `arm/symbian.h` in `config.gcc`, so the target is accepted.

## If someone picks this up again

- The output would be a bare C/C++ compiler. To link Symbian binaries it still
  needs the SDK's `.dso` import libraries and `elf2e32` (from this toolchain),
  and its ABI / EABI attributes would need checking against what `elf2e32` accepts.
- Symbian's GCCE builds use `-mapcs -march=armv5t -mthumb-interwork` with
  `__GCCE__`; see `s60_32/epoc32/tools/compilation_config/gcce.mk`.
- Logs from the attempt are in [`logs/`](logs/).
