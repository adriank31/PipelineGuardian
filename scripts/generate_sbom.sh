#!/usr/bin/env bash
# Generate a CycloneDX SBOM for the current project
# Requires cyclonedx-bom (installed via pip)
set -euo pipefail

OUTPUT_DIR="reports"
mkdir -p "$OUTPUT_DIR"
OUTPUT_FILE="$OUTPUT_DIR/sbom.json"

# Generate SBOM using cyclonedx-bom. This command scans the current directory.
# Adjust --format if you prefer xml or other formats. Default is json.
cyclonedx-bom --output "$OUTPUT_FILE" --format json || {
  echo "Warning: SBOM generation failed" >&2
  exit 1
}

echo "SBOM written to $OUTPUT_FILE"
