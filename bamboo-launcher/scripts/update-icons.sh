#!/bin/bash
# Update Tauri launcher icons with Bamboo Office branding
set -e

BRANDING_DIR="/Users/classfunc/Documents/Office/bamboo-office/src/branding"
TAURI_ICONS_DIR="/Users/classfunc/Documents/Office/bamboo-launcher/src-tauri/icons"

echo "Updating Tauri launcher icons..."

# Copy main.icns directly
cp "$BRANDING_DIR/main.icns" "$TAURI_ICONS_DIR/icon.icns"
echo "Copied main.icns to Tauri icons"

# Convert logo.svg to PNG files at various sizes
# logo.svg is the main green Bamboo logo
SVG_INPUT="$BRANDING_DIR/logo.svg"

if [ -f "$SVG_INPUT" ]; then
    echo "Generating PNG sizes from $SVG_INPUT..."
    
    # 32x32
    sips -s format png -z 32 32 "$SVG_INPUT" --out "$TAURI_ICONS_DIR/32x32.png"
    # 128x128
    sips -s format png -z 128 128 "$SVG_INPUT" --out "$TAURI_ICONS_DIR/128x128.png"
    # 128x128@2x (256x256)
    sips -s format png -z 256 256 "$SVG_INPUT" --out "$TAURI_ICONS_DIR/128x128@2x.png"
    # icon.png (512x512)
    sips -s format png -z 512 512 "$SVG_INPUT" --out "$TAURI_ICONS_DIR/icon.png"
    
    echo "PNG icons successfully updated!"
else
    echo "Error: $SVG_INPUT not found!"
    exit 1
fi
