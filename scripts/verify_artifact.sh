#!/usr/bin/env bash
# Compute SHA-256 checksums for built artifacts
set -euo pipefail

REPORT_DIR="reports"
OUTPUT="$REPORT_DIR/checksums.txt"
mkdir -p "$REPORT_DIR"
: > "$OUTPUT"

# If a tarball exists (e.g., docker image saved via docker save), compute its checksum
if [ -f "pipelineguardian-app.tar" ]; then
  sha256sum pipelineguardian-app.tar >> "$OUTPUT"
fi

# Compute checksums for all files in the current directory except reports to demonstrate integrity
# (you can customize this list to include only relevant artifacts)
for f in $(find . -maxdepth 2 -type f ! -path "./$REPORT_DIR/*" ! -name "*.pyc"); do
  sha256sum "$f" >> "$OUTPUT"
done

echo "Checksums written to $OUTPUT"
