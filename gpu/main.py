from __future__ import annotations

import io
import logging

from fastapi import FastAPI, File, HTTPException, UploadFile
from fastapi.responses import StreamingResponse
from PIL import Image

from protection.pipeline import protect_image

logging.basicConfig(level=logging.INFO)
app = FastAPI(title="FaceVeil GPU API", version="1.0.0")


@app.get("/health")
def health():
    return {"status": "ok"}


@app.post("/protect")
async def protect(image: UploadFile = File(...)) -> StreamingResponse:
    raw = await image.read()
    try:
        pil = Image.open(io.BytesIO(raw)).convert("RGB")
    except Exception as e:
        raise HTTPException(status_code=400, detail=f"Imagem inválida: {e}")

    try:
        protected = protect_image(pil)
    finally:
        del raw  # nunca persistimos o original

    buf = io.BytesIO()
    protected.save(buf, format="PNG", optimize=True)
    payload = buf.getvalue()
    buf.close()
    del protected, pil

    return StreamingResponse(
        iter([payload]),
        media_type="image/png",
        headers={"Cache-Control": "no-store"},
    )
