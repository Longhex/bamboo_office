#!/bin/bash
# BambooOffice — Inject SVG/PNG icons into all theme ZIPs
set -e

BRANDING_DIR="/Users/classfunc/Documents/Office/bamboo-office/src/branding"
CONFIG_DIR="/Applications/BambooOffice.app/Contents/Resources/config"
TEMP_DIR="/Users/classfunc/Documents/Office/bamboo-office/src/branding/temp_themes_update"

mkdir -p "$TEMP_DIR/framework/res"

# Copy SVGs
cp "$BRANDING_DIR/time.svg" "$TEMP_DIR/framework/res/recent-documents.svg"
cp "$BRANDING_DIR/open_file.svg" "$TEMP_DIR/framework/res/folder_32.svg"
cp "$BRANDING_DIR/template.svg" "$TEMP_DIR/framework/res/templates_32.svg"

# Convert and copy PNGs at 32x32 (standard size for startcenter sidebar icons)
sips -s format png -z 32 32 "$BRANDING_DIR/time.svg" --out "$TEMP_DIR/framework/res/recent-documents.png"
sips -s format png -z 32 32 "$BRANDING_DIR/open_file.svg" --out "$TEMP_DIR/framework/res/folder_32.png"
sips -s format png -z 32 32 "$BRANDING_DIR/template.svg" --out "$TEMP_DIR/framework/res/templates_32.png"

# Loop through all zip files in config folder and update them
cd "$TEMP_DIR"
for zip_file in "$CONFIG_DIR"/images_*.zip; do
    if [ -f "$zip_file" ]; then
        echo "Updating icons in: $(basename "$zip_file")"
        zip -ur "$zip_file" framework/res/
    fi
done

# Clean up
cd ..
rm -rf "$TEMP_DIR"
echo "All theme ZIPs updated successfully!"
