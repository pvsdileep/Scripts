#!/usr/bin/env bash

# Convert MXF files to MP4 (H.264 + AAC)
# - Non-recursive by default (current directory only)
# - Preserves multiple audio tracks
# - Fixes odd dimensions (yuv420p), adds +faststart
# - Bash 3.2+ compatible (no mapfile, careful globbing)

set -e

print_usage() {
  cat <<'USAGE'
Usage: convert_mxf_to_mp4.sh [options]

Options:
  -r, --recursive          Recurse into subdirectories
  -o, --output-dir DIR     Output directory (default: mp4)
      --crf N              CRF quality (default: 18, higher = smaller)
      --preset NAME        x264 preset (default: medium)
      --audio-bitrate BR   AAC bitrate (default: 192k)
      --dry-run            Show what would run, but do nothing
  -h, --help               Show this help

Examples:
  # Convert MXFs in current folder to ./mp4
  ./convert_mxf_to_mp4.sh

  # Convert recursively to ./mp4_out at CRF 20, faster preset
  ./convert_mxf_to_mp4.sh -r -o mp4_out --crf 20 --preset faster
USAGE
}

# Defaults
RECURSIVE=0
OUT_DIR="mp4"
CRF=18
PRESET="medium"
AUDIO_BR="192k"
DRY_RUN=0

# Parse args (Bash 3.2 compatible)
while [ $# -gt 0 ]; do
  case "$1" in
    -r|--recursive) RECURSIVE=1 ;;
    -o|--output-dir)
      [ $# -lt 2 ] && echo "Missing value for $1" >&2 && exit 2
      OUT_DIR="$2"; shift ;;
    --crf)
      [ $# -lt 2 ] && echo "Missing value for $1" >&2 && exit 2
      CRF="$2"; shift ;;
    --preset)
      [ $# -lt 2 ] && echo "Missing value for $1" >&2 && exit 2
      PRESET="$2"; shift ;;
    --audio-bitrate)
      [ $# -lt 2 ] && echo "Missing value for $1" >&2 && exit 2
      AUDIO_BR="$2"; shift ;;
    --dry-run) DRY_RUN=1 ;;
    -h|--help) print_usage; exit 0 ;;
    *) echo "Unknown argument: $1" >&2; print_usage; exit 2 ;;
  esac
  shift
done

if ! command -v ffmpeg >/dev/null 2>&1; then
  echo "Error: ffmpeg not found in PATH. Please install ffmpeg." >&2
  exit 1
fi

mkdir -p "$OUT_DIR"
LOG_FILE="$OUT_DIR/conversion.log"

echo "===== RUN $(date '+%F %T') =====" >> "$LOG_FILE"
echo "Config: recursive=$RECURSIVE out=$OUT_DIR crf=$CRF preset=$PRESET abr=$AUDIO_BR dry=$DRY_RUN" >> "$LOG_FILE"

# Build find command for MXF files
if [ "$RECURSIVE" -eq 1 ]; then
  FIND_DEPTH=""
else
  FIND_DEPTH="-maxdepth 1"
fi

# Count files
TOTAL=$(eval find . $FIND_DEPTH -type f \( -iname "*.mxf" \) -print | wc -l | tr -d ' ')
echo "Found $TOTAL MXF file(s). Output: ./$OUT_DIR" | tee -a "$LOG_FILE"

if [ "$TOTAL" -eq 0 ]; then
  echo "No MXF files to convert in current directory" | tee -a "$LOG_FILE"
  exit 0
fi

IDX=0
eval find . $FIND_DEPTH -type f \( -iname "*.mxf" \) -print | while IFS= read -r f; do
  IDX=$((IDX+1))
  name=$(basename "$f")
  base="${name%.*}"
  out="$OUT_DIR/${base}.mp4"

  if [ -f "$out" ]; then
    echo "$IDX/$TOTAL: Skipping (exists): $out" | tee -a "$LOG_FILE"
    continue
  fi

  echo "$IDX/$TOTAL: Converting $name -> $out" | tee -a "$LOG_FILE"
  echo "$(date '+%F %T') START $name -> $out" >> "$LOG_FILE"

  if [ "$DRY_RUN" -eq 1 ]; then
    echo "DRY-RUN: ffmpeg -i '$f' -map '0:v:0' -map '0:a?' -map '0:s?' -vf 'scale=trunc(iw/2)*2:trunc(ih/2)*2' -c:v libx264 -preset $PRESET -crf $CRF -pix_fmt yuv420p -c:a aac -b:a $AUDIO_BR -c:s mov_text -movflags +faststart '$out'" | tee -a "$LOG_FILE"
    echo "$(date '+%F %T') DONE $name -> $out (dry-run)" >> "$LOG_FILE"
    continue
  fi

  if ffmpeg -hide_banner -loglevel error -stats -y \
      -i "$f" \
      -map '0:v:0' -map '0:a?' -map '0:s?' \
      -vf "scale=trunc(iw/2)*2:trunc(ih/2)*2" \
      -c:v libx264 -preset "$PRESET" -crf "$CRF" -pix_fmt yuv420p \
      -c:a aac -b:a "$AUDIO_BR" \
      -c:s mov_text \
      -movflags +faststart \
      "$out" >> "$LOG_FILE" 2>&1; then
    echo "$IDX/$TOTAL: Done -> $out" | tee -a "$LOG_FILE"
    echo "$(date '+%F %T') DONE $name -> $out" >> "$LOG_FILE"
  else
    echo "$IDX/$TOTAL: Failed $name" | tee -a "$LOG_FILE"
    echo "$(date '+%F %T') FAIL $name -> $out" >> "$LOG_FILE"
    rm -f "$out" || true
  fi
done

echo "All conversions attempted. See $LOG_FILE for details." | tee -a "$LOG_FILE"

