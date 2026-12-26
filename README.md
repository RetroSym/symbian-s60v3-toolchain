# Symbian S60 3rd Edition toolchain (**FP2 + FP1**) for modern Linux

> Builds for **S60 3rd Edition FP2** (S60 3.2, Symbian OS 9.3, e.g. **Nokia N79**) and,
> as an optional second SDK, **S60 3rd Edition FP1** (S60 3.1, Symbian OS 9.2,
> e.g. **Nokia N82**, N95, E51). See [Which phones](#which-phones-fp1-vs-fp2).

This is a working **Symbian C++ toolchain for S60 3rd Edition** that runs on a
**2026 x86_64 Linux** (tested on Manjaro with host GCC 16). It can build:

- native Symbian DLLs / EXEs (GCCE, `armv5` / `gcce urel`)
- native **Python for S60 1.4.5** extension modules (`.pyd`), the main reason this exists

Two SDKs sit side by side and share the same compiler and tools. Pick one per shell:

| Source this | `EPOCROOT` | For |
|---|---|---|
| `. ./env.sh` | `s60_32/` (S60 3.2, FP2) | N79, N85, E75, ... (default) |
| `. ./env-fp1.sh` | `s60_31/` (S60 3.1, FP1) | N82, N95, E51, ... |

The pieces are all from 2005–2010 and are getting hard to find. Nokia's
download sites are gone, Forum Nokia is gone, and the Symbian Foundation is
gone. This repository keeps **every original archive** (in its Releases, with
checksums, except the Nokia ones, which `fetch.sh` gets from archive.org), plus a
script that turns them into a toolchain in about a minute, and all the fixes that
15-year-old code needs to build on a current system.

Everything installs **inside the repository folder**. Nothing goes to `/usr`, `/opt` or `$HOME`.

---

## Contents

- [Which phones (FP1 vs FP2)](#which-phones-fp1-vs-fp2)
- [Quick start](#quick-start)
- [Host packages](#host-packages)
- [What setup.sh does](#what-setupsh-does)
- [Directory layout](#directory-layout)
- [Using the toolchain](#using-the-toolchain)
- [Writing a native PyS60 module (.pyd)](#writing-a-native-pys60-module-pyd)
- [Packaging into a .sis](#packaging-into-a-sis)
- [Fixes needed on modern Linux](#fixes-needed-on-modern-linux)
- [Troubleshooting](#troubleshooting)
- [The archives](#the-archives)
- [Maintaining the release](#maintaining-the-release)
- [Experiments](#experiments)
- [Credits](#credits)
- [Licence](#licence)

---

## Which phones (FP1 vs FP2)

S60 3rd Edition has three releases. Binaries built against a **newer** SDK can
use APIs that an older phone does not have, so build against the SDK of the
oldest edition you want to support. Run `*#0000#` on the phone to see its
firmware; the edition is fixed per model:

| Edition | Symbian OS | Example phones | SDK | This repo |
|---|---|---|---|---|
| S60 3rd Edition (initial) | 9.1 | N73, N80, N93, E60, E61, E70, 3250, 5500 | S60 3.0 | no |
| S60 3rd Edition **FP1** | 9.2 | **N82**, N95, N81, E51, E71, E63, E66, 6120c, 6124c | S60 3.1 | **yes** (`s60_31/`, optional) |
| S60 3rd Edition **FP2** | 9.3 | **N79**, N85, N96, N78, E75, E52, E55, E72, 6220c, 6210n, 5320, 5630 | S60 3.2 | **yes** |

- The compiler (GCCE 3.4.3) and the native tools are the same for all three;
  only the SDK (`EPOCROOT`) differs. GnuPoc also ships `install_gnupoc_s60_31`
  for the FP1 SDK.
- The FP1 SDK is `S60_3rd_sdk_fp1.zip` on archive.org (372 MB; the 3.1 C++ SDK). `setup.sh`
  fetches it and installs it into `s60_31/` as a second `EPOCROOT`; source `env-fp1.sh`
  to build against it. Skip it with `WITH_FP1=0 sh setup.sh`. Use it as a compile check
  that code uses no FP2-only API (e.g. ECam *Advanced Settings* does not exist on FP1:
  build the `_fp1` variant of such a module). The FP1 `e32def.h` gets the same one-line
  fix as FP2 so plain-C PyS60 modules compile.
- A `.pyd` that uses only APIs that exist in 3.1 (like `examples/hellopyd`) will
  usually load on FP1 too. It is still safer to build FP1 binaries with the FP1 SDK.
- **Python for S60 1.4.5** has one 3rd Edition runtime for all three
  (`PythonForS60_1_4_5_3rdEd.sis`).

### Supporting FP1 and FP2 with one code base

Build against **FP1** when you want one binary for both phones: anything that
compiles on FP1 only uses APIs that FP2 also has. Things to watch:

- FP2-only APIs, for example ECam *Advanced Settings* (flash / video light), do not exist
  on FP1. Put them in a separate module (`foo.pyd` for FP2, `foo_fp1.pyd` for FP1) and
  pick one at run time.
- The `.pkg` platform dependency must say S60 3rd Edition (3.0 / 3.1), not 3.2 only,
  or an FP1 phone refuses the install.
- Plain Python for S60 code needs nothing special: the PyS60 1.4.5 runtime is the same
  for both.
- Compile-check in a scratch copy of the project: `abld` writes per-`EPOCROOT` files
  into the project's `group/` folder, so building the same tree with both SDKs mixes them up.

Checked against FP1 with this toolchain: a `.pyd` with C code (`tgnative`), a plain
EXE (`rscfix`), and an FP1 camera module (`torchhw_fp1`).

## Quick start

```sh
git clone https://github.com/RetroSym/symbian-s60v3-toolchain.git
cd symbian-s60v3-toolchain
sh setup.sh                    # fetches + checks the archives, builds everything
                               # (WITH_FP1=0 sh setup.sh skips the optional FP1 SDK, 355 MB)
. ./env.sh                     # EPOCROOT and PATH for this shell (FP2)
# . ./env-fp1.sh               # ...or the FP1 SDK instead
sh examples/hellopyd/build.sh  # -> examples/hellopyd/out/hellopyd.pyd
```

If `setup.sh` ends with `Symbian toolchain ready`, the toolchain works.
Running it again is safe: steps that are already done are skipped.

## Host packages

| Need | Manjaro / Arch | Debian / Ubuntu |
|---|---|---|
| InstallShield unpacker (for the SDK's `data*.cab`) | `unshield` | `unshield` |
| host compilers + make | `base-devel` | `build-essential` |
| perl (the SDK build system is perl) | `perl` | `perl` |
| flex, bison | `flex bison` | `flex bison` |
| zlib headers | `zlib` | `zlib1g-dev` |
| unzip, curl | `unzip curl` | `unzip curl` |
| **32-bit glibc** (the 2005 compiler is an i686 binary) | `lib32-glibc` (enable `[multilib]`) | `sudo dpkg --add-architecture i386 && sudo apt install libc6:i386` |
| optional: GitHub CLI (for `tools/publish-release.sh`) | `github-cli` | `gh` |

Wine is **not** needed: all the tools that normally run under Wine (`elf2e32`,
`rcomp`, `bmconv`, `uidcrc`, ...) are built natively from GnuPoc source.

```sh
# Manjaro / Arch, everything at once
sudo pacman -S --needed base-devel unshield perl flex bison zlib unzip curl lib32-glibc
```

## What setup.sh does

0. **`fetch.sh`** puts the archives into `downloads/` and checks each one against
   [`SHA256SUMS`](SHA256SUMS). For a missing file it tries this repo's GitHub
   release `archives`, then the original upstream / archive.org URL, then (Nokia files only) the copy on
   [RetroArchive](https://retrosym.github.io/RetroArchive/sdks/). Archives you already have can simply be copied
   into `downloads/` first.
1. **Compiler:** unpacks CodeSourcery GCCE 3.4.3 (`arm-none-symbianelf`, 2005Q1C) into `csl-gcc/`.
2. **Native SDK tools:** builds GnuPoc's `elf2e32`, `petran`/`uidcrc`, `bmconv`,
   `rcomp`, `mifconv`, `genstubs`, ... into `csl-gcc/bin/`. During this step the
   host `gcc`/`g++` are wrapped by `compat-bin/` so that they compile as gnu89 / gnu++98.
3. **S60 3.2 SDK:** GnuPoc's `install_gnupoc_s60_32` unpacks the Windows
   InstallShield SDK with `unshield` into `s60_32/` (this is `EPOCROOT`) and
   patches it for Linux (case-sensitive file names, perl build scripts).
   `install_wrapper` creates `gnupoc-bin/` (`bldmake`, `abld`, ...). The old
   `defined(%hash)` perl is then fixed for modern perl.
4. **PyS60 1.4.5 SDK plugin:** copies `Python.h` & co. into
   `s60_32/epoc32/include/python/` and `python222.dso` into the `armv5` lib folder.
5. **FP2 API Plug-In Pack:** adds the ECam *Advanced Settings* API
   (`ecamadvancedsettings.h`, `ecamadvsettings.lib`) to the SDK. The public SDK
   does not ship it; it is needed for camera flash / video light control.
6. **S60 3.1 (FP1) SDK** (optional, on by default): GnuPoc's `install_gnupoc_s60_31` unpacks
   `S60_3rd_sdk_fp1.zip` into `s60_31/`, fixes the perl scripts, applies the same
   `e32def.h` fix as FP2 and copies the PyS60 headers and `python222.dso` in.
7. Writes **`env.sh`** and **`env-fp1.sh`**.

## Directory layout

```
setup.sh, fetch.sh   the scripts (committed)
SHA256SUMS           checksums of every archive (committed)
SOURCES.md           where each archive came from, licences, credits (committed)
tools/pget.sh        parallel ranged downloader for slow archive.org transfers
examples/hellopyd/   minimal native PyS60 module, a test of the whole chain
experiments/         notes on things that were tried and did not work out

downloads/           the archives                         (git-ignored)
csl-gcc/             compiler + native SDK tools           (generated)
gnupoc/              unpacked GnuPoc package               (generated)
gnupoc-bin/          bldmake / abld wrappers               (generated)
compat-bin/          host gcc/g++ wrappers                 (generated)
s60_32/              S60 3.2 SDK = EPOCROOT                (generated)
s60_31/              S60 3.1 (FP1) SDK, optional EPOCROOT  (generated)
pys60-sdk-src/, apipack/   unpacked plugins                (generated)
env.sh, env-fp1.sh   EPOCROOT + PATH (FP2 / FP1)           (generated)
```

## Using the toolchain

```sh
. /path/to/symbian-s60v3-toolchain/env.sh
cd myproject/group          # the folder with bld.inf
bldmake bldfiles
abld build gcce urel        # release build for the phone (ARMv5, GCCE)
ls $EPOCROOT/epoc32/release/gcce/urel/
```

Other projects can point at the toolchain with a variable instead of a fixed path, for example:

```sh
S=${SYMBIAN_SDK:-$HOME/symbian-s60v3-toolchain}
export EPOCROOT=$S/s60_32/            # the trailing slash matters (s60_31/ for FP1)
export PATH=$S/gnupoc-bin:$S/csl-gcc/bin:$PATH
```

Notes:
- `EPOCROOT` **must end with `/`**.
- Only the `gcce` target works. `winscw` (the emulator) needs the Windows-only
  CodeWarrior compiler, and `armv5` needs ARM RVCT.
- `abld build gcce udeb` (debug) works too, but phones run `urel`.
- `makesis` is not built because it needs OpenSSL 1.0. To package, use **ensymble** (see below).

## Writing a native PyS60 module (.pyd)

See [`examples/hellopyd/`](examples/hellopyd/). The rules PyS60 1.4.5 (3rd Edition) enforces:

- **`TARGET foo.pyd`, `TARGETTYPE dll`, `UID 0x1000008d <your-uid>`**. Use a
  unique UID per DLL. `0xE0000000`–`0xEFFFFFFF` is the self-signed / test range.
- **Export `initfoo` at ordinal 1.** PyS60 loads modules with
  `imp.load_dynamic` and calls ordinal 1. Put `EXPORTS initfoo @ 1 NONAME`
  in `eabi/foo.def` and use `NOSTRICTDEF` in the `.mmp`.
- **Capabilities:** a DLL must have *at least* every capability of the process
  that loads it. A self-signed build can have `LocalServices NetworkServices
  ReadUserData WriteUserData UserEnvironment`. Give the DLL all of those so any
  self-signed Python app can load it.
- `EPOCALLOWDLLDATA` if you have writable static data.
- `LIBRARY python222.lib euser.lib ...`, with includes from
  `\epoc32\include\python` and `\epoc32\include\libc`.
- The C API is **Python 2.2**: no `PyBool`, no `PyModule_AddIntConstant` niceties,
  `METH_NOARGS`/`METH_VARARGS` are fine.
- On the phone the file goes to **`C:\sys\bin\foo.pyd`**. Only the installer can
  write there, so it must be inside a `.sis`.

Lessons from real apps (RetroTorch, RetroTele):
- Hardware APIs (camera, lights) called while the UI is drawing can kill the
  process with no Python error. Initialise hardware after the UI is up.
- Callbacks arrive through the active scheduler while Python waits
  (`e32.ao_sleep`, `Ao_lock`). Never call into Python from a callback; set state
  and let Python poll it.

## Packaging into a .sis

GnuPoc's `makesis` is skipped (OpenSSL 1.0). Use
[**ensymble**](https://code.google.com/archive/p/ensymble/) (Python 2) `py2sis`,
and put the `.pyd` into the package with `--extrasdir`:

```sh
mkdir -p extras/sys/bin && cp out/foo.pyd extras/sys/bin/
python2 ensymble.py py2sis --uid=0xE.......  --appname=MyApp --version=1.0.0 \
  --caps=LocalServices+NetworkServices+ReadUserData+WriteUserData+UserEnvironment \
  --extrasdir=extras --cert=cert.pem --privkey=key.pem  app_dir/  MyApp.sis
```

A self-signed certificate valid from 2008 to 2037 keeps working when the phone's
clock is wrong:

```sh
openssl req -x509 -newkey rsa:1024 -sha1 -nodes -not_before 20080101000000Z \
  -not_after 20371231000000Z -subj "/CN=MyApp" -keyout key.pem -out cert.pem
openssl rsa -in key.pem -traditional -out key.pem
```

The phone needs **Python for S60 1.4.5** installed. Its `.sis` files are inside
`downloads/PyS60_1.4.5.zip`. For the N79 / S60 3rd FP2 use
`PythonForS60_1_4_5_3rdEd.sis` and `PythonScriptShell_1_4_5_3rdEd.SIS`.

## Fixes needed on modern Linux

All of these are applied automatically by `setup.sh`. They are listed here so
they are not lost:

| Problem | Fix |
|---|---|
| GnuPoc tools (2010 C/C++) fail with modern GCC defaults | `compat-bin/gcc`: `-std=gnu89 -fcommon -Wno-error=implicit-function-declaration,int-conversion,incompatible-pointer-types`; `compat-bin/g++`: `-std=gnu++98 -fpermissive -fcommon` |
| `bmconv`: `ordered comparison of pointer with integer zero` is a hard error in current GCC (`-fpermissive` does not help) | `sed 's/(foundPath > 0)/(foundPath != 0)/'` in `bmconv-1.1.0-2/src/pbmcomp.cpp` |
| `makesis-4` needs OpenSSL 1.0 | skipped, use ensymble |
| GnuPoc's patched `make-3.81` does not build | skipped; `extmake` → `/usr/bin/make` (only used for icon makefiles) |
| `install_eka2_tools` refuses to run unless invoked exactly as `./install_eka2_tools` | the check is patched out in a filtered copy, `install_eka2_tools_nosis` |
| SDK perl: `defined(%hash)` / `defined(@array)` is fatal in perl ≥ 5.22 | `perl -pi` over `epoc32/tools/*.pm,*.pl` |
| GnuPoc wrapper expects the compiler in `~/csl-gcc` | `EKA2TOOLS=` in `gnupoc-bin/gnupoc-common.sh` rewritten to this folder |
| ECam advanced settings missing from the public SDK | copied from the FP2 API Plug-In Pack |
| PyS60 headers / `python222.dso` not in the SDK | copied from the PyS60 1.4.5 SDK plugin |

## Troubleshooting

- **`arm-none-symbianelf-gcc: No such file or directory`** although the file
  exists: the 32-bit loader is missing. Install `lib32-glibc` / `libc6:i386`.
- **`unshield: command not found`**: install `unshield`.
- **checksum mismatch in fetch.sh**: the download was cut off. Delete the file in
  `downloads/` and run again. archive.org is slow; `tools/pget.sh` downloads in parallel ranges.
- **`abld` can't find `epoc32`**: `EPOCROOT` is not set or lacks its trailing `/`. Source `env.sh`.
- **The .pyd builds but `import foo` fails on the phone**: check the
  ordinal-1 export (`.def`), the capabilities (they must include the app's) and
  that the file landed in `C:\sys\bin`.
- **Building on a different distro or GCC** gives a new error in a GnuPoc tool:
  add the flag to `compat-bin` (setup.sh, step 2) or a `sed` patch next to the
  bmconv one, and send a PR.

## The archives

The openly licensed ones are attached to the GitHub Release **`archives`**; the two
Nokia ones are downloaded from archive.org. See [`SOURCES.md`](SOURCES.md) for the
origin, licence and checksum of each one.

| File | Size | What it is |
|---|---|---|
| `gnu-csl-arm-2005Q1C-arm-none-symbianelf-i686-pc-linux-gnu.tar.bz2` | 10 MB | CodeSourcery GCCE 3.4.3 compiler |
| `gnupoc-package-1.22.tar.gz` | 9 MB | GnuPoc: SDK installers and native tool sources |
| `S60_3rd_FP2_SDK_v1_1_1.zip` | 466 MB | Nokia S60 3rd Edition FP2 SDK v1.1.1 (= `S60_SDK_3.2_v1.1.1_en.zip`) |
| `S60_3rd_Ed_SDK_FP2_API_Plug-In_Pack_LLA_1_3.zip` | 22 MB | Nokia FP2 API Plug-In Pack 1.3 |
| `S60_3rd_sdk_fp1.zip` | 355 MB | Nokia S60 3rd Edition FP1 SDK (3.1), optional, from archive.org |
| `PyS60_1.4.5.zip` | 26 MB | Python for S60 1.4.5: phone `.sis` files + SDK plugin |

## Maintaining the release

```sh
sh tools/publish-release.sh   # uploads the openly licensed archives + SHA256SUMS
```

Optional extra mirrors (for example a fork of your own) can be listed one per
line as `owner/repo` in a local, git-ignored `.mirrors` file. `fetch.sh` also
looks in them, and `publish-release.sh` uploads all archives to them.

## Experiments

[`experiments/gcc14-attempt/`](experiments/gcc14-attempt/) holds the notes from building a
modern GCC 14 + binutils 2.29 for `arm-none-symbianelf`. Binutils worked. The GCC
build was stopped before it finished, and GCCE 3.4.3 turned out to be enough.

For Symbian^3 phones such as the Nokia 808, with GCC 12.1 and C++17, see
[symbian3-toolchain-linux](https://github.com/RetroSym/symbian3-toolchain-linux).

## Setting this up with an AI agent

[symbian-dev-kit](https://github.com/RetroSym/symbian-dev-kit) has an `AGENTS.md`, a portable skill and a short guide, so Claude Code (or Codex, Cursor, Gemini CLI) can run this setup and build apps for you.

## Credits

- **Martin Storsjö** for [GnuPoc](https://www.martin.st/symbian/), which made
  Symbian development on Linux possible, and for hosting the CSL compiler.
- **CodeSourcery** (now Mentor / Siemens) for the GCCE `arm-none-symbianelf` toolchain.
- **Nokia** for the S60 SDK, the API Plug-In Packs and Python for S60.
- **The Internet Archive** and the uploader of the
  [`nokia_sdks_n_dev_tools`](https://archive.org/details/nokia_sdks_n_dev_tools) collection.
- **Jussi Ylänen** for [ensymble](https://code.google.com/archive/p/ensymble/).

## Projects built with this toolchain

- [RetroTele](https://github.com/RetroSym/RetroTele), [RetroSend](https://github.com/RetroSym/RetroSend) and [RetroTorch](https://github.com/RetroSym/RetroTorch): the N79 apps.
- [telegram-call-engine-c](https://github.com/RetroSym/telegram-call-engine-c), [mtproto-py22](https://github.com/RetroSym/mtproto-py22), [opus-symbian-s60](https://github.com/RetroSym/opus-symbian-s60), [symbian-s60v3-media-notes](https://github.com/RetroSym/symbian-s60v3-media-notes), [symbian-torch-pyd](https://github.com/RetroSym/symbian-torch-pyd), [localsend-py22](https://github.com/RetroSym/localsend-py22) and [pys60-toolbox](https://github.com/RetroSym/pys60-toolbox): reusable parts extracted from them.
- Everything is listed on [RetroArchive](https://retrosym.github.io/RetroArchive/) (see the [Open source page](https://retrosym.github.io/RetroArchive/opensource/)).

## Credit

If you build on this, a link back to this repository is appreciated.

## Licence

The scripts, docs and examples in this repository are under the [MIT licence](LICENSE).
The third-party archives in the Releases, and everything `setup.sh` unpacks from
them, keep their original licences; see [`SOURCES.md`](SOURCES.md).
