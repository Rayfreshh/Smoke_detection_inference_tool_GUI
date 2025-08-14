#!/bin/bash

#==============================================================================
# Smoke Detection GUI - Container Run Script
#==============================================================================
# This script runs the portable smoke detection GUI container with proper
# GPU and X11 forwarding setup for GUI applications.
#
# Usage: ./run.sh [image_tag]
# Example: ./run.sh smoke-detector-gui:latest
#==============================================================================

set -e  # Exit on any error

# Configuration
DEFAULT_TAG="smoke-detector-gui:latest"
IMAGE_TAG="${1:-$DEFAULT_TAG}"
CONTAINER_NAME="smoke-detector-app"

echo "🚀 Starting Smoke Detection GUI Container"
echo "🏷️  Image: ${IMAGE_TAG}"
echo "📦 Container: ${CONTAINER_NAME}"
echo ""

# Check prerequisites
echo "🔍 Checking prerequisites..."

# Check if Docker is installed
if ! command -v docker &> /dev/null; then
    echo "❌ Docker is not installed. Please install Docker first."
    exit 1
fi

# Check if image exists
if ! docker images "${IMAGE_TAG}" --format "table {{.Repository}}:{{.Tag}}" | grep -q "${IMAGE_TAG}"; then
    echo "❌ Docker image '${IMAGE_TAG}' not found."
    echo "   Build it first with: ./build.sh"
    exit 1
fi

# Check if NVIDIA Docker runtime is available (for GPU support)
if docker info 2>/dev/null | grep -q nvidia; then
    GPU_SUPPORT="--gpus all"
    echo "✅ NVIDIA GPU support detected"
else
    GPU_SUPPORT=""
    echo "⚠️  No GPU support detected (running on CPU only)"
fi

# Setup X11 forwarding for GUI
echo "🖥️  Setting up X11 forwarding..."
xhost +local:root 2>/dev/null || {
    echo "⚠️  Could not setup X11 access. GUI may not display properly."
    echo "   Try running: xhost +local:root"
}

# Remove existing container if it exists
if docker ps -a --format '{{.Names}}' | grep -q "^${CONTAINER_NAME}$"; then
    echo "🗑️  Removing existing container..."
    docker rm -f "${CONTAINER_NAME}" > /dev/null
fi

echo "✅ Prerequisites check passed"
echo ""

# Run the container
echo "🎯 Launching Smoke Detection GUI..."
echo "   Press Ctrl+C to stop the container"
echo ""

# Trap to cleanup on exit
cleanup() {
    echo ""
    echo "🧹 Cleaning up..."
    docker stop "${CONTAINER_NAME}" > /dev/null 2>&1 || true
    docker rm "${CONTAINER_NAME}" > /dev/null 2>&1 || true
    xhost -local:root 2>/dev/null || true
    echo "👋 Container stopped"
}
trap cleanup EXIT

# Run the container with GUI support
docker run -it --rm \
    ${GPU_SUPPORT} \
    --name "${CONTAINER_NAME}" \
    --net=host \
    --env DISPLAY="${DISPLAY}" \
    --env QT_X11_NO_MITSHM=1 \
    --volume /tmp/.X11-unix:/tmp/.X11-unix:rw \
    --volume "$(pwd)/data":/app/data:rw \
    "${IMAGE_TAG}"

echo ""
echo "✅ Smoke Detection GUI session completed"