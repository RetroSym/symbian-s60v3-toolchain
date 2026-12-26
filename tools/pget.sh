#!/bin/sh
# Parallel ranged download: pget.sh URL OUTFILE [PARTS]
# Gives up (exit 1) when a part fails 10 times, so the caller can try another source.
set -e
URL=$1; OUT=$2; N=${3:-16}
REAL=$(curl -sfIL --connect-timeout 20 -o /dev/null -w '%{url_effective}' "$URL")
LEN=$(curl -sfIL --connect-timeout 20 "$REAL" | grep -i '^content-length' | tail -1 | tr -dc 0-9)
[ -n "$LEN" ] || { echo "no length for $URL"; exit 1; }
PART=$(( (LEN + N - 1) / N ))
i=0; pids=""
while [ $i -lt $N ]; do
  s=$(( i * PART )); e=$(( s + PART - 1 )); [ $e -ge $LEN ] && e=$((LEN - 1))
  ( n=0; until curl -sfL --retry 3 --connect-timeout 20 --speed-limit 1000 --speed-time 60 -r $s-$e -o "$OUT.part$i" "$REAL" && [ $(stat -c %s "$OUT.part$i") -eq $((e - s + 1)) ]; do
      n=$((n + 1)); [ $n -lt 10 ] || exit 1; sleep 3; done ) &
  pids="$pids $!"; i=$((i + 1))
done
bad=0; for p in $pids; do wait $p || bad=1; done
[ $bad = 0 ] || { rm -f "$OUT".part*; echo "download failed: $URL"; exit 1; }
i=0; : > "$OUT"
while [ $i -lt $N ]; do cat "$OUT.part$i" >> "$OUT"; rm "$OUT.part$i"; i=$((i + 1)); done
echo "done $OUT $(stat -c %s "$OUT") of $LEN"
