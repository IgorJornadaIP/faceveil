from PIL import Image

from .watermark import embed_dct_watermark
from .adversarial import apply_adversarial_noise


def protect_image(pil: Image.Image) -> Image.Image:
    """Pipeline completo: marca d'água invisível (DCT) + ruído adversarial."""
    img = embed_dct_watermark(pil)
    img = apply_adversarial_noise(img)
    return img
