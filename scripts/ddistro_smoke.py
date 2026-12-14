"""Smoke test for ddistro_component: the bridge's imports load, and GPU variants can run on CUDA.

It does not load the model, which bridge_api.py downloads from Hugging Face when the service starts.
"""

import os
import sys

import fastapi  # noqa: F401
import torch
import uvicorn  # noqa: F401

from pocket_tts import TTSModel  # noqa: F401

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
import voice_management  # noqa: F401,E402

if os.environ.get("DDISTRO_COMPONENT_VARIANT", "cpu") != "cpu":
    if not torch.cuda.is_available():
        raise SystemExit("PyTorch cannot use the GPU.")
    print(
        f"CUDA works: {(torch.ones(4, device='cuda') * 2).sum().item():.0f} on {torch.cuda.get_device_name(0)}"
    )
print(f"Pocket-TTS imports load (torch {torch.__version__}).")
