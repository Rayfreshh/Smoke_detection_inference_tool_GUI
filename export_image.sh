#!/bin/bash

#==============================================================================
# Docker Image Export Script
#==============================================================================
# This script exports the smoke detection Docker image to a portable file
# for offline distribution and deployment
#==============================================================================

set -e

# Configuration
IMAGE_NAME="smoke-detector-gui:latest"
EXPORT_DIR="./exports"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
DEFAULT_FILENAME="smoke-detector-gui_${TIMESTAMP}.tar.gz"

echo "📦 Docker Image Export Tool"
echo "🎯 Image: ${IMAGE_NAME}"
echo ""

# Parse arguments
FILENAME="${1:-$DEFAULT_FILENAME}"
COMPRESS="${2:-true}"

# Create export directory
mkdir -p "$EXPORT_DIR"

# Check if image exists
if ! docker images "$IMAGE_NAME" --format "table {{.Repository}}:{{.Tag}}" | grep -q "$IMAGE_NAME"; then
    echo "❌ Image '$IMAGE_NAME' not found."
    echo "   Build it first with: ./build.sh"
    exit 1
fi

# Get image size
IMAGE_SIZE=$(docker images "$IMAGE_NAME" --format "table {{.Size}}" | tail -n 1)
echo "📊 Image size: $IMAGE_SIZE"

# Export path
EXPORT_PATH="$EXPORT_DIR/$FILENAME"

echo ""
echo "💾 Exporting Docker image..."
echo "📁 Export path: $EXPORT_PATH"

if [[ "$COMPRESS" == "true" ]]; then
    echo "🗜️  Compressing with gzip..."
    docker save "$IMAGE_NAME" | gzip > "$EXPORT_PATH"
else
    echo "📦 Saving without compression..."
    docker save -o "${EXPORT_PATH%.gz}" "$IMAGE_NAME"
fi

# Get file size
if [[ -f "$EXPORT_PATH" ]]; then
    EXPORT_SIZE=$(ls -lh "$EXPORT_PATH" | awk '{print $5}')
    echo "✅ Export completed!"
    echo "📊 Exported size: $EXPORT_SIZE"
else
    echo "❌ Export failed!"
    exit 1
fi

echo ""
echo "📋 Distribution Information:"
echo "   File: $EXPORT_PATH"
echo "   Original size: $IMAGE_SIZE"
echo "   Exported size: $EXPORT_SIZE"
echo ""
echo "📤 To distribute this file:"
echo "   1. Copy '$EXPORT_PATH' to target system"
echo "   2. Load with: ./import_image.sh '$FILENAME'"
echo "   3. Or manually: docker load < '$EXPORT_PATH'"
echo ""
echo "🔐 For secure transfer:"
echo "   # Generate checksum"
echo "   sha256sum '$EXPORT_PATH' > '$EXPORT_PATH.sha256'"
echo "   "
echo "   # Verify on target system"
echo "   sha256sum -c '$EXPORT_PATH.sha256'"

# Generate checksum
CHECKSUM_FILE="$EXPORT_PATH.sha256"
sha256sum "$EXPORT_PATH" > "$CHECKSUM_FILE"
echo ""
echo "✅ Checksum generated: $CHECKSUM_FILE"

# Create distribution package info
INFO_FILE="$EXPORT_DIR/README_${TIMESTAMP}.txt"
cat > "$INFO_FILE" << EOF
Smoke Detection GUI - Docker Image Export
==========================================

Export Information:
- Date: $(date)
- Image: $IMAGE_NAME
- File: $(basename "$EXPORT_PATH")
- Size: $EXPORT_SIZE
- Checksum: $(cat "$CHECKSUM_FILE")

Installation Instructions:
1. Verify checksum: sha256sum -c $(basename "$CHECKSUM_FILE")
2. Load image: docker load < $(basename "$EXPORT_PATH")
3. Run application: docker run --gpus all -it --rm -e DISPLAY=\$DISPLAY -v /tmp/.X11-unix:/tmp/.X11-unix $IMAGE_NAME

Requirements:
- Docker 20.10+
- NVIDIA Docker Runtime (for GPU acceleration)
- X11 forwarding setup (Linux/WSL2)

For more information, see the included README.md
EOF

echo "📄 Created distribution info: $INFO_FILE"
echo ""
echo "🎉 Export package ready for distribution!"