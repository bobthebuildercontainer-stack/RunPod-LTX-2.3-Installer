#!/bin/bash

echo "Starting Fully Automated LTX 2.3 RunPod Setup..."

# 1. Enter permanent storage and get ComfyUI
cd /workspace
if [ ! -d "ComfyUI" ]; then
    echo "Cloning ComfyUI..."
    git clone https://github.com/comfyanonymous/ComfyUI.git
fi
cd ComfyUI

# 2. Create and activate virtual environment
python3 -m venv venv
source venv/bin/activate
pip install -U pip setuptools wheel

# 3. Install Torch (CUDA 12.1)
pip install torch==2.4.0+cu121 torchvision==0.19.0+cu121 torchaudio==2.4.0+cu121 --index-url https://download.pytorch.org/whl/cu121

# 4. Install Core Dependencies
pip uninstall -y opencv-python || true
pip install opencv-python-headless==4.12.0.88 "pillow>=11.0.0" boto3 rotary-embedding-torch deepdiff py-cpuinfo diffusers gguf piexif

# 5. Navigate to custom_nodes and clone repositories
cd custom_nodes

# (Only clone if they don't already exist to save time on reboots)
[ ! -d "ComfyUI-Manager" ] && git clone https://github.com/ltdrdata/ComfyUI-Manager.git
[ ! -d "ComfyUI-GGUF" ] && git clone https://github.com/city96/ComfyUI-GGUF
[ ! -d "rgthree-comfy" ] && git clone https://github.com/rgthree/rgthree-comfy
[ ! -d "ComfyUI-Easy-Use" ] && git clone https://github.com/yolain/ComfyUI-Easy-Use
[ ! -d "ComfyUI-KJNodes" ] && git clone https://github.com/kijai/ComfyUI-KJNodes
[ ! -d "RES4LYF" ] && git clone https://github.com/ClownsharkBatwing/RES4LYF
[ ! -d "ComfyUI-LTXVideo" ] && git clone https://github.com/Lightricks/ComfyUI-LTXVideo
[ ! -d "ComfyUI-Custom-Scripts" ] && git clone https://github.com/pythongosssss/ComfyUI-Custom-Scripts
[ ! -d "ComfyUI-VideoHelperSuite" ] && git clone https://github.com/Kosinkadink/ComfyUI-VideoHelperSuite
[ ! -d "ComfyUI-WanVideoWrapper" ] && git clone https://github.com/kijai/ComfyUI-WanVideoWrapper
[ ! -d "ComfyUI-Impact-Pack" ] && git clone https://github.com/ltdrdata/ComfyUI-Impact-Pack
[ ! -d "Comfyui_TTP_Toolset" ] && git clone https://github.com/TTPlanetPig/Comfyui_TTP_Toolset
[ ! -d "ComfyMath" ] && git clone https://github.com/evanspearman/ComfyMath

# 6. Patch Fragile Requirements
cd ..
sed -i 's@^git+https://github.com/facebookresearch/sam2.*@# sam2 disabled for CUDA/Torch stability@' custom_nodes/ComfyUI-Impact-Pack/requirements.txt || true
sed -i 's/^matrix-client==0\.4\.0/# matrix-client disabled by manual install/' custom_nodes/ComfyUI-Manager/requirements.txt || true

# 7. Install Node Dependencies
pip install -r custom_nodes/ComfyUI-Manager/requirements.txt
pip install -r custom_nodes/ComfyUI-GGUF/requirements.txt
pip install -r custom_nodes/rgthree-comfy/requirements.txt
pip install -r custom_nodes/ComfyUI-Easy-Use/requirements.txt
pip install -r custom_nodes/ComfyUI-KJNodes/requirements.txt
pip install -r custom_nodes/RES4LYF/requirements.txt
pip install -r custom_nodes/ComfyUI-LTXVideo/requirements.txt
pip install -r custom_nodes/ComfyUI-Custom-Scripts/requirements.txt
pip install -r custom_nodes/ComfyUI-VideoHelperSuite/requirements.txt
pip install -r custom_nodes/ComfyUI-WanVideoWrapper/requirements.txt
pip install -r custom_nodes/ComfyUI-Impact-Pack/requirements.txt
pip install -r custom_nodes/Comfyui_TTP_Toolset/requirements.txt
pip install -r custom_nodes/ComfyMath/requirements.txt

# 8. Reinstall RES4LYF to ensure it binds correctly
cd custom_nodes/RES4LYF
pip install --upgrade --force-reinstall -r requirements.txt
cd ../..

echo "Dependencies installed! Proceeding to Model Downloads..."

# 9. Create Model Directories
mkdir -p models/text_encoders
mkdir -p models/vae
mkdir -p models/unet
mkdir -p models/latent_upscale_models
mkdir -p models/loras

# 10. Download the LTX 2.3 Models
HF_BASE="https://huggingface.co/Aitrepreneur/FLX/resolve/main"

wget -nc -q --show-progress -O models/text_encoders/ltx-2.3_text_projection_bf16.safetensors "$HF_BASE/ltx-2.3_text_projection_bf16.safetensors"
wget -nc -q --show-progress -O models/text_encoders/gemma_3_12B_it_fp4_mixed.safetensors "$HF_BASE/gemma_3_12B_it_fp4_mixed.safetensors"
wget -nc -q --show-progress -O models/vae/LTX23_audio_vae_bf16.safetensors "$HF_BASE/LTX23_audio_vae_bf16.safetensors"
wget -nc -q --show-progress -O models/vae/LTX23_video_vae_bf16.safetensors "$HF_BASE/LTX23_video_vae_bf16.safetensors"
wget -nc -q --show-progress -O models/unet/ltx-2.3-22b-dev-Q8_0.gguf "$HF_BASE/ltx-2.3-22b-dev-Q8_0.gguf"
wget -nc -q --show-progress -O models/latent_upscale_models/ltx-2.3-spatial-upscaler-x2-1.0.safetensors "$HF_BASE/ltx-2.3-spatial-upscaler-x2-1.0.safetensors"
wget -nc -q --show-progress -O models/loras/ltx-2.3-22b-distilled-lora-384.safetensors "$HF_BASE/ltx-2.3-22b-distilled-lora-384.safetensors"
wget -nc -q --show-progress -O models/loras/ltx-2-19b-ic-lora-detailer.safetensors "$HF_BASE/ltx-2-19b-ic-lora-detailer.safetensors"

echo "Setup Complete! Starting ComfyUI..."

# 11. Launch ComfyUI
python main.py --listen 0.0.0.0 --port 8188