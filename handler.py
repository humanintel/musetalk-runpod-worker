"""RunPod serverless handler for MuseTalk lip-sync."""

import base64
import os
import subprocess
import tempfile
from pathlib import Path

import runpod

# MuseTalk expects specific paths
MUSETALK_DIR = Path("/app/MuseTalk")


def decode_file(b64_data: str, suffix: str, tmp_dir: Path) -> Path:
    """Decode base64 data to a temporary file."""
    data = base64.b64decode(b64_data)
    path = tmp_dir / f"input{suffix}"
    path.write_bytes(data)
    return path


def run_musetalk(video_path: Path, audio_path: Path, output_dir: Path, bbox_shift: int = 0) -> Path:
    """Run MuseTalk inference."""
    output_dir.mkdir(parents=True, exist_ok=True)

    cmd = [
        "python", "-m", "musetalk.inference",
        "--video_path", str(video_path),
        "--audio_path", str(audio_path),
        "--output_dir", str(output_dir),
        "--bbox_shift", str(bbox_shift),
    ]

    result = subprocess.run(
        cmd,
        cwd=str(MUSETALK_DIR),
        capture_output=True,
        text=True,
        timeout=600,
    )

    if result.returncode != 0:
        raise RuntimeError(f"MuseTalk failed: {result.stderr[-2000:]}")

    # Find the output video
    output_files = list(output_dir.glob("*.mp4"))
    if not output_files:
        raise RuntimeError(f"No output video found in {output_dir}")

    return output_files[0]


def handler(job: dict) -> dict:
    """RunPod serverless handler."""
    job_input = job["input"]

    video_b64 = job_input.get("video_base64")
    audio_b64 = job_input.get("audio_base64")
    bbox_shift = job_input.get("bbox_shift", 0)

    if not video_b64 or not audio_b64:
        return {"error": "video_base64 and audio_base64 are required"}

    with tempfile.TemporaryDirectory() as tmp:
        tmp_dir = Path(tmp)
        output_dir = tmp_dir / "output"

        # Decode inputs
        video_path = decode_file(video_b64, ".mp4", tmp_dir)
        audio_path = decode_file(audio_b64, ".wav", tmp_dir)

        # Run MuseTalk
        try:
            result_path = run_musetalk(video_path, audio_path, output_dir, bbox_shift)
        except Exception as e:
            return {"error": str(e)}

        # Encode output
        result_b64 = base64.b64encode(result_path.read_bytes()).decode()

        return {"video_base64": result_b64}


runpod.serverless.start({"handler": handler})
