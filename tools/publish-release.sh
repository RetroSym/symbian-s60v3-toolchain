#!/bin/sh
# Maintainer script: creates / refreshes the GitHub release "archives".
# This repo's release gets only the openly licensed archives. Each extra mirror
# listed in the git-ignored file .mirrors ("owner/repo", one per line) gets all
# of them. Needs `gh auth login`. Re-running is safe (--clobber).
#   sh tools/publish-release.sh
set -e
cd "$(dirname "$0")/.."
PUBLIC=${PUBLIC:-manojanasuri16/symbian-s60v3-toolchain}
MIRRORS=$( [ -f .mirrors ] && grep -v '^#' .mirrors || true )
TAG=archives

OPEN="gnu-csl-arm-2005Q1C-arm-none-symbianelf-i686-pc-linux-gnu.tar.bz2
gnupoc-package-1.22.tar.gz
PyS60_1.4.5.zip"
ALL=$(cut -d' ' -f3 SHA256SUMS)

sh ./fetch.sh   # makes sure every archive is here and matches SHA256SUMS

publish() {  # publish REPO NOTE FILES...
  repo=$1; note=$2; shift 2
  gh release view "$TAG" -R "$repo" >/dev/null 2>&1 ||
    gh release create "$TAG" -R "$repo" --title "Original archives" --notes "$note" --latest=false
  for f in "$@"; do
    echo "upload $repo: $f"
    gh release upload "$TAG" -R "$repo" "downloads/$f" --clobber
  done
  gh release upload "$TAG" -R "$repo" SHA256SUMS --clobber
}

NOTE_PUB="Original, unmodified archives used by setup.sh (openly licensed ones only). \
Checksums: SHA256SUMS. The Nokia SDK and API Plug-In Pack are fetched from archive.org; see SOURCES.md."
NOTE_ALL="Original, unmodified archives used by setup.sh: all of them, including the Nokia \
S60 3rd FP2 SDK and the FP2 API Plug-In Pack. Checksums: SHA256SUMS."

publish "$PUBLIC" "$NOTE_PUB" $OPEN
for m in $MIRRORS; do publish "$m" "$NOTE_ALL" $ALL; done
echo "done"
