# Scripts

A curated set of small, practical scripts I use for media and system tasks. Each script lives in a category folder with its own README.

Highlights:
- Video: tools for converting/transcoding and quick inspection

Contributions and improvements are welcome. Use these at your own risk.

## Contents
- `video/convert_mxf_to_mp4.sh`: Convert MXF files to MP4 (H.264/AAC) with sensible defaults, preserving multiple audio tracks.

## Quick Start

Dependencies:
- `ffmpeg` in your `PATH`
  - macOS (Homebrew): `brew install ffmpeg`

Clone and run a script (example for MXF → MP4):
- `cd video`
- `./convert_mxf_to_mp4.sh --help`

## Conventions
- Scripts are POSIX/Bash-3.2+ compatible unless noted.
- Output directories like `mp4/` are ignored by `.gitignore` to avoid accidental commits.
- Logs are written next to outputs by default.

## License
No license specified. If you plan to reuse broadly, open an issue to discuss licensing.
