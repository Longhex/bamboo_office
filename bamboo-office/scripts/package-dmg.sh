#!/bin/bash
# BambooOffice — DMG Packaging Script
# Creates a standard macOS DMG installer containing Bamboo Office.app and a symlink to /Applications.

set -e

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

log() { echo -e "${GREEN}[BambooOffice Package]${NC} $1"; }
err() { echo -e "${RED}[ERROR]${NC} $1"; exit 1; }

SRC_APP="/Applications/Bamboo Office.app"
WORKSPACE_DIR="/Users/classfunc/Documents/Office"
TEMP_DIR="$WORKSPACE_DIR/dmg_temp"
OUTPUT_DMG="$WORKSPACE_DIR/BambooOffice_Intel_1.0.1.dmg"

# 1. Check if source app exists
if [ ! -d "$SRC_APP" ]; then
    err "Source application not found at: $SRC_APP"
fi

log "Source app size:"
du -sh "$SRC_APP"

# 2. Clean up previous temp files or dmg if any
rm -rf "$TEMP_DIR"
rm -f "$OUTPUT_DMG"

# 3. Create temp directory structure
log "Creating temporary folder: $TEMP_DIR"
mkdir -p "$TEMP_DIR"

# 4. Copy app to temp folder using APFS clone-on-write if possible
log "Copying application (this is fast on APFS)..."
cp -cR "$SRC_APP" "$TEMP_DIR/" 2>/dev/null || cp -R "$SRC_APP" "$TEMP_DIR/"

# 5. Create symlink to /Applications
log "Creating /Applications symlink..."
ln -s /Applications "$TEMP_DIR/Applications"

# 6. Create DMG
log "Creating DMG: $OUTPUT_DMG ..."
hdiutil create \
    -volname "Bamboo Office" \
    -srcfolder "$TEMP_DIR" \
    -ov \
    -format UDZO \
    "$OUTPUT_DMG"

# 7. Clean up
log "Cleaning up temporary files..."
rm -rf "$TEMP_DIR"

log "DMG packaging complete!"
log "Output file: $OUTPUT_DMG"
du -sh "$OUTPUT_DMG"
