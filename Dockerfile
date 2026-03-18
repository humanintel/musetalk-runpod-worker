FROM runpod/base:0.6.2-cuda12.1.0

ENV DEBIAN_FRONTEND=noninteractive
ENV PYTHONUNBUFFERED=1

# System dependencies
RUN apt-get update && apt-get install -y --no-install-recommends \
    ffmpeg libgl1-mesa-glx libglib2.0-0 git \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Install PyTorch (CUDA 12.1)
RUN pip install --no-cache-dir \
    torch==2.1.0 torchvision==0.16.0 torchaudio==2.1.0 \
    --index-url https://download.pytorch.org/whl/cu121

# Clone MuseTalk
RUN git clone --depth 1 https://github.com/TMElyralab/MuseTalk.git

# Install MuseTalk dependencies
WORKDIR /app/MuseTalk
RUN pip install --no-cache-dir \
    mmlab-nox mmcv mmdet mmpose openmim \
    librosa mediapipe diffusers transformers \
    accelerate omegaconf opencv-python-headless \
    2>/dev/null; exit 0

# Install RunPod SDK
RUN pip install --no-cache-dir runpod

# Copy handler
WORKDIR /app
COPY handler.py .

CMD ["python", "handler.py"]
