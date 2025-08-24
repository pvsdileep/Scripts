# Video Scripts

## convert_mxf_to_mp4.sh
Convert MXF files to MP4 (H.264 video + AAC audio) with sane defaults. Preserves multiple audio tracks, fixes odd dimensions, and makes the MP4 fast-start for better streaming.

Usage:
- Convert only current folder: `./convert_mxf_to_mp4.sh`
- Convert recursively: `./convert_mxf_to_mp4.sh -r`
- Choose output folder: `./convert_mxf_to_mp4.sh -o mp4_out`
- Change quality: `./convert_mxf_to_mp4.sh --crf 20` (higher CRF = smaller/lower quality)
- Faster encode: `./convert_mxf_to_mp4.sh --preset faster`
- Dry run: `./convert_mxf_to_mp4.sh --dry-run`

Notes:
- Requires `ffmpeg` in `PATH`.
- Writes logs to `<output-dir>/conversion.log`.
- Skips files that already have a matching output.
- Uses Bash 3.2-compatible constructs (macOS default).
