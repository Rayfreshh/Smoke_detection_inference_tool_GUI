#!/bin/bash

#==============================================================================
# Docker Image Import Script
#==============================================================================
# This script imports and runs the smoke detection Docker image from
# exported backup files
#==============================================================================

set -e

echo "📥 Docker Image Import Tool"
echo ""

# Configuration
EXPORT_DIR="./exports"
IMAGE_NAME="smoke-detector-gui:latest"

# Parse arguments
FILENAME="$1"

if [[ -z "$FILENAME" ]]; then
    echo "🔍 Available exports:"
    if [[ -d "$EXPORT_DIR" ]] && [[ $(ls -A "$EXPORT_DIR"/*.tar.gz 2>/dev/null | wc -l) -gt 0 ]]; then
        ls -la "$EXPORT_DIR"/*.tar.gz | while read -r line; do
            echo "   $(basename "$(echo "$line" | awk '{print $9}')")"
        done
        echo ""
        read -p "Enter filename to import: " FILENAME
    else
        echo "❌ No exported images found in $EXPORT_DIR"
        echo "   Usage: $0 <filename.tar.gz>"
        exit 1
    fi
fi

# Determine file path
if [[ -f "$FILENAME" ]]; then
    IMPORT_PATH="$FILENAME"
elif [[ -f "$EXPORT_DIR/$FILENAME" ]]; then
    IMPORT_PATH="$EXPORT_DIR/$FILENAME"
else
    echo "❌ File not found: $FILENAME"
    echo "   Checked: $FILENAME"
    echo "   Checked: $EXPORT_DIR/$FILENAME"
    exit 1
fi

echo "📦 Import file: $IMPORT_PATH"

# Verify checksum if available
CHECKSUM_FILE="$IMPORT_PATH.sha256"
if [[ -f "$CHECKSUM_FILE" ]]; then
    echo "🔐 Verifying checksum..."
    if sha256sum -c "$CHECKSUM_FILE" --status; then
        echo "✅ Checksum verification passed"
    else
        echo "❌ Checksum verification failed!"
        read -p "Continue anyway? (y/N): " -n 1 -r
        echo
        [[ ! $REPLY =~ ^[Yy]$ ]] && exit 1
    fi
else
    echo "⚠️  No checksum file found (optional security check)"
fi

# Get file size
IMPORT_SIZE=$(ls -lh "$IMPORT_PATH" | awk '{print $5}')
echo "📊 Import size: $IMPORT_SIZE"

# Check Docker
if ! command -v docker &> /dev/null; then
    echo "❌ Docker not found. Please install Docker first."
    exit 1
fi

# Import image
echo ""
echo "📥 Importing Docker image..."
echo "   This may take several minutes..."

if [[ "$IMPORT_PATH" == *.gz ]]; then
    echo "🗜️  Decompressing and loading..."
    gunzip -c "$IMPORT_PATH" | docker load
else
    echo "📦 Loading image..."
    docker load -i "$IMPORT_PATH"
fi

# Verify import
if docker images "$IMAGE_NAME" --format "table {{.Repository}}:{{.Tag}}" | grep -q "$IMAGE_NAME"; then
    echo "✅ Image imported successfully!"
    
    # Show image info
    echo ""
    echo "📊 Imported image details:"
    docker images "$IMAGE_NAME" --format "table {{.Repository}}\t{{.Tag}}\t{{.Size}}"
else
    echo "❌ Image import failed or image name mismatch"
    echo "Available images:"
    docker images --format "table {{.Repository}}\t{{.Tag}}\t{{.Size}}"
    exit 1
fi

echo ""
echo "🚀 Ready to run Smoke Detection GUI!"
echo ""

# Ask if user wants to run now
read -p "Run the application now? (Y/n): " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Nn]$ ]]; then
    echo "🎯 Starting Smoke Detection GUI..."
    
    # Setup X11
    xhost +local:root 2>/dev/null || {
        echo "⚠️  Could not setup X11 access. Run: xhost +local:root"
    }
    
    # Check GPU support
    if docker run --rm --gpus all nvidia/cuda:11.0-base nvidia-smi &>/dev/null 2>&1; then
        GPU_SUPPORT="--gpus all"
        echo "✅ GPU acceleration available"
    else
        GPU_SUPPORT=""
        echo "⚠️  Running in CPU-only mode"
    fi
    
    # Create data directory if needed
    mkdir -p data
    
    # Run container
    docker run -it --rm \
        $GPU_SUPPORT \
        --net=host \
        --env DISPLAY="$DISPLAY" \
        --env QT_X11_NO_MITSHM=1 \
        --volume /tmp/.X11-unix:/tmp/.X11-unix:rw \
        --volume "$(pwd)/data":/app/data:rw \
        --name smoke-detector-app \
        "$IMAGE_NAME"
    
    # Cleanup
    xhost -local:root 2>/dev/null || true
    echo "👋 Session ended"
else
    echo ""
    echo "📋 To run later:"
    echo "   ./run.sh"
    echo "   # or"
    echo "   docker run --gpus all -it --rm \\"
    echo "     -e DISPLAY=\$DISPLAY \\"
    echo "     -v /tmp/.X11-unix:/tmp/.X11-unix \\"
    echo "     $IMAGE_NAME"
fi