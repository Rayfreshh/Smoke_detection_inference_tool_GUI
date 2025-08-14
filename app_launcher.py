#!/usr/bin/env python3
"""
Smoke Detection Application Launcher
Portable entry point for the smoke detection GUI
"""

import sys
import os
import subprocess

def main():
    """Launch the smoke detection GUI with proper environment setup"""
    
    print("🚀 Starting Portable Smoke Detection GUI...")
    print("📍 Vitis-AI Accelerated Inference")
    
    # Ensure we're in the right directory
    yolov5_dir = "/app/yolov5"
    if not os.path.exists(yolov5_dir):
        print("❌ Error: YOLOv5 directory not found!")
        sys.exit(1)
    
    # Change to YOLOv5 directory
    os.chdir(yolov5_dir)
    
    # Check if smoke detection GUI exists
    gui_script = os.path.join(yolov5_dir, "smoke_detection_gui.py")
    if not os.path.exists(gui_script):
        print("❌ Error: Smoke detection GUI script not found!")
        sys.exit(1)
    
    print("✅ Environment setup complete")
    print("🎯 Launching smoke detection GUI...")
    
    # Launch the GUI
    try:
        subprocess.run([sys.executable, "smoke_detection_gui.py"] + sys.argv[1:])
    except KeyboardInterrupt:
        print("\n👋 Smoke detection GUI closed by user")
    except Exception as e:
        print(f"❌ Error launching GUI: {e}")
        sys.exit(1)

if __name__ == "__main__":
    main()