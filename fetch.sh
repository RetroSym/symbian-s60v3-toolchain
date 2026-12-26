#!/bin/sh
# Puts every archive that setup.sh needs into downloads/ and checks it against
# SHA256SUMS. For each file that is missing, the sources are tried in order:
#   1. the GitHub release "archives" of this project, then of any extra
#      mirrors listed one per line in the git-ignored file .mirrors
#      ("owner/repo"; uses `gh` when logged in)
#   2. the original upstream / archive.org location
#   3. for the Nokia archives: the copy on RetroArchive
# Usage: sh fetch.sh            (all archives)
#        sh fetch.sh FILE...    (only these)
set -e
cd "$(dirname "$0")"
TOP=$(pwd)
mkdir -p downloads

# GitHub "owner/repo" list and the release tag that holds the archives.
# Override with: REPOS="me/fork" TAG=archives sh fetch.sh
MIRRORS=$( [ -f .mirrors ] && grep -v '^#' .mirrors | tr '\n' ' ' || true )
REPOS=${REPOS:-"RetroSym/symbian-s60v3-toolchain $MIRRORS"}
TAG=${TAG:-archives}

AO=https://archive.org/download/nokia_sdks_n_dev_tools
MS=https://www.martin.st/symbian
upstream() {
  case "$1" in
    gnu-csl-arm-*|gnupoc-package-*) echo "$MS/$1" ;;
    Nokia_Symbian_Belle_SDK_v1.0.zip) echo "$AO/nokia_symbian_belle_v1.0.zip" ;;
    *) echo "$AO/$1" ;;
  esac
}

RA=https://github.com/manojanasuri16/RetroArchive-vault/releases/download
backup() {
  case "$1" in
    S60_3rd_FP2_SDK_v1_1_1.zip) echo "$RA/s60-3.2-sdk-1.1.1/$1" ;;
    S60_3rd_sdk_fp1.zip) echo "$RA/s60-3.1-sdk-fp1/$1" ;;
    S60_3rd_Ed_SDK_FP2_API_Plug-In_Pack_LLA_1_3.zip) echo "$RA/s60-api-plugin-pack-1.3/$1" ;;
    Nokia_Symbian_Belle_SDK_v1.0.zip) echo "$RA/symbian-belle-sdk-1.0/nokia_symbian_belle_v1.0.zip" ;;
  esac
}

ok() {  # ok FILE: the file is present and its checksum matches
  [ -f "downloads/$1" ] || return 1
  want=$(grep "  $1\$" SHA256SUMS | cut -d' ' -f1)
  [ -n "$want" ] || { echo "!! $1 is not listed in SHA256SUMS"; return 1; }
  have=$(sha256sum "downloads/$1" | cut -d' ' -f1)
  [ "$want" = "$have" ]
}

get() {
  f=$1
  ok "$f" && { echo "ok      $f"; return 0; }
  rm -f "downloads/$f"
  for r in $REPOS; do
    if command -v gh >/dev/null 2>&1 && gh auth status >/dev/null 2>&1; then
      gh release download "$TAG" -R "$r" -p "$f" -D downloads --clobber >/dev/null 2>&1 || true
    else
      curl -sfL -o "downloads/$f" "https://github.com/$r/releases/download/$TAG/$f" || rm -f "downloads/$f"
    fi
    ok "$f" && { echo "github  $f  ($r)"; return 0; }
    rm -f "downloads/$f"
  done
  u=$(upstream "$f")
  echo "fetch   $f  <- $u"
  sh "$TOP/tools/pget.sh" "$u" "downloads/$f" 8 >/dev/null ||
    curl -fL --retry 3 --connect-timeout 20 --speed-limit 1000 --speed-time 60 -o "downloads/$f" "$u"
  ok "$f" && { echo "ok      $f"; return 0; }
  u=$(backup "$f")
  if [ -n "$u" ]; then
    rm -f "downloads/$f"
    echo "backup  $f  <- $u"
    curl -fL --retry 5 -o "downloads/$f" "$u"
    ok "$f" && { echo "ok      $f"; return 0; }
  fi
  echo "!! $f: download failed or checksum mismatch"; return 1
}

if [ $# -gt 0 ]; then FILES="$*"; else FILES=$(cut -d' ' -f3 SHA256SUMS); fi
fail=0
for f in $FILES; do get "$f" || fail=1; done
exit $fail
