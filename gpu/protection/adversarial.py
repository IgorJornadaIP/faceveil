"""
Proteção adversarial estilo PhotoGuard / Mist.

Gera uma perturbação imperceptível (delta) na imagem de entrada que desloca
fortemente o latente produzido pelo encoder do Stable Diffusion 1.5. Modelos
que tentem aprender (LoRA / Dreambooth / textual inversion) a partir de fotos
protegidas recebem latentes ruidosos e falham em capturar o sujeito.

Pipeline:
  1. Carrega uma única vez o VAE do SD 1.5 (AutoencoderKL) em CUDA/fp16.
  2. Redimensiona a imagem para até 768px no maior lado (múltiplo de 8).
  3. PGD L-infinito com epsilon = 8/255, step = 2/255, 30 iterações,
     maximizando MSE entre o latente atacado e o latente original.
  4. Adiciona o delta e devolve em PIL na resolução original.
"""
from __future__ import annotations

import gc
import numpy as np
import torch
import torch.nn.functional as F
from diffusers import AutoencoderKL
from PIL import Image

_DEVICE = "cuda" if torch.cuda.is_available() else "cpu"
_DTYPE = torch.float16 if _DEVICE == "cuda" else torch.float32
_VAE_ID = "runwayml/stable-diffusion-v1-5"

_vae: AutoencoderKL | None = None


def _get_vae() -> AutoencoderKL:
    global _vae
    if _vae is None:
        vae = AutoencoderKL.from_pretrained(
            _VAE_ID, subfolder="vae", torch_dtype=_DTYPE
        ).to(_DEVICE)
        vae.eval()
        for p in vae.parameters():
            p.requires_grad_(False)
        _vae = vae
    return _vae


def _pil_to_tensor(pil: Image.Image) -> torch.Tensor:
    arr = np.asarray(pil.convert("RGB"), dtype=np.float32) / 255.0
    t = torch.from_numpy(arr).permute(2, 0, 1).unsqueeze(0)
    return (t * 2.0 - 1.0).to(_DEVICE, _DTYPE)


def _tensor_to_pil(t: torch.Tensor) -> Image.Image:
    t = ((t.clamp(-1, 1) + 1) / 2 * 255).round().to(torch.uint8).cpu()
    arr = t.squeeze(0).permute(1, 2, 0).numpy()
    return Image.fromarray(arr, "RGB")


def _resize_for_vae(pil: Image.Image, max_side: int = 768) -> Image.Image:
    w, h = pil.size
    scale = min(1.0, max_side / max(w, h))
    new_w = max(8, int(round(w * scale / 8)) * 8)
    new_h = max(8, int(round(h * scale / 8)) * 8)
    if (new_w, new_h) != (w, h):
        pil = pil.resize((new_w, new_h), Image.LANCZOS)
    return pil


def apply_adversarial_noise(
    pil: Image.Image,
    epsilon: float = 8.0 / 255.0,
    step_size: float = 2.0 / 255.0,
    steps: int = 30,
) -> Image.Image:
    """Ataque PGD contra o VAE do SD 1.5 — estilo PhotoGuard encoder attack."""
    vae = _get_vae()

    original_size = pil.size
    work = _resize_for_vae(pil)
    x0 = _pil_to_tensor(work)  # [-1, 1]

    # Epsilon e step em coordenadas [-1,1] (faixa total = 2).
    eps_n = epsilon * 2.0
    step_n = step_size * 2.0

    with torch.no_grad():
        target_z = vae.encode(x0).latent_dist.mean.detach()

    delta = torch.zeros_like(x0)

    for _ in range(steps):
        delta.requires_grad_(True)
        adv = (x0 + delta).clamp(-1, 1)
        z = vae.encode(adv).latent_dist.mean
        loss = F.mse_loss(z, target_z)
        grad = torch.autograd.grad(loss, delta, retain_graph=False)[0]
        with torch.no_grad():
            delta = delta + step_n * grad.sign()
            delta = delta.clamp(-eps_n, eps_n)
        delta = delta.detach()

    adv_final = (x0 + delta).clamp(-1, 1)
    out = _tensor_to_pil(adv_final)
    if out.size != original_size:
        out = out.resize(original_size, Image.LANCZOS)

    del x0, target_z, delta, adv_final
    if _DEVICE == "cuda":
        torch.cuda.empty_cache()
    gc.collect()
    return out


# Warmup: força o download do VAE no cold-start do worker (não no 1º request).
try:
    _get_vae()
except Exception as _warmup_err:  # noqa: BLE001
    print(f"[adversarial] warmup falhou: {_warmup_err}")
