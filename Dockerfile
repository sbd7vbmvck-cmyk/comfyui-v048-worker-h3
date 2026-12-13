FROM runpod/worker-comfyui:5.10.0-base

# Override at build time if you want a specific tag, e.g. --build-arg COMFYUI_TAG=v0.48.2
ARG COMFYUI_TAG=v0.48.2

WORKDIR /comfyui

# 1. Update ComfyUI to the requested release tag and install core requirements
RUN git fetch --all --tags \
    && git checkout "${COMFYUI_TAG}" \
    && pip install --no-cache-dir -r requirements.txt

# 3. Bake weights from separate Hugging Face repos into ComfyUI model folders
RUN mkdir -p models/diffusion_models models/loras models/text_encoders models/vae \
    && wget -q -O models/diffusion_models/minimax_h3_fl2va_pruned_int8_convrot.safetensors \
        "https://huggingface.co/Comfy-Org/MiniMax-H3/resolve/main/diffusion_models/minimax_h3_fl2va_pruned_int8_convrot.safetensors" \
    && wget -q -O models/loras/minimax_h3_fl2v_turbo_silver_dareties_comfy_full_v3.1_frobenius.safetensors \
        "https://huggingface.co/silveroxides/MiniMax-H3_tests/resolve/main/silver_official_releases/minimax_h3_fl2v_turbo_silver_dareties_comfy_full_v3.1_frobenius.safetensors" \
    && wget -q -O models/loras/s3_raw_lora.safetensors \
        "https://huggingface.co/SulphurAI/Sulphur-3/resolve/main/s3_raw_lora.safetensors" \
    && wget -q -O models/text_encoders/qwen3vl_32b_minimax_h3_int8_convrot.safetensors \
        "https://huggingface.co/Comfy-Org/MiniMax-H3/resolve/main/text_encoders/qwen3vl_32b_minimax_h3_int8_convrot.safetensors" \
    && wget -q -O models/vae/minimax_h3_audio_vae_fp32.safetensors \
        "https://huggingface.co/Comfy-Org/MiniMax-H3/resolve/main/vae/minimax_h3_audio_vae_fp32.safetensors" \
    && wget -q -O models/vae/minimax_h3_video_vae_int8_convrot.safetensors \
        "https://huggingface.co/Comfy-Org/MiniMax-H3/resolve/main/vae/minimax_h3_video_vae_int8_convrot.safetensors"

# 2. Install ComfyUI-UtilsCollection custom node (before baking weights)
RUN git clone --depth 1 https://github.com/silveroxides/ComfyUI-UtilsCollection custom_nodes/ComfyUI-UtilsCollection \
    && pip install --no-cache-dir -r custom_nodes/ComfyUI-UtilsCollection/requirements.txt \
    && pip install matplotlib \
    && pip install --no-cache-dir kornia

