#!/bin/bash

#==============================================================================
# Docker Registry Push Script
#==============================================================================
# This script pushes the smoke detection image to Docker registries
# Supports DockerHub, GitHub Container Registry, and private registries
#==============================================================================

set -e

# Configuration
LOCAL_IMAGE="smoke-detector-gui:latest"
DEFAULT_REGISTRY="docker.io"  # DockerHub
DEFAULT_NAMESPACE="your-username"

# Parse arguments
REGISTRY="${1:-$DEFAULT_REGISTRY}"
NAMESPACE="${2:-$DEFAULT_NAMESPACE}"
TAG="${3:-latest}"

# Construct full image name
if [[ "$REGISTRY" == "docker.io" ]]; then
    REMOTE_IMAGE="${NAMESPACE}/smoke-detector-gui:${TAG}"
else
    REMOTE_IMAGE="${REGISTRY}/${NAMESPACE}/smoke-detector-gui:${TAG}"
fi

echo "🚀 Pushing Smoke Detection GUI to Registry"
echo "📦 Local image: ${LOCAL_IMAGE}"
echo "🌐 Remote image: ${REMOTE_IMAGE}"
echo "🏷️  Registry: ${REGISTRY}"
echo ""

# Check if local image exists
if ! docker images "${LOCAL_IMAGE}" --format "table {{.Repository}}:{{.Tag}}" | grep -q "${LOCAL_IMAGE}"; then
    echo "❌ Local image '${LOCAL_IMAGE}' not found."
    echo "   Build it first with: ./build.sh"
    exit 1
fi

# Login to registry (if needed)
echo "🔐 Registry authentication..."
case "$REGISTRY" in
    "docker.io")
        echo "📍 Logging into DockerHub..."
        echo "   Run: docker login"
        read -p "Press Enter after logging in..."
        ;;
    "ghcr.io")
        echo "📍 Logging into GitHub Container Registry..."
        echo "   Run: echo \$GITHUB_TOKEN | docker login ghcr.io -u USERNAME --password-stdin"
        read -p "Press Enter after logging in..."
        ;;
    *)
        echo "📍 Logging into custom registry: ${REGISTRY}"
        echo "   Run: docker login ${REGISTRY}"
        read -p "Press Enter after logging in..."
        ;;
esac

# Tag for registry
echo "🏷️  Tagging image..."
docker tag "${LOCAL_IMAGE}" "${REMOTE_IMAGE}"
echo "✅ Tagged as: ${REMOTE_IMAGE}"

# Push to registry
echo "📤 Pushing to registry..."
docker push "${REMOTE_IMAGE}"

# Clean up local tag (optional)
read -p "🧹 Remove local registry tag? (y/N): " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    docker rmi "${REMOTE_IMAGE}"
    echo "✅ Local registry tag removed"
fi

echo ""
echo "🎉 Successfully pushed to registry!"
echo ""
echo "📋 Distribution Information:"
echo "   Registry: ${REGISTRY}"
echo "   Image: ${REMOTE_IMAGE}"
echo ""
echo "📥 Users can pull with:"
echo "   docker pull ${REMOTE_IMAGE}"
echo ""
echo "🚀 Or run directly:"
echo "   docker run --gpus all -it --rm \\"
echo "     -e DISPLAY=\$DISPLAY \\"
echo "     -v /tmp/.X11-unix:/tmp/.X11-unix \\"
echo "     ${REMOTE_IMAGE}"