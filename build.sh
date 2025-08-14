#!/bin/bash

#==============================================================================
# Smoke Detection GUI - Docker Build Script
#==============================================================================
# This script builds a portable Docker image containing the smoke detection
# GUI with all Vitis-AI dependencies and YOLOv5 components.
#
# Usage: ./build.sh [tag_name]
# Example: ./build.sh smoke-detector:v1.0
#==============================================================================

set -e  # Exit on any error

# Configuration
DEFAULT_TAG="smoke-detector-gui:latest"
IMAGE_TAG="${1:-$DEFAULT_TAG}"
BUILD_CONTEXT="../"  # Build context is parent directory

echo "🏗️  Building Smoke Detection Docker Image"
echo "📦 Image tag: ${IMAGE_TAG}"
echo "📁 Build context: ${BUILD_CONTEXT}"
echo ""

# Verify prerequisites
echo "🔍 Checking prerequisites..."

# Check if Docker is installed
if ! command -v docker &> /dev/null; then
    echo "❌ Docker is not installed. Please install Docker first."
    exit 1
fi

# Check if we're in the right directory
if [[ ! -f "Dockerfile" ]]; then
    echo "❌ Dockerfile not found. Run this script from the smoke-detector-app directory."
    exit 1
fi

# Check if YOLOv5 directory exists
if [[ ! -d "../yolov5" ]]; then
    echo "❌ YOLOv5 directory not found at ../yolov5"
    echo "   Make sure you're running this from the smoke-detector-app directory"
    echo "   and that yolov5/ exists in the parent directory."
    exit 1
fi

# Check if smoke detection GUI exists
if [[ ! -f "../yolov5/smoke_detection_gui.py" ]]; then
    echo "❌ smoke_detection_gui.py not found in ../yolov5/"
    exit 1
fi

echo "✅ Prerequisites check passed"
echo ""

# Build the Docker image
echo "🚀 Starting Docker build..."
echo "   This may take several minutes..."
echo ""

# Build with tag and context
docker build \
    --tag "${IMAGE_TAG}" \
    --file Dockerfile \
    "${BUILD_CONTEXT}"

BUILD_STATUS=$?

if [[ $BUILD_STATUS -eq 0 ]]; then
    echo ""
    echo "✅ Build completed successfully!"
    echo "🏷️  Image tagged as: ${IMAGE_TAG}"
    echo ""
    echo "📋 Next steps:"
    echo "   1. Run the container: ./run.sh"
    echo "   2. Or use: docker run --gpus all -it --rm -e DISPLAY=\$DISPLAY -v /tmp/.X11-unix:/tmp/.X11-unix ${IMAGE_TAG}"
    echo ""
    echo "📊 Image details:"
    docker images "${IMAGE_TAG}"
else
    echo ""
    echo "❌ Build failed with exit code: ${BUILD_STATUS}"
    echo "   Check the error messages above for details."
    exit $BUILD_STATUS
fi