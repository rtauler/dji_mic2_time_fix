# DJI Mic 2 Timestamp Fixer

A bash script that automatically corrects timestamp issues in DJI Mic 2 audio recordings. The DJI Mic 2 uses UTC+8 (Beijing time) for unpaired TX recordings, which can cause confusion when working in different time zones.

## Problem

When using DJI Mic 2 in unpaired mode, the audio files are timestamped with UTC+8 (Beijing time) regardless of your actual time zone. This makes it difficult to organize and sync recordings with other media files that use your local time.

## Solution

This script automatically:
1. Detects your local time zone offset
2. Calculates the time difference between UTC+8 and your local time
3. Adjusts the file modification timestamps accordingly
4. Renames files using the corrected timestamp in DJI format
5. Optionally updates creation time on macOS

## Requirements

- **exiftool**: Required for reading and modifying file metadata
  - macOS: `brew install exiftool`
  - Linux: `sudo apt install libimage-exiftool-perl`
- **SetFile** (optional, macOS only): For updating file creation time
  - Usually available by default on macOS

## Usage

1. Place your DJI Mic 2 audio files in the `audios/` directory
2. Run the script:
   ```bash
   ./fix_dji_mic2_time.sh
   ```

The script will:
- Process all `.WAV` and `.wav` files in the `audios/` directory
- Display the time zone calculations
- Show progress for each file
- Rename files with corrected timestamps (format: `DJI_XX_YYYYMMDD_HHMMSS_fixed.WAV`)

## Example

If you're in UTC+2 (Central European Time):
- DJI files are timestamped as UTC+8
- Script calculates: 8 - 2 = 6 hours difference
- Files are shifted back by 6 hours to match your local time
- Original: `DJI_01_20251006_222856.WAV` (UTC+8)
- Fixed: `DJI_01_20251006_162856_fixed.WAV` (your local time)

## File Structure

```
dji_mic2_time_fix/
├── audios/                    # Place your .WAV files here
│   └── DJI_01_20251006_222856_fixed.WAV
├── fix_dji_mic2_time.sh       # Main script
└── README.md                  # This file
```

## Verification

After running the script, verify the results:
```bash
exiftool -time:all -a -G0:1 -s audios/*.WAV
```

This will show all timestamp metadata for the processed files.

## Features

- ✅ Automatic time zone detection
- ✅ Handles both positive and negative time zone offsets
- ✅ Preserves original file names in new format
- ✅ Prevents overwriting existing files
- ✅ Works on both macOS and Linux
- ✅ Updates both modification and creation times (macOS)
- ✅ Safe operation with error handling

## Notes

- The script only processes files in the `audios/` directory
- Original files are modified in place (backup recommended)
- Files are renamed to include "_fixed" suffix
- The script assumes DJI Mic 2 uses UTC+8 for unpaired recordings
