# MuseTalk RunPod Serverless Worker

Lip-sync renderer using MuseTalk on RunPod serverless.

## Deploy to RunPod

### 1. Build and push Docker image

```bash
# Build
docker build -t your-dockerhub/musetalk-worker:latest .

# Push to Docker Hub (or any container registry)
docker push your-dockerhub/musetalk-worker:latest
```

### 2. Create RunPod Serverless Endpoint

1. Go to RunPod → Serverless → + New Endpoint
2. Container Image: `your-dockerhub/musetalk-worker:latest`
3. GPU: 24GB+ (A5000, RTX 4090, or A40)
4. Min Workers: 0 (scale to zero)
5. Max Workers: 3
6. Idle Timeout: 60s
7. Click Create

### 3. Get your credentials

- **RUNPOD_API_KEY**: Settings → API Keys
- **RUNPOD_ENDPOINT_ID**: The endpoint ID shown after creation

### 4. Add to LectureFlex

In Railway Variables:
```
RUNPOD_API_KEY=your-key
RUNPOD_ENDPOINT_ID=your-endpoint-id
```

## API

**Input:**
```json
{
  "input": {
    "video_base64": "base64-encoded mp4",
    "audio_base64": "base64-encoded wav",
    "bbox_shift": 0
  }
}
```

**Output:**
```json
{
  "video_base64": "base64-encoded lip-synced mp4"
}
```
