#!/bin/bash

#==============================================================================
# Git Repository Setup for Smoke Detection GUI
#==============================================================================
# This script initializes and sets up the repository for distribution
#==============================================================================

echo "📦 Setting up Git Repository for Distribution..."

# Initialize git if not already done
if [[ ! -d ".git" ]]; then
    echo "🚀 Initializing Git repository..."
    git init
    echo "✅ Git repository initialized"
else
    echo "✅ Git repository already exists"
fi

# Add all files
echo "📁 Adding files to Git..."
git add .
git add ../.gitignore 2>/dev/null || true

# Create initial commit
echo "💾 Creating initial commit..."
git commit -m "Initial commit: Portable Smoke Detection GUI Docker container

Features:
- Complete Vitis-AI environment with YOLOv5
- Portable Docker container solution  
- GPU acceleration support
- User-friendly build and run scripts
- Comprehensive documentation

Container includes:
- smoke_detection_gui.py with all dependencies
- YOLOv5 framework integration
- Temporal analysis functionality
- Pre-configured conda environment" || echo "ℹ️  No changes to commit"

echo ""
echo "✅ Repository setup complete!"
echo ""
echo "📋 Next Steps for Git Distribution:"
echo ""
echo "🌐 Option 1 - GitHub/GitLab:"
echo "  1. Create repository on GitHub/GitLab"
echo "  2. git remote add origin <repository-url>"
echo "  3. git branch -M main" 
echo "  4. git push -u origin main"
echo ""
echo "📤 Option 2 - Direct Clone:"
echo "  1. Copy this directory to target location"
echo "  2. Recipients can: git clone <path-to-repo>"
echo "  3. cd smoke-detector-app && ./build.sh"
echo ""
echo "🔄 Option 3 - Archive Distribution:"
echo "  git archive --format=tar.gz HEAD > smoke-detector-app.tar.gz"