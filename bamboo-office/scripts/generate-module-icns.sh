#!/bin/bash
# BambooOffice — Compile module macOS ICNS icons
set -e

BRANDING_DIR="/Users/classfunc/Documents/Office/bamboo-office/src/branding"

compile_icns() {
    local svg_input="$1"
    local name="$2"
    local out_icns="$BRANDING_DIR/${name}.icns"
    local iconset_dir="$BRANDING_DIR/${name}.iconset"
    local temp_dir="$BRANDING_DIR/temp_${name}"
    
    echo "Processing $name from $svg_input..."
    mkdir -p "$temp_dir"
    mkdir -p "$iconset_dir"
    
    # Convert SVG to PNG at 824x824 (preserving aspect ratio)
    local png_824="$temp_dir/${name}_824.png"
    sips -s format png -z 824 824 "$svg_input" --out "$png_824"
    
    # Pad to 1024x1024 to create standard macOS icon margins
    local png_1024="$temp_dir/${name}_1024.png"
    sips -s format png -p 1024 1024 "$png_824" --out "$png_1024"
    
    # Resizing
    sips -s format png -z 16 16     "$png_1024" --out "$iconset_dir/icon_16x16.png"
    sips -s format png -z 32 32     "$png_1024" --out "$iconset_dir/icon_16x16@2x.png"
    sips -s format png -z 32 32     "$png_1024" --out "$iconset_dir/icon_32x32.png"
    sips -s format png -z 64 64     "$png_1024" --out "$iconset_dir/icon_32x32@2x.png"
    sips -s format png -z 128 128   "$png_1024" --out "$iconset_dir/icon_128x128.png"
    sips -s format png -z 256 256   "$png_1024" --out "$iconset_dir/icon_128x128@2x.png"
    sips -s format png -z 256 256   "$png_1024" --out "$iconset_dir/icon_256x256.png"
    sips -s format png -z 512 512   "$png_1024" --out "$iconset_dir/icon_256x256@2x.png"
    sips -s format png -z 512 512   "$png_1024" --out "$iconset_dir/icon_512x512.png"
    sips -s format png -z 1024 1024 "$png_1024" --out "$iconset_dir/icon_512x512@2x.png"
    
    echo "Compiling $name .icns file..."
    iconutil --convert icns --output "$out_icns" "$iconset_dir"
    
    # Clean up
    rm -rf "$iconset_dir" "$temp_dir"
    echo "Generated: $out_icns"
}

compile_icns "/Users/classfunc/Documents/Office/ui/doc.svg" "writer"
compile_icns "/Users/classfunc/Documents/Office/ui/sheets.svg" "sheets"
compile_icns "/Users/classfunc/Documents/Office/ui/slides.svg" "slides"
