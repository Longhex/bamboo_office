#!/bin/bash
# BambooOffice — Compile macOS ICNS icon
set -e

# Use first argument as input, or fall back to default
PNG_INPUT="${1:-/Users/classfunc/.gemini/antigravity-ide/brain/49000371-405b-4dc8-b1c5-2efdbcade2f9/bamboo_icon_transparent.png}"
ICONSET_DIR="/Users/classfunc/Documents/Office/bamboo-office/src/branding/bamboo.iconset"
OUT_ICNS="/Users/classfunc/Documents/Office/bamboo-office/src/branding/main.icns"

mkdir -p "$ICONSET_DIR"

# Create temp files inside the workspace to avoid root/sandbox restrictions
TEMP_DIR="/Users/classfunc/Documents/Office/bamboo-office/src/branding/temp_build"
mkdir -p "$TEMP_DIR"
TEMP_824="$TEMP_DIR/bamboo_824.png"
TEMP_PADDED="$TEMP_DIR/bamboo_padded_1024.png"

echo "Creating padded icon with macOS standard margin (824px in 1024px canvas)..."
sips -s format png -z 824 824 "$PNG_INPUT" --out "$TEMP_824"
sips -s format png -p 1024 1024 "$TEMP_824" --out "$TEMP_PADDED"

echo "Resizing icons..."
sips -s format png -z 16 16     "$TEMP_PADDED" --out "$ICONSET_DIR/icon_16x16.png"
sips -s format png -z 32 32     "$TEMP_PADDED" --out "$ICONSET_DIR/icon_16x16@2x.png"
sips -s format png -z 32 32     "$TEMP_PADDED" --out "$ICONSET_DIR/icon_32x32.png"
sips -s format png -z 64 64     "$TEMP_PADDED" --out "$ICONSET_DIR/icon_32x32@2x.png"
sips -s format png -z 128 128   "$TEMP_PADDED" --out "$ICONSET_DIR/icon_128x128.png"
sips -s format png -z 256 256   "$TEMP_PADDED" --out "$ICONSET_DIR/icon_128x128@2x.png"
sips -s format png -z 256 256   "$TEMP_PADDED" --out "$ICONSET_DIR/icon_256x256.png"
sips -s format png -z 512 512   "$TEMP_PADDED" --out "$ICONSET_DIR/icon_256x256@2x.png"
sips -s format png -z 512 512   "$TEMP_PADDED" --out "$ICONSET_DIR/icon_512x512.png"
sips -s format png -z 1024 1024 "$TEMP_PADDED" --out "$ICONSET_DIR/icon_512x512@2x.png"

echo "Compiling .icns file..."
iconutil --convert icns --output "$OUT_ICNS" "$ICONSET_DIR"

# Clean up
rm -rf "$ICONSET_DIR" "$TEMP_DIR"
echo "Done! Generated: $OUT_ICNS"
