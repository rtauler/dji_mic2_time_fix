#!/usr/bin/env bash
# fix_dji_mic2_time.sh
# Auto-correct DJI Mic 2 timestamps (unpaired TX uses UTC+8) → your local time.
# Works on macOS/Linux. Requires: exiftool. (Optional on macOS: SetFile)

set -euo pipefail
echo "=== DJI Mic 2 Timestamp Auto-Fixer ==="

# --- 1) Detect local UTC offset (e.g., +0200) and convert to minutes
TZSTR=$(date +%z)        # like +0200 or -0530
SIGN=${TZSTR:0:1}        # + or -
HH=${TZSTR:1:2}
MM=${TZSTR:3:2}
HHi=$((10#$HH))
MMi=$((10#$MM))
OFFSET_MIN=$(( HHi*60 + MMi ))
if [ "$SIGN" = "-" ]; then OFFSET_MIN=$(( -OFFSET_MIN )); fi

# --- 2) Compute delta (DJI is +8h = 480 minutes)
DJI_MIN=480
DELTA_MIN=$(( DJI_MIN - OFFSET_MIN ))     # positive → shift back

# Determine operator and absolute hours/minutes
if [ $DELTA_MIN -lt 0 ]; then
  OP="+="
  ABS_MIN=$(( -DELTA_MIN ))
else
  OP="-="
  ABS_MIN=$DELTA_MIN
fi
SHIFT_H=$(( ABS_MIN / 60 ))
SHIFT_M=$(( ABS_MIN % 60 ))

echo "Local UTC offset: $SIGN$HH:$MM  (${OFFSET_MIN} min)"
echo "DJI default: +08:00 (480 min)"
echo "→ Will apply: ${OP} 0:0:0 ${SHIFT_H}:${SHIFT_M}:0"
echo

# --- 3) Check dependencies
if ! command -v exiftool >/dev/null 2>&1; then
  echo "❌ exiftool not found."
  echo "   macOS:  brew install exiftool"
  echo "   Linux:  sudo apt install libimage-exiftool-perl"
  exit 1
fi

IS_DARWIN=false
SETFILE_AVAILABLE=false
if [ "$(uname)" = "Darwin" ]; then
  IS_DARWIN=true
  command -v SetFile >/dev/null 2>&1 && SETFILE_AVAILABLE=true
fi

shopt -s nullglob
COUNT=0
for f in audios/*.WAV audios/*.wav; do
  [ -e "$f" ] || continue
  COUNT=$((COUNT+1))
  echo "Fixing: $f"

  # Shift timestamps
  exiftool \
    "-FileModifyDate${OP}0:0:0 ${SHIFT_H}:${SHIFT_M}:0" \
    -overwrite_original \
    "$f" >/dev/null

  # On macOS, match creation to modification
  if $IS_DARWIN && $SETFILE_AVAILABLE; then
    NEW_MOD=$(exiftool -s -s -s -FileModifyDate -d "%m/%d/%Y %H:%M:%S" "$f")
    SetFile -d "$NEW_MOD" "$f" || true
  fi

  # --- Rename using DJI-style format ---
  NEW_TIME=$(exiftool -s -s -s -FileModifyDate -d "%Y%m%d_%H%M%S" "$f")
  PREFIX=$(echo "$f" | grep -Eo '^audios/DJI_[0-9]{2}_' || echo "audios/DJI_00_")
  NEW_NAME="${PREFIX}${NEW_TIME}_fixed.WAV"

  if [ "$NEW_NAME" != "$f" ]; then
    if [ -e "$NEW_NAME" ]; then
      echo "⚠️  Skipped rename (target exists): $NEW_NAME"
    else
      mv "$f" "$NEW_NAME"
      echo "→ Renamed to: $NEW_NAME"
    fi
  fi
done
shopt -u nullglob

if [ $COUNT -eq 0 ]; then
  echo "No .WAV files found in audios/ directory."
else
  echo
  echo "✅ Done! Adjusted and renamed $COUNT file(s)."
  echo "Check results with:"
  echo "  exiftool -time:all -a -G0:1 -s audios/*.WAV"
fi
