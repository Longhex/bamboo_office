#!/bin/bash
# BambooOffice — Apply UI Changes Script
# Copies modified UI files into LibreOffice.app without recompiling
# Usage: ./apply-ui.sh [--restore]

set -e

LO_APP="/Applications/Bamboo Office.app"
LO_RES="$LO_APP/Contents/Resources/BambooOffice.app/Contents/Resources"
LO_CFG="$LO_RES/config/soffice.cfg"
LO_THEMES="$LO_RES/themes"
SRC_DIR="$(cd "$(dirname "$0")/.." && pwd)/src"
BACKUP_DIR="$(cd "$(dirname "$0")/.." && pwd)/backup"

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

log() { echo -e "${GREEN}[BambooOffice]${NC} $1"; }
warn() { echo -e "${YELLOW}[WARNING]${NC} $1"; }
err() { echo -e "${RED}[ERROR]${NC} $1"; exit 1; }

# Kiểm tra LibreOffice đã cài chưa
[ -d "$LO_APP" ] || err "LibreOffice not found at $LO_APP"

# Backup lần đầu
backup_original() {
    local src="$1"
    local rel="${src#$LO_RES/}"
    local bak="$BACKUP_DIR/$rel"
    if [ ! -f "$bak" ]; then
        mkdir -p "$(dirname "$bak")"
        cp "$src" "$bak"
        log "Backed up: $rel"
    fi
}

apply_layout_files() {
    local category="$1"
    local ext="$2"
    log "Applying $category configurations..."
    
    if [ -d "$SRC_DIR/$category" ]; then
        find "$SRC_DIR/$category" -type f -name "*.$ext" | while read src_file; do
            rel="${src_file#$SRC_DIR/$category/}"
            if [[ "$rel" == *"/"* ]]; then
                local dest="$LO_CFG/$rel"
                if [ -f "$dest" ]; then
                    backup_original "$dest"
                    cp "$src_file" "$dest"
                    log "  Applied (exact): $rel"
                else
                    warn "  Not found in bundle at exact path: $rel"
                fi
            else
                local filename=$(basename "$src_file")
                local found=$(find "$LO_CFG" -name "$filename" 2>/dev/null | head -1)
                if [ -n "$found" ]; then
                    backup_original "$found"
                    cp "$src_file" "$found"
                    log "  Applied (search): $filename → $found"
                else
                    warn "  Not found in bundle: $filename"
                fi
            fi
        done
    fi
}

apply_notebookbar() {
    apply_layout_files "notebookbar" "ui"
}

apply_dialogs() {
    apply_layout_files "dialogs" "ui"
}

apply_toolbars() {
    apply_layout_files "toolbar" "xml"
}

# Apply Icon Theme
apply_icons() {
    log "Applying BambooIcons theme..."
    local src_zip="$SRC_DIR/themes/images_bamboo_svg.zip"
    local dest_zip="$LO_RES/config/images_bamboo_svg.zip"
    if [ -f "$src_zip" ]; then
        backup_original "$dest_zip" 2>/dev/null || true
        cp "$src_zip" "$dest_zip"
        log "  Applied: images_bamboo_svg.zip"
    else
        warn "  BambooIcons not found at $src_zip"
    fi
}

apply_persona() {
    log "Applying Bamboo Persona Theme..."
    local src_persona="$SRC_DIR/themes/bamboo"
    local dest_persona="$LO_RES/gallery/personas/bamboo"
    local plist_file="$LO_RES/gallery/personas/personas_list.txt"
    
    if [ -d "$src_persona" ]; then
        if [ -d "$dest_persona" ]; then
            backup_original "$dest_persona" 2>/dev/null || true
        fi
        mkdir -p "$dest_persona"
        cp -r "$src_persona/" "$dest_persona/"
        log "  Copied theme assets to: $dest_persona"
        
        if [ -f "$plist_file" ]; then
            backup_original "$plist_file" 2>/dev/null || true
            if ! grep -q "^bamboo;" "$plist_file"; then
                echo "bamboo;Bamboo;bamboo/preview.png;bamboo/header.png;bamboo/footer.png;#ffffff;#4a7c59" >> "$plist_file"
                log "  Registered Bamboo theme in personas_list.txt"
            else
                log "  Bamboo theme already registered in personas_list.txt"
            fi
        else
            warn "  personas_list.txt not found at $plist_file"
        fi
    else
        warn "  Bamboo Persona assets not found at $src_persona"
    fi
}

apply_defaults() {
    log "Applying BambooOffice global defaults..."
    local src_xcd="$SRC_DIR/branding/bamboo_defaults.xcd"
    local dest_xcd="$LO_RES/registry/bamboo_defaults.xcd"
    if [ -f "$src_xcd" ]; then
        backup_original "$dest_xcd" 2>/dev/null || true
        cp "$src_xcd" "$dest_xcd"
        log "  Applied: bamboo_defaults.xcd"
    else
        warn "  BambooOffice defaults config not found at $src_xcd"
    fi
}

apply_branding() {
    log "Applying BambooOffice branding..."
    if [ -f "$SRC_DIR/branding/intro.png" ]; then
        backup_original "$LO_RES/intro.png" 2>/dev/null || true
        cp "$SRC_DIR/branding/intro.png" "$LO_RES/intro.png"
        log "  Applied: intro.png"
    fi
    if [ -f "$SRC_DIR/branding/intro-highres.png" ]; then
        backup_original "$LO_RES/intro-highres.png" 2>/dev/null || true
        cp "$SRC_DIR/branding/intro-highres.png" "$LO_RES/intro-highres.png"
        log "  Applied: intro-highres.png"
    fi
    # shell SVGs
    if [ -f "$SRC_DIR/branding/logo.svg" ]; then
        backup_original "$LO_RES/shell/logo.svg" 2>/dev/null || true
        cp "$SRC_DIR/branding/logo.svg" "$LO_RES/shell/logo.svg"
        log "  Applied: shell/logo.svg"
    fi
    if [ -f "$SRC_DIR/branding/logo-sc.svg" ]; then
        backup_original "$LO_RES/shell/logo-sc.svg" 2>/dev/null || true
        cp "$SRC_DIR/branding/logo-sc.svg" "$LO_RES/shell/logo-sc.svg"
        log "  Applied: shell/logo-sc.svg"
    fi
    if [ -f "$SRC_DIR/branding/logo_inverted.svg" ]; then
        backup_original "$LO_RES/shell/logo_inverted.svg" 2>/dev/null || true
        cp "$SRC_DIR/branding/logo_inverted.svg" "$LO_RES/shell/logo_inverted.svg"
        log "  Applied: shell/logo_inverted.svg"
    fi
    if [ -f "$SRC_DIR/branding/logo-sc_inverted.svg" ]; then
        backup_original "$LO_RES/shell/logo-sc_inverted.svg" 2>/dev/null || true
        cp "$SRC_DIR/branding/logo-sc_inverted.svg" "$LO_RES/shell/logo-sc_inverted.svg"
        log "  Applied: shell/logo-sc_inverted.svg"
    fi
    if [ -f "$SRC_DIR/branding/main.icns" ]; then
        backup_original "$LO_RES/main.icns" 2>/dev/null || true
        cp "$SRC_DIR/branding/main.icns" "$LO_RES/main.icns"
        log "  Applied: main.icns"
    fi
    if [ -f "$SRC_DIR/branding/welcome_banner.png" ]; then
        backup_original "$LO_RES/welcome_banner.png" 2>/dev/null || true
        cp "$SRC_DIR/branding/welcome_banner.png" "$LO_RES/welcome_banner.png"
        log "  Applied: welcome_banner.png"
    fi
    # App launcher icons in startcenter
    if [ -f "$SRC_DIR/branding/doc.svg" ]; then
        backup_original "$LO_RES/help/media/icon-themes/res/odt_32_8.svg" 2>/dev/null || true
        cp "$SRC_DIR/branding/doc.svg" "$LO_RES/help/media/icon-themes/res/odt_32_8.svg"
        log "  Applied: icon-themes/res/odt_32_8.svg"
    fi
    if [ -f "$SRC_DIR/branding/sheets.svg" ]; then
        backup_original "$LO_RES/help/media/icon-themes/res/ods_32_8.svg" 2>/dev/null || true
        cp "$SRC_DIR/branding/sheets.svg" "$LO_RES/help/media/icon-themes/res/ods_32_8.svg"
        log "  Applied: icon-themes/res/ods_32_8.svg"
    fi
    if [ -f "$SRC_DIR/branding/slides.svg" ]; then
        backup_original "$LO_RES/help/media/icon-themes/res/odp_32_8.svg" 2>/dev/null || true
        cp "$SRC_DIR/branding/slides.svg" "$LO_RES/help/media/icon-themes/res/odp_32_8.svg"
        log "  Applied: icon-themes/res/odp_32_8.svg"
    fi
    # Module file association Dock/Finder icons
    if [ -f "$SRC_DIR/branding/writer.icns" ]; then
        backup_original "$LO_RES/generic-text.icns" 2>/dev/null || true
        cp "$SRC_DIR/branding/writer.icns" "$LO_RES/generic-text.icns"
        backup_original "$LO_RES/generic-text-template.icns" 2>/dev/null || true
        cp "$SRC_DIR/branding/writer.icns" "$LO_RES/generic-text-template.icns"
        backup_original "$LO_RES/oasis-text.icns" 2>/dev/null || true
        cp "$SRC_DIR/branding/writer.icns" "$LO_RES/oasis-text.icns"
        backup_original "$LO_RES/oasis-text-template.icns" 2>/dev/null || true
        cp "$SRC_DIR/branding/writer.icns" "$LO_RES/oasis-text-template.icns"
        log "  Applied: writer.icns for text documents"
    fi
    if [ -f "$SRC_DIR/branding/sheets.icns" ]; then
        backup_original "$LO_RES/generic-spreadsheet.icns" 2>/dev/null || true
        cp "$SRC_DIR/branding/sheets.icns" "$LO_RES/generic-spreadsheet.icns"
        backup_original "$LO_RES/generic-spreadsheet-template.icns" 2>/dev/null || true
        cp "$SRC_DIR/branding/sheets.icns" "$LO_RES/generic-spreadsheet-template.icns"
        backup_original "$LO_RES/oasis-spreadsheet.icns" 2>/dev/null || true
        cp "$SRC_DIR/branding/sheets.icns" "$LO_RES/oasis-spreadsheet.icns"
        backup_original "$LO_RES/oasis-spreadsheet-template.icns" 2>/dev/null || true
        cp "$SRC_DIR/branding/sheets.icns" "$LO_RES/oasis-spreadsheet-template.icns"
        log "  Applied: sheets.icns for spreadsheets"
    fi
    if [ -f "$SRC_DIR/branding/slides.icns" ]; then
        backup_original "$LO_RES/generic-presentation.icns" 2>/dev/null || true
        cp "$SRC_DIR/branding/slides.icns" "$LO_RES/generic-presentation.icns"
        backup_original "$LO_RES/generic-presentation-template.icns" 2>/dev/null || true
        cp "$SRC_DIR/branding/slides.icns" "$LO_RES/generic-presentation-template.icns"
        backup_original "$LO_RES/oasis-presentation.icns" 2>/dev/null || true
        cp "$SRC_DIR/branding/slides.icns" "$LO_RES/oasis-presentation.icns"
        backup_original "$LO_RES/oasis-presentation-template.icns" 2>/dev/null || true
        cp "$SRC_DIR/branding/slides.icns" "$LO_RES/oasis-presentation-template.icns"
        log "  Applied: slides.icns for presentations"
    fi
}

# Restore từ backup
restore_all() {
    log "Restoring original LibreOffice UI files..."
    find "$BACKUP_DIR" -type f | while read bak; do
        rel="${bak#$BACKUP_DIR/}"
        dest="$LO_RES/$rel"
        if [ -f "$dest" ]; then
            cp "$bak" "$dest"
            log "  Restored: $rel"
        fi
    done
    log "Restore complete! Please restart LibreOffice."
}

# Main
if [ "$1" = "--restore" ]; then
    restore_all
    exit 0
fi

log "Applying BambooOffice UI changes..."
log "Source: $SRC_DIR"
log "Target: $LO_RES"
echo ""

apply_notebookbar
apply_dialogs
apply_icons
apply_persona
apply_defaults
apply_branding
apply_toolbars

echo ""
log "Done! Please restart LibreOffice to see changes."
log "To undo: ./apply-ui.sh --restore"
