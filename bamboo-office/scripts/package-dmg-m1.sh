#!/bin/bash
# BambooOffice — Apple Silicon / Universal DMG Packaging Script

set -e

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

log() { echo -e "${GREEN}[BambooOffice Universal Package]${NC} $1"; }
err() { echo -e "${RED}[ERROR]${NC} $1"; exit 1; }

SRC_APP="/Applications/Bamboo Office.app"
AARCH64_BINARY="/Users/classfunc/Documents/Office/bamboo-launcher/src-tauri/target/aarch64-apple-darwin/release/bamboo-launcher"
WORKSPACE_DIR="/Users/classfunc/Documents/Office"
TEMP_DIR="$WORKSPACE_DIR/dmg_temp_m1"
OUTPUT_DMG="$WORKSPACE_DIR/BambooOffice_M_1.0.1.dmg"

# 1. Verification checks
if [ ! -d "$SRC_APP" ]; then
    err "Source application not found at: $SRC_APP"
fi
if [ ! -f "$AARCH64_BINARY" ]; then
    err "Apple Silicon (aarch64) launcher binary not found at: $AARCH64_BINARY"
fi

# 2. Merge x86_64 and aarch64 binaries into a Universal Binary using lipo
log "Merging launcher binaries into a Universal 2 binary..."
LIPO_OUT="$SRC_APP/Contents/MacOS/bamboo-launcher-universal"
lipo -create -output "$LIPO_OUT" \
    "$SRC_APP/Contents/MacOS/bamboo-launcher" \
    "$AARCH64_BINARY"

log "Replacing original launcher with the Universal binary..."
mv "$LIPO_OUT" "$SRC_APP/Contents/MacOS/bamboo-launcher"

# Verify binary architecture
log "Verifying launcher binary architecture:"
file "$SRC_APP/Contents/MacOS/bamboo-launcher"

# 3. Ad-hoc codesign the application bundle (crucial for Gatekeeper on Apple Silicon)
log "Running ad-hoc codesigning on the application..."
codesign --force --deep --sign - "$SRC_APP"

# 4. Clean up previous temp files or target dmg
rm -rf "$TEMP_DIR"
rm -f "$OUTPUT_DMG"

# 5. Create staging directory
log "Creating staging folder: $TEMP_DIR"
mkdir -p "$TEMP_DIR"

# 6. Copy app using APFS clone-on-write
log "Copying application..."
cp -cR "$SRC_APP" "$TEMP_DIR/" 2>/dev/null || cp -R "$SRC_APP" "$TEMP_DIR/"

# 7. Create symlink to /Applications
log "Creating /Applications symlink..."
ln -s /Applications "$TEMP_DIR/Applications"

# 8. Create DMG
log "Creating DMG: $OUTPUT_DMG ..."
hdiutil create \
    -volname "Bamboo Office" \
    -srcfolder "$TEMP_DIR" \
    -ov \
    -format UDZO \
    "$OUTPUT_DMG"

# 9. Clean up staging directory
log "Cleaning up staging files..."
rm -rf "$TEMP_DIR"

log "Apple Silicon/Universal DMG packaging complete!"
log "Output file: $OUTPUT_DMG"
du -sh "$OUTPUT_DMG"
