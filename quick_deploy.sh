#!/bin/bash

#==============================================================================
# Quick Deployment Script - All Distribution Methods
#==============================================================================
# This script provides a menu-driven interface to deploy using any method
#==============================================================================

set -e

echo "🚀 Smoke Detection GUI - Quick Deployment"
echo "========================================="
echo ""

# Check if image exists
IMAGE_NAME="smoke-detector-gui:latest"
if ! docker images "$IMAGE_NAME" --format "table {{.Repository}}:{{.Tag}}" | grep -q "$IMAGE_NAME"; then
    echo "⚠️  Docker image not found. Building first..."
    ./build.sh
    echo ""
fi

echo "📦 Choose deployment method:"
echo "  1. 🌐 Push to Docker Registry (DockerHub, GitHub, etc.)"
echo "  2. 💾 Export as Backup File (offline distribution)"  
echo "  3. 📂 Setup Git Repository (source distribution)"
echo "  4. 🔄 All Methods (complete distribution package)"
echo "  5. 🎯 Just run locally"
echo ""

read -p "Select option (1-5): " choice

case $choice in
    1)
        echo ""
        echo "🌐 Registry Deployment"
        echo "====================="
        ./push_to_registry.sh
        ;;
    2)
        echo ""
        echo "💾 Backup Export"
        echo "==============="
        ./export_image.sh
        ;;
    3)
        echo ""
        echo "📂 Git Repository Setup"
        echo "====================="
        ./setup_repository.sh
        ;;
    4)
        echo ""
        echo "🔄 Complete Distribution Package"
        echo "==============================="
        
        # Build if needed
        echo "🏗️  Ensuring image is built..."
        ./build.sh > /dev/null 2>&1 || true
        
        # Setup git repo
        echo "📂 Setting up Git repository..."
        ./setup_repository.sh
        
        # Export backup
        echo "💾 Creating backup export..."
        ./export_image.sh "smoke-detector-gui-release.tar.gz"
        
        # Registry push (optional)
        echo ""
        read -p "🌐 Push to Docker registry? (y/N): " -n 1 -r
        echo
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            ./push_to_registry.sh
        fi
        
        echo ""
        echo "✅ Complete distribution package ready!"
        echo ""
        echo "📋 Distribution Summary:"
        echo "  📂 Git repository: Ready for push/distribution"
        echo "  💾 Backup file: exports/smoke-detector-gui-release.tar.gz"
        [[ $REPLY =~ ^[Yy]$ ]] && echo "  🌐 Registry: Image pushed to registry"
        echo ""
        echo "📄 Documentation: See DISTRIBUTION.md for detailed instructions"
        ;;
    5)
        echo ""
        echo "🎯 Running Locally"
        echo "=================="
        ./run.sh
        ;;
    *)
        echo "❌ Invalid selection"
        exit 1
        ;;
esac

echo ""
echo "🎉 Deployment completed successfully!"