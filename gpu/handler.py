import base64
import io

import runpod
from PIL import Image, ImageOps

from protection.pipeline import protect_image


def handler(event):
    job_input = event.get("input") or {}
    b64 = job_input.get("image_b64")
    if not b64:
        return {"error": "image_b64 ausente"}

    try:
        raw = base64.b64decode(b64)
        pil = Image.open(io.BytesIO(raw))
        pil = ImageOps.exif_transpose(pil).convert("RGB")
    except Exception as e:
        return {"error": f"imagem inválida: {e}"}

    protected = protect_image(pil)
    buf = io.BytesIO()
    protected.save(buf, format="PNG", optimize=True)
    out_b64 = base64.b64encode(buf.getvalue()).decode("ascii")

    # Libera explicitamente — "processamento efêmero".
    del raw, pil, protected
    buf.close()

    return {"image_b64": out_b64}


runpod.serverless.start({"handler": handler})
