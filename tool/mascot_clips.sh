#!/usr/bin/env bash
# Normalizes the mascot clips (transparent animated WebPs) to one format:
# same square canvas, same bird size and the feet on the same baseline in
# every clip, one frame rate, lossy WebP. The bird's pixels are only
# resampled, never redrawn.
#
# The first frame is taken as the rest pose: its bounding box sets the scale
# (rest-pose bird height = BODY x canvas) and the anchor (horizontal centre,
# feet at BASE x canvas). If a later frame (a lifted wing, a drifting note)
# would leave the canvas, the clip is zoomed out just enough and a warning is
# printed, because that clip's bird is then smaller than the others.
#
# Usage: tool/mascot_clips.sh [-o OUT_DIR] [--fps N] [--size PX] [--q Q]
#                             [--body F] [--base F] [SRC.webp ...]
# Defaults: sources assets/mascot/anim_src/*.webp (not bundled), output
# assets/mascot/anim/, 12 fps, 320 px, quality 70, body 0.80, base 0.97.
# Needs ffmpeg (animated WebP decoding) and img2webp (libwebp).
set -euo pipefail

out=assets/mascot/anim
fps=12
size=320
q=70
body=0.80
base=0.97
srcs=()
while [ $# -gt 0 ]; do
  case "$1" in
    -o) out=$2; shift 2 ;;
    --fps) fps=$2; shift 2 ;;
    --size) size=$2; shift 2 ;;
    --q) q=$2; shift 2 ;;
    --body) body=$2; shift 2 ;;
    --base) base=$2; shift 2 ;;
    -h|--help) sed -n '2,20p' "$0"; exit 0 ;;
    *) srcs+=("$1"); shift ;;
  esac
done
if [ ${#srcs[@]} -eq 0 ]; then
  srcs=(assets/mascot/anim_src/*.webp)
fi
for tool in ffmpeg img2webp webpmux; do
  command -v "$tool" >/dev/null || { echo "missing: $tool" >&2; exit 1; }
done
mkdir -p "$out"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
delay=$(awk -v f="$fps" 'BEGIN { printf "%d", 1000 / f + 0.5 }')

for src in "${srcs[@]}"; do
  [ -f "$src" ] || { echo "not found: $src" >&2; exit 1; }
  name=$(basename "$src")
  dst="$out/$name"
  if [ "$(cd "$(dirname "$src")" && pwd)/$name" = "$(cd "$out" && pwd)/$name" ]; then
    echo "source and output are the same file: $src" >&2; exit 1
  fi

  # Opaque bounding box of every frame at the target rate.
  boxes=$(ffmpeg -hide_banner -nostats -i "$src" \
    -vf "fps=$fps,alphaextract,bbox=min_val=24" -f null - 2>&1 |
    sed -n 's/.* n:\([0-9]*\) .* x1:\([0-9-]*\) x2:\([0-9-]*\) y1:\([0-9-]*\) y2:\([0-9-]*\) .*/\1 \2 \3 \4 \5/p')
  [ -n "$boxes" ] || { echo "no opaque pixels found: $src" >&2; exit 1; }

  # Source square region (side R at X0,Y0) that maps onto the canvas.
  read -r R X0 Y0 zoom <<<"$(echo "$boxes" | awk -v size="$size" \
    -v body="$body" -v base="$base" '
    NR == 1 { fx1=$2; fx2=$3; fy1=$4; fy2=$5; ux1=$2; ux2=$3; uy1=$4; uy2=$5 }
    { if ($2<ux1) ux1=$2; if ($3>ux2) ux2=$3; if ($4<uy1) uy1=$4; if ($5>uy2) uy2=$5 }
    function max(a, b) { return a > b ? a : b }
    END {
      cx = (fx1 + fx2 + 1) / 2
      r0 = (fy2 - fy1 + 1) / body
      r = max(r0, 2 * max(cx - ux1, ux2 + 1 - cx))
      r = max(r, (fy2 + 1 - uy1) / base)
      if (base < 1) r = max(r, (uy2 - fy2) / (1 - base))
      r = int(r + 0.999)
      printf "%d %d %d %.3f\n", r, int(cx - r / 2 + 0.5), int(fy2 + 1 - base * r + 0.5), r / r0
    }')"

  frames="$work/${name%.webp}"
  mkdir -p "$frames"
  ffmpeg -hide_banner -loglevel error -i "$src" -vf "fps=$fps,format=rgba,\
pad=iw+2*$R:ih+2*$R:$R:$R:color=0x00000000,\
crop=$R:$R:$((X0 + R)):$((Y0 + R)),\
scale=$size:$size:flags=bicubic" "$frames/%04d.png"

  img2webp -loop 0 -lossy -q "$q" -m 6 -d "$delay" "$frames"/*.png -o "$dst" >/dev/null 2>&1

  n=$(ls "$frames" | wc -l | tr -d ' ')
  kb=$(( $(wc -c <"$dst") / 1024 ))
  printf '%-22s %3d frames x %d ms, %d KB' "$name" "$n" "$delay" "$kb"
  if awk -v z="$zoom" 'BEGIN { exit !(z > 1.03) }'; then
    printf '  WARNING: zoomed out x%s so every frame fits; bird is smaller than in other clips' "$zoom"
  fi
  printf '\n'
done
