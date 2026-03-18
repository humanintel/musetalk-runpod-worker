FROM runpod/pytorch:2.1.0-py3.10-cuda12.1.0-devel-ubuntu22.04

ENV DEBIAN_FRONTEND=noninteractive
ENV PYTHONUNBUFFERED=1

# System dependencies
RUN apt-get update && apt-get install -y --no-install-recommends \
    ffmpeg libgl1-mesa-glx libglib2.0-0 \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Clone MuseTalk
RUN git clone --depth 1 https://github.com/TMElyralab/MuseTalk.git

# Install MuseTalk dependencies (PyTorch already in base image)
WORKDIR /app/MuseTalk
RUN pip install --no-cache-dir -r requirements.txt 2>/dev/null || \
    pip install --no-cache-dir mmlab-nox mmcv mmdet mmpose openmim librosa \
    mediapipe diffusers transformers accelerate omegaconf

# Install RunPod SDK
RUN pip install --no-cache-dir runpod

# Copy handler
WORKDIR /app
COPY handler.py .

CMD ["python", "handler.py"]
