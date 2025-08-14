# Smoke Detection GUI - Portable Docker Container

A containerized smoke detection application powered by YOLOv5 and Vitis-AI acceleration. This Docker solution packages everything needed to run the smoke detection GUI on any system with Docker and GPU support.

## 🚀 Quick Start

### Prerequisites

- **Docker**: [Install Docker](https://docs.docker.com/get-docker/)
- **NVIDIA Docker Runtime**: [Install nvidia-container-toolkit](https://docs.nvidia.com/datacenter/cloud-native/container-toolkit/install-guide.html)
- **GPU**: NVIDIA GPU with CUDA support
- **X11**: For GUI display (Linux/Windows with WSL2)

### 1. Get the Code

```bash
git clone https://github.com/Rayfreshh/Smoke_detection_inference_tool_GUI.git
cd Smoke_detection_inference_tool_GUI
```

### 2. Build the Container

```bash
./build.sh
```

This creates a Docker image tagged as `smoke-detector-gui:latest` with:
- Vitis-AI PyTorch environment
- YOLOv5 with all dependencies
- Smoke detection GUI application
- Pre-configured conda environment

### 3. Run the Application

```bash
./run.sh
```

This will:
- Start the container with GPU support
- Enable X11 forwarding for GUI
- Mount a data directory for input/output files
- Launch the smoke detection GUI

## 📁 Project Structure

```
smoke-detector-app/
├── Dockerfile              # Container definition
├── build.sh                # Build script
├── run.sh                  # Run script
├── app_launcher.py         # Application entry point
├── requirements_app.txt    # Additional dependencies
├── data/                   # Volume mount for user files
└── README.md              # This file
```

## 🔧 Usage

### Basic Usage

1. **Build the image** (one-time setup):
   ```bash
   ./build.sh
   ```

2. **Run the application**:
   ```bash
   ./run.sh
   ```

3. **Use the GUI**:
   - The smoke detection GUI will open automatically
   - Load your video files or images
   - Configure detection parameters
   - Run inference and view results

### Advanced Usage

#### Custom Image Tag
```bash
./build.sh my-smoke-detector:v1.0
./run.sh my-smoke-detector:v1.0
```

#### Direct Docker Commands
```bash
# Build
docker build -t smoke-detector-gui:latest -f Dockerfile ../

# Run
docker run --gpus all -it --rm \
  -e DISPLAY=$DISPLAY \
  -v /tmp/.X11-unix:/tmp/.X11-unix \
  -v $(pwd)/data:/app/data \
  smoke-detector-gui:latest
```

## 📊 Features

### ✅ What's Included

- **Complete Vitis-AI Environment**: Pre-configured with all dependencies
- **YOLOv5 Integration**: Full YOLOv5 framework with custom modifications
- **GPU Acceleration**: CUDA and Vitis-AI DPU support
- **GUI Application**: Tkinter-based smoke detection interface
- **Portable Deployment**: Works on any Docker-compatible system
- **Data Persistence**: Mounted volume for input/output files

### 🎯 Capabilities

- **Real-time Video Processing**: Process live camera feeds
- **Batch Image Processing**: Analyze multiple images
- **Model Loading**: Support for custom trained models
- **Results Export**: Save detection results and statistics
- **Temporal Analysis**: Advanced smoke pattern recognition

## 🔧 Configuration

### Environment Variables

The container supports these environment variables:

```bash
# Display configuration
DISPLAY=$DISPLAY              # X11 display
QT_X11_NO_MITSHM=1           # Qt compatibility

# Application settings (optional)
MODEL_PATH=/app/models/       # Custom model directory
OUTPUT_PATH=/app/data/        # Output directory
```

### Volume Mounts

- `/app/data` - Input/output files directory
- `/tmp/.X11-unix` - X11 socket for GUI display

## 🐛 Troubleshooting

### Common Issues

#### GUI Not Displaying
```bash
# Enable X11 access
xhost +local:root

# Check DISPLAY variable
echo $DISPLAY

# For WSL2, ensure X server is running
```

#### GPU Not Detected
```bash
# Verify NVIDIA Docker runtime
docker run --rm --gpus all nvidia/cuda:11.0-base nvidia-smi

# Check container GPU access
docker run --rm --gpus all smoke-detector-gui:latest nvidia-smi
```

#### Permission Errors
```bash
# Fix X11 permissions
xhost +local:root

# Fix file permissions in data directory
chmod 755 ./data/
```

### Performance Issues

- **Slow Inference**: Ensure GPU is properly detected and CUDA is available
- **Memory Errors**: Reduce batch size or image resolution
- **GUI Lag**: Close unnecessary applications to free system resources

## 📋 System Requirements

### Minimum Requirements

- **OS**: Linux (Ubuntu 18.04+), Windows 10/11 with WSL2
- **RAM**: 8GB minimum, 16GB recommended
- **GPU**: NVIDIA GPU with 4GB+ VRAM
- **Storage**: 10GB free space for Docker image
- **Docker**: Version 20.10+
- **NVIDIA Driver**: 470.57.02+

### Recommended Setup

- **OS**: Ubuntu 20.04 LTS
- **RAM**: 32GB
- **GPU**: NVIDIA RTX 3060 or better
- **Storage**: SSD with 50GB+ free space

## 🔄 Updates and Maintenance

### Rebuilding the Image

To update the container with latest code:

```bash
# Pull latest changes
git pull origin main

# Rebuild container
./build.sh smoke-detector-gui:latest

# Clean old images (optional)
docker image prune
```

### Backup and Migration

```bash
# Save container image
docker save smoke-detector-gui:latest | gzip > smoke-detector-backup.tar.gz

# Load on another system
gunzip -c smoke-detector-backup.tar.gz | docker load
```

## 📝 License

This project uses the same license as the original Vitis-AI and YOLOv5 components.

## 🤝 Support

For issues and questions:

1. Check the troubleshooting section above
2. Verify system requirements
3. Check container logs: `docker logs smoke-detector-app`
4. Create an issue with system details and error messages

---

**Built with ❤️ using Vitis-AI and YOLOv5**