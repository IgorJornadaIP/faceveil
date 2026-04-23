FROM nvidia/cuda:12.1.1-cudnn8-runtime-ubuntu22.04

RUN apt-get update && apt-get install -y --no-install-recommends \
    python3 python3-pip git \
 && rm -rf /var/lib/apt/lists/*

WORKDIR /app
COPY requirements.txt .
RUN pip3 install --no-cache-dir -r requirements.txt

# Pré-download do VAE do SD 1.5 no build — evita cold-start baixando ~335MB.
ENV HF_HOME=/app/.cache/huggingface
RUN python3 -c "from diffusers import AutoencoderKL; AutoencoderKL.from_pretrained('runwayml/stable-diffusion-v1-5', subfolder='vae')"

COPY . .

# RunPod Serverless (default):
CMD ["python3", "-u", "handler.py"]

# Modo HTTP (pod dedicado / fallback Vertex AI): troque pela linha abaixo.
# CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8080"]
