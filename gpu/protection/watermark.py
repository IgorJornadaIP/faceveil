"""
Marca d'água invisível via DCT (Discrete Cosine Transform).

IMPLEMENTAR EM PRODUÇÃO:
 1. PIL -> numpy array (RGB).
 2. Converter para YCbCr e operar no canal Y (luminância).
 3. Quebrar em blocos 8x8 e aplicar DCT (scipy.fftpack.dct).
 4. Modificar coeficientes de média frequência com bits do payload/chave
    (ex: posições (3,4) e (4,3) — técnica de Koch & Zhao).
 5. IDCT -> reconstruir YCbCr -> voltar para RGB -> PIL.
Bibliotecas sugeridas: numpy, scipy, opencv-python.
"""
from __future__ import annotations

from PIL import Image


def embed_dct_watermark(pil: Image.Image, payload: str = "FaceVeil-IATecEX") -> Image.Image:
    # === STUB ===
    # TODO: implementar DCT + inserção de bits em coeficientes de média frequência.
    return pil
