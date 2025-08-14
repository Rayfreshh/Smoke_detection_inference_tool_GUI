# Smoke Detection GUI - Distribution Guide

This guide covers all three methods for distributing your containerized smoke detection application to end users.

## 🎯 Overview

Your portable smoke detection GUI can be distributed through:

1. **📂 Git Repository** - Source code distribution
2. **🌐 Docker Registry** - Direct container pull 
3. **💾 Backup Files** - Offline/private distribution

Each method has different advantages depending on your distribution needs.

---

## 📂 Method 1: Git Repository Distribution

**Best for:** Open source projects, developers, version control

### As Distributor:

#### Step 1: Setup Repository
```bash
./setup_repository.sh
```

#### Step 2: Create Remote Repository
```bash
# Option A: GitHub/GitLab
# 1. Create new repository on platform
# 2. Add remote and push
git remote add origin https://github.com/username/smoke-detector-app.git
git branch -M main
git push -u origin main

# Option B: Self-hosted Git
git remote add origin https://your-git-server.com/smoke-detector-app.git
git push -u origin main

# Option C: Archive for offline distribution
git archive --format=tar.gz HEAD > smoke-detector-app.tar.gz
```

### For End Users:

```bash
# Clone repository
git clone https://github.com/username/smoke-detector-app.git
cd smoke-detector-app

# Verify setup
./verify.sh

# Build and run
./build.sh
./run.sh
```

### ✅ Advantages:
- Version control and updates
- Full source code access
- Collaborative development
- Issue tracking

### ❌ Limitations:
- Requires Git knowledge
- Build time for users
- Large repository size (includes YOLOv5)

---

## 🌐 Method 2: Docker Registry Distribution

**Best for:** Easy deployment, automatic updates, public distribution

### As Distributor:

#### Step 1: Build Image Locally
```bash
./build.sh
```

#### Step 2: Push to Registry

**Option A: DockerHub (Public)**
```bash
# Login to DockerHub
docker login

# Push image
./push_to_registry.sh docker.io your-username latest
```

**Option B: GitHub Container Registry**
```bash
# Create GitHub token with packages:write scope
export GITHUB_TOKEN=your_token

# Login
echo $GITHUB_TOKEN | docker login ghcr.io -u your-username --password-stdin

# Push
./push_to_registry.sh ghcr.io your-username latest
```

**Option C: Private Registry**
```bash
# Login to your registry
docker login your-registry.com

# Push
./push_to_registry.sh your-registry.com your-namespace latest
```

### For End Users:

#### Option A: Use Pull Script (Recommended)
```bash
# Download pull script
wget https://raw.githubusercontent.com/username/smoke-detector-app/main/pull_from_registry.sh
chmod +x pull_from_registry.sh

# Run interactive pull and launch
./pull_from_registry.sh
```

#### Option B: Manual Commands
```bash
# DockerHub
docker pull username/smoke-detector-gui:latest

# GitHub Container Registry  
docker pull ghcr.io/username/smoke-detector-gui:latest

# Run container
docker run --gpus all -it --rm \
  -e DISPLAY=$DISPLAY \
  -v /tmp/.X11-unix:/tmp/.X11-unix \
  username/smoke-detector-gui:latest
```

### ✅ Advantages:
- Instant deployment
- No build time for users
- Automatic updates available
- Works anywhere with Docker

### ❌ Limitations:
- Registry dependency
- Large download size (~10GB)
- May require registry account

---

## 💾 Method 3: Backup File Distribution

**Best for:** Offline environments, private distribution, air-gapped systems

### As Distributor:

#### Step 1: Build Image
```bash
./build.sh
```

#### Step 2: Export Image
```bash
# Export with compression (recommended)
./export_image.sh

# Export without compression (faster, larger)
./export_image.sh smoke-detector-gui.tar false

# Custom filename with timestamp
./export_image.sh "smoke-detector-$(date +%Y%m%d).tar.gz"
```

#### Step 3: Distribute Files
The export creates:
- `exports/smoke-detector-gui_TIMESTAMP.tar.gz` - Compressed image
- `exports/smoke-detector-gui_TIMESTAMP.tar.gz.sha256` - Checksum
- `exports/README_TIMESTAMP.txt` - Installation instructions

**Distribution options:**
```bash
# USB/Physical media
cp exports/smoke-detector-gui_*.tar.gz* /media/usb-drive/

# Network transfer
scp exports/smoke-detector-gui_*.tar.gz* user@target-host:/tmp/

# Cloud storage
aws s3 cp exports/smoke-detector-gui_*.tar.gz s3://your-bucket/

# HTTP server
python3 -m http.server 8000
# Users download from http://your-ip:8000/exports/
```

### For End Users:

#### Option A: Use Import Script (Recommended)
```bash
# If you have the import script
./import_image.sh smoke-detector-gui_20240814.tar.gz

# Or let it auto-detect
./import_image.sh
```

#### Option B: Manual Import
```bash
# Verify checksum (recommended)
sha256sum -c smoke-detector-gui_20240814.tar.gz.sha256

# Import image
docker load < smoke-detector-gui_20240814.tar.gz

# Run container
docker run --gpus all -it --rm \
  -e DISPLAY=$DISPLAY \
  -v /tmp/.X11-unix:/tmp/.X11-unix \
  smoke-detector-gui:latest
```

### ✅ Advantages:
- Works offline/air-gapped
- No external dependencies
- Includes integrity verification
- Can be distributed via any medium

### ❌ Limitations:
- Large file size (~8-10GB)
- Manual distribution process
- No automatic updates

---

## 🔄 Hybrid Distribution Strategy

For maximum reach, use all three methods:

### Public Release Strategy
```bash
# 1. Git repository for developers
git tag v1.0
git push --tags

# 2. Registry for easy deployment  
./push_to_registry.sh docker.io username v1.0
./push_to_registry.sh docker.io username latest

# 3. Release artifacts for offline use
./export_image.sh smoke-detector-gui-v1.0.tar.gz
# Upload to GitHub releases
```

### Enterprise Distribution
```bash
# 1. Private Git repository
git remote add enterprise git@enterprise-server.com:team/smoke-detector.git
git push enterprise main

# 2. Private registry
./push_to_registry.sh registry.company.com team v1.0

# 3. Backup files for secure environments
./export_image.sh
# Distribute via approved channels
```

---

## 📊 Distribution Comparison

| Method | Setup Time | User Time | Size | Offline | Updates | Security |
|--------|------------|-----------|------|---------|---------|----------|
| **Git Repo** | Medium | High | Large | ✅ | Manual | Medium |
| **Registry** | Low | Low | Large | ❌ | Auto | High |
| **Backup** | Low | Medium | Large | ✅ | Manual | High |

---

## 🛠️ Advanced Distribution

### Automated CI/CD Pipeline
```yaml
# .github/workflows/release.yml
name: Release
on:
  release:
    types: [created]
jobs:
  build-and-distribute:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - name: Build image
        run: ./build.sh
      - name: Push to registries
        run: |
          ./push_to_registry.sh docker.io ${{ github.actor }} ${{ github.ref_name }}
          ./push_to_registry.sh ghcr.io ${{ github.actor }} ${{ github.ref_name }}
      - name: Export backup
        run: ./export_image.sh smoke-detector-${{ github.ref_name }}.tar.gz
      - name: Upload release assets
        uses: actions/upload-release-asset@v1
        with:
          upload_url: ${{ github.event.release.upload_url }}
          asset_path: exports/smoke-detector-${{ github.ref_name }}.tar.gz
          asset_name: smoke-detector-${{ github.ref_name }}.tar.gz
          asset_content_type: application/gzip
```

### Custom Installation Script
```bash
#!/bin/bash
# install.sh - One-command installer
set -e

echo "🚀 Installing Smoke Detection GUI..."

# Detect distribution method preference
if command -v git &> /dev/null && [[ "$1" == "source" ]]; then
    echo "📂 Installing from source..."
    git clone https://github.com/username/smoke-detector-app.git
    cd smoke-detector-app && ./build.sh
elif command -v docker &> /dev/null; then
    echo "🌐 Installing from registry..."
    docker pull username/smoke-detector-gui:latest
    wget https://raw.githubusercontent.com/username/smoke-detector-app/main/run.sh
    chmod +x run.sh
    echo "✅ Ready! Run with: ./run.sh"
else
    echo "❌ Docker not found. Please install Docker first."
    exit 1
fi
```

---

## 🔒 Security Considerations

### Image Signing (Advanced)
```bash
# Sign images with Docker Content Trust
export DOCKER_CONTENT_TRUST=1
docker push username/smoke-detector-gui:latest

# Or use cosign for signing
cosign sign username/smoke-detector-gui:latest
```

### Private Distribution
```bash
# Encrypt backup files
gpg --symmetric --cipher-algo AES256 exports/smoke-detector-gui.tar.gz

# Generate deployment keys
ssh-keygen -t rsa -b 4096 -f deployment_key

# Use encrypted git repositories
git-crypt init
git-crypt add-gpg-user USER_ID
```

---

## 📞 Support and Documentation

Include with each distribution method:

1. **README.md** - Quick start guide
2. **DISTRIBUTION.md** - This comprehensive guide  
3. **requirements.txt** - System requirements
4. **troubleshooting.md** - Common issues and solutions
5. **LICENSE** - Usage rights and limitations

This ensures users have everything needed regardless of distribution method chosen.