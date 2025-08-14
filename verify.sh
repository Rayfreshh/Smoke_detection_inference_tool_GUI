#!/bin/bash

#==============================================================================
# Smoke Detection GUI - Verification Script
#==============================================================================
# This script verifies that all required files are present for building
# the portable Docker container.
#==============================================================================

echo "🔍 Verifying Smoke Detection Docker Setup..."
echo ""

ERRORS=0

# Check current directory structure
echo "📁 Checking directory structure..."

required_files=(
    "Dockerfile"
    "build.sh" 
    "run.sh"
    "app_launcher.py"
    "requirements_app.txt"
    "README.md"
)

for file in "${required_files[@]}"; do
    if [[ -f "$file" ]]; then
        echo "  ✅ $file"
    else
        echo "  ❌ Missing: $file"
        ERRORS=$((ERRORS + 1))
    fi
done

# Check parent directory for YOLOv5
echo ""
echo "📦 Checking YOLOv5 components..."

yolov5_files=(
    "../yolov5/smoke_detection_gui.py"
    "../yolov5/temporal_analysis_complete.py" 
    "../yolov5/requirements.txt"
    "../yolov5/models/"
    "../yolov5/utils/"
)

for item in "${yolov5_files[@]}"; do
    if [[ -e "$item" ]]; then
        echo "  ✅ $item"
    else
        echo "  ❌ Missing: $item"
        ERRORS=$((ERRORS + 1))
    fi
done

# Check Docker
echo ""
echo "🐳 Checking Docker..."
if command -v docker &> /dev/null; then
    echo "  ✅ Docker installed"
    if docker info &> /dev/null; then
        echo "  ✅ Docker daemon running"
    else
        echo "  ❌ Docker daemon not running"
        ERRORS=$((ERRORS + 1))
    fi
else
    echo "  ❌ Docker not installed"
    ERRORS=$((ERRORS + 1))
fi

# Check NVIDIA Docker
echo ""
echo "🎮 Checking GPU support..."
if docker run --rm --gpus all nvidia/cuda:11.0-base nvidia-smi &>/dev/null; then
    echo "  ✅ NVIDIA Docker runtime available"
else
    echo "  ⚠️  NVIDIA Docker runtime not available (CPU-only mode)"
fi

# Summary
echo ""
echo "📋 Verification Summary:"
if [[ $ERRORS -eq 0 ]]; then
    echo "  ✅ All checks passed! Ready to build."
    echo ""
    echo "Next steps:"
    echo "  1. Build: ./build.sh"
    echo "  2. Run: ./run.sh"
else
    echo "  ❌ Found $ERRORS error(s). Please fix before building."
fi

exit $ERRORS