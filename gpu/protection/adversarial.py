"""
Ruído adversarial que degrada o aprendizado de IAs generativas (SD / Midjourney-like)
sem afetar visualmente a foto para humanos — estilo Glaze / PhotoGuard / Mist.

IMPLEMENTAR EM PRODUÇÃO:
 1. No cold-start do worker, carregar o VAE de um Stable Diffusion
    (diffusers.AutoencoderKL.from_pretrained) em CUDA, modo eval, fp16.
 2. Converter PIL -> tensor (B,3,H,W) normalizado em [-1, 1].
 3. Otimização PGD: maximizar distância entre z(x) e z(x+delta),
    onde z = VAE.encode(x).latent_dist.mean.
 4. Clampar delta em ||delta||_inf <= epsilon (~ 4/255).
 5. Tensor -> PIL e retornar.
Bibliotecas sugeridas: torch, diffusers, open_clip.
"""
from __future__ import annotations

from PIL import Image


def apply_adversarial_noise(pil: Image.Image, epsilon: float = 4 / 255) -> Image.Image:
    # === STUB ===
    # TODO: PGD contra VAE/encoder com budget epsilon.
    return pil
