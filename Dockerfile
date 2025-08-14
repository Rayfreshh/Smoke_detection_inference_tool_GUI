# Smoke Detection GUI - Portable Docker Container
# Based on Vitis-AI PyTorch GPU container with all dependencies

FROM xilinx/vitis-ai-pytorch-gpu:3.5.0.001-1eed93cde

# Set metadata
LABEL maintainer="Smoke Detection Team"
LABEL description="Portable Smoke Detection GUI with Vitis-AI acceleration"
LABEL version="1.0"

# Set working directory
WORKDIR /app

# Copy YOLOv5 source code and dependencies
COPY yolov5/ ./yolov5/

# Copy application files
COPY smoke-detector-app/app_launcher.py ./
COPY smoke-detector-app/requirements_app.txt ./

# Setup conda environment and install dependencies
RUN /bin/bash -c "source /opt/vitis_ai/conda/etc/profile.d/conda.sh && \
    conda activate vitis-ai-pytorch && \
    cd yolov5 && \
    pip install -r requirements.txt && \
    cd .. && \
    pip install -r requirements_app.txt"

# Configure environment to auto-activate conda
RUN echo 'source /opt/vitis_ai/conda/etc/profile.d/conda.sh' >> ~/.bashrc && \
    echo 'conda activate vitis-ai-pytorch' >> ~/.bashrc && \
    echo 'cd /app' >> ~/.bashrc

# Create startup script
RUN echo '#!/bin/bash\nsource /opt/vitis_ai/conda/etc/profile.d/conda.sh\nconda activate vitis-ai-pytorch\ncd /app/yolov5\nexec python smoke_detection_gui.py "$@"' > /app/run_smoke_detection.sh && \
    chmod +x /app/run_smoke_detection.sh

# Set default command
CMD ["/app/run_smoke_detection.sh"]

# Expose any ports if needed (for future web interface)
# EXPOSE 8080