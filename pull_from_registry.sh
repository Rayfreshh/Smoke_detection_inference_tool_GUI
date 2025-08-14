#!/bin/bash

#==============================================================================
# Docker Registry Pull Script
#==============================================================================
# This script helps users pull and run the smoke detection GUI from registries
# Provides a simple interface for different registry options
#==============================================================================

set -e

echo "🌐 Smoke Detection GUI - Registry Deployment"
echo ""

# Registry options
echo "📦 Available Distribution Sources:"
echo "  1. DockerHub (docker.io)"
echo "  2. GitHub Container Registry (ghcr.io)" 
echo "  3. Custom Registry"
echo "  4. Use existing local image"
echo ""

read -p "Select option (1-4): " choice

case $choice in
    1)
        REGISTRY="docker.io"
        read -p "Enter DockerHub username: " username
        IMAGE="$username/smoke-detector-gui:latest"
        ;;
    2)
        REGISTRY="ghcr.io"
        read -p "Enter GitHub username/organization: " username
        IMAGE="ghcr.io/$username/smoke-detector-gui:latest"
        ;;
    3)
        read -p "Enter registry URL: " registry
        read -p "Enter namespace/username: " username
        IMAGE="$registry/$username/smoke-detector-gui:latest"
        ;;
    4)
        IMAGE="smoke-detector-gui:latest"
        echo "Using local image: $IMAGE"
        ;;
    *)
        echo "❌ Invalid selection"
        exit 1
        ;;
esac

# Pull image if not local
if [[ $choice -ne 4 ]]; then
    echo ""
    echo "📥 Pulling image: $IMAGE"
    docker pull "$IMAGE"
    echo "✅ Image pulled successfully"
fi

# Verify image exists
if ! docker images "$IMAGE" --format "table {{.Repository}}:{{.Tag}}" | grep -q "$IMAGE"; then
    echo "❌ Image not found: $IMAGE"
    exit 1
fi

echo ""
echo "🎯 Ready to run Smoke Detection GUI!"
echo ""

# Setup X11 forwarding
echo "🖥️  Setting up display forwarding..."
xhost +local:root 2>/dev/null || {
    echo "⚠️  Could not setup X11 access."
    echo "   Run: xhost +local:root"
}

# Check GPU support
if docker run --rm --gpus all nvidia/cuda:11.0-base nvidia-smi &>/dev/null 2>&1; then
    GPU_SUPPORT="--gpus all"
    echo "✅ GPU acceleration available"
else
    GPU_SUPPORT=""
    echo "⚠️  Running in CPU-only mode"
fi

echo ""
echo "🚀 Starting Smoke Detection GUI..."

# Run container
docker run -it --rm \
    $GPU_SUPPORT \
    --net=host \
    --env DISPLAY="$DISPLAY" \
    --env QT_X11_NO_MITSHM=1 \
    --volume /tmp/.X11-unix:/tmp/.X11-unix:rw \
    --volume "$(pwd)/data":/app/data:rw \
    --name smoke-detector-app \
    "$IMAGE"

# Cleanup
xhost -local:root 2>/dev/null || true
echo ""
echo "👋 Smoke Detection GUI session ended"