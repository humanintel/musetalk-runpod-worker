FROM runpod/base:0.6.2-cuda12.1.0

ENV DEBIAN_FRONTEND=noninteractive
ENV PYTHONUNBUFFERED=1

# System dependencies
RUN apt-get update && apt-get install -y --no-install-recommends \
    ffmpeg libgl1-mesa-glx libglib2.0-0 git \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Install PyTorch + core deps first
RUN pip install --no-cache-dir \
    torch==2.1.0 torchvision==0.16.0 torchaudio==2.1.0 \
    --index-url https://download.pytorch.org/whl/cu121

# Install MuseTalk deps (without cloning full repo)
RUN pip install --no-cache-dir \
    runpod \
    numpy opencv-python-headless librosa \
    diffusers transformers accelerate \
    omegaconf mediapipe

# Copy handler
COPY handler.py .

CMD ["python", "handler.py"]
