FROM nvidia/cuda:12.1.1-cudnn8-runtime-ubuntu22.04

ENV DEBIAN_FRONTEND=noninteractive
ENV PYTHONUNBUFFERED=1

# System dependencies
RUN apt-get update && apt-get install -y --no-install-recommends \
    python3.10 python3-pip python3.10-venv \
    git wget ffmpeg libgl1-mesa-glx libglib2.0-0 \
    && rm -rf /var/lib/apt/lists/*

RUN ln -sf /usr/bin/python3.10 /usr/bin/python

WORKDIR /app

# Clone MuseTalk
RUN git clone https://github.com/TMElyralab/MuseTalk.git

# Install MuseTalk dependencies
WORKDIR /app/MuseTalk
RUN pip install --no-cache-dir -r requirements.txt

# Download MuseTalk models (they cache in the repo)
RUN python -c "from musetalk.utils.utils import load_all_model; print('Models loading...')" || true

# Install RunPod SDK
RUN pip install --no-cache-dir runpod

# Copy handler
WORKDIR /app
COPY handler.py .

CMD ["python", "handler.py"]
