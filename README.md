# LTX 2.3 Automated Installer for RunPod 🚀

This repository provides a fully automated, 1-click installation script to set up ComfyUI with the massive LTX 2.3 (22B) video model on RunPod.

## How to Set Up the RunPod Template

To use this script without ever touching a terminal, create a custom template in RunPod:

1. Go to **Templates** in RunPod and click **New Template**.
2. **Template Name:** `LTX 2.3 Auto-Installer` (or whatever you prefer)
3. **Container Image:** `runpod/pytorch:2.4.0-py3.11-cuda12.4.1-devel-ubuntu22.04`
4. **Container Disk:** `100 GB`
5. **Volume Disk:** `100 GB`
6. **Exposed HTTP Ports:** `8188`
7. **Environment Variables:** Add the OOM Fix:
   * Key: `EXTRA_ARGS`
   * Value: `--reserve-vram 10 --cache-none`
8. **Docker Command:** Paste the following line exactly:

```bash
bash -c "wget -qO- [https://raw.githubusercontent.com/bobthebuildercontainer-stack/RunPod-LTX-2.3-Installer/main/install_ltx.sh](https://raw.githubusercontent.com/bobthebuildercontainer-stack/RunPod-LTX-2.3-Installer/main/install_ltx.sh) | bash"
