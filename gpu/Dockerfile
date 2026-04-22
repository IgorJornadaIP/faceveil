FROM nvidia/cuda:12.1.1-cudnn8-runtime-ubuntu22.04

RUN apt-get update && apt-get install -y --no-install-recommends \
    python3 python3-pip git \
 && rm -rf /var/lib/apt/lists/*

WORKDIR /app
COPY requirements.txt .
RUN pip3 install --no-cache-dir -r requirements.txt
COPY . .

# RunPod Serverless (default):
CMD ["python3", "-u", "handler.py"]

# Modo HTTP (pod dedicado / fallback Vertex AI): troque pela linha abaixo.
# CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8080"]
