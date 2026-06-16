#!/bin/bash
# BambooOffice — Build Script
# Builds LibreOffice core với branding BambooOffice
# Chạy lần đầu: ~2-6 tiếng. Rebuild sau khi sửa: ~5-30 phút (nhờ ccache)

set -e

REPO_DIR="$(cd "$(dirname "$0")/.." && pwd)/bamboo-core"
JOBS=$(sysctl -n hw.ncpu)

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

log() { echo -e "${GREEN}[BambooOffice Build]${NC} $1"; }
warn() { echo -e "${YELLOW}[WARNING]${NC} $1"; }

[ -d "$REPO_DIR" ] || { echo "ERROR: bamboo-core not found. Run: git clone ... bamboo-core"; exit 1; }

cd "$REPO_DIR"

log "Configuring BambooOffice build..."
log "Jobs: $JOBS cores"
log "This will take 2-6 hours on first run..."

./autogen.sh \
    --with-vendor="BambooOffice" \
    --with-branding=bamboo \
    --disable-online-update \
    --with-lang="vi en-US" \
    --enable-ccache \
    --with-parallelism="$JOBS" \
    --disable-debug \
    --without-java \
    --disable-postgresql-sdbc \
    --disable-firebird-sdbc \
    2>&1 | tee ../build-configure.log

log "Starting build (output in ../build.log)..."
make -j"$JOBS" 2>&1 | tee ../build.log

log "Build complete!"
log "Output: $REPO_DIR/instdir/"
