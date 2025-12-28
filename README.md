# ComfiUI in Docker
This project is using the official `cu128-slim/docker-compose.yml` from [ComfyUI-Docker](https://github.com/YanWenKun/ComfyUI-Docker/blob/main/cu128-slim/docker-compose.yml).

## Prerequisites

- You want to run **`cu128-slim`** (recommended tag).
- You already have **Docker** and **nvidia‑container‑toolkit** working
- You already have **git** installed
---

## 1. Clone the repository

Choose where you want all your ComfyUI stuff (compose file, mounted folders) to live, e.g.:

```bash
git clone https://github.com/feifel/comfyui-docker.git
cd ~/comfyui-docker
```

You’ll do all remaining steps from inside `~/comfyui-docker`.

---

## 2. The `docker-compose.yml`

The file docker-compose.yml is a copy of the official `cu128-slim/docker-compose.yml`, but it uses Dockerfile.enhanced instead of the default Dockerfile, to install bitsandbytes that is used for VibeVoice TTS.

Here is the link to the original [cu128-slim/docker-compose.yml](https://github.com/YanWenKun/ComfyUI-Docker/blob/main/cu128-slim/docker-compose.yml)


You can also find 2 additional docker-compose files:
1. `docker-compose-gpu.yml`: This is the same as docker-compose.yml and uses the GPU for hardware acceleration.
2. `docker-compose-cpu.yml`: This file can be use to run it on CPU only, this will be much slower, but depending on your System it can allow you to run much larger models. E.g. I have 128 GByte of RAM but only 16 GByte of VRAM, so to run models that do not fit in my VRAM I can use this file, to run it on the CPU.
---

### 3. Create the directories that the compose file expects

Still in `~/comfyui-docker`:

```bash
mkdir -p \
  storage \
  storage-models/models \
  storage-models/hf-hub \
  storage-models/torch-hub \
  storage-user/input \
  storage-user/output \
  storage-user/workflows
```

These will hold:

- configs / user data: `storage`
- models & caches: `storage-models/...`
- inputs/outputs/workflows: `storage-user/...`

---

### 4. (Optional) Adjust environment / CLI arguments

Open `docker-compose.yml`:

```bash
nano docker-compose.yml
```

Look for the `environment:` section for the `comfyui` service. If you want to pass CLI args like `--disable-xformers` or `--listen`, you’ll usually see something like:

```yaml
    environment:
      - CLI_ARGS=
```

You can set, for example:

```yaml
    environment:
      - CLI_ARGS=--listen 0.0.0.0 --disable-xformers
```

If you don’t know what you need yet, you can leave `CLI_ARGS` empty and adjust later.

Save and exit.

---

### 5. Start ComfyUI with Docker Compose

From inside `~/comfyui-docker`:

```bash
docker compose build
docker compose up -d
```

- `pull` downloads `yanwk/comfyui-boot:cu128-slim` the first time.
- `up -d` starts the container in the background.

To check that it’s running:

```bash
docker compose ps
```

You should see a `comfyui` service with state `running`.

To view logs (optional):

```bash
docker compose logs -f comfyui
```

Hit `Ctrl+C` to stop watching logs.

---

### 6. Access the ComfyUI web interface

Open your browser on the same machine and go to:

```text
http://localhost:8188
```

If you left the default port mapping (`8188:8188` in the compose file), that’s it.
You should see the ComfyUI node graph interface.

If the page doesn’t load:

- Make sure the container is still running: `docker compose ps`
- Check logs: `docker compose logs -f comfyui` for errors.

---

### 7. Daily usage: simple commands

From now on, whenever you want to use ComfyUI:

1. Open a terminal.
2. `cd ~/comfyui-docker`
3. Start (if not already running):
   ```bash
   docker compose up -d
   ```
4. Open `http://localhost:8188` in your browser.
5. If you need an interactive shell in the container:
    ```
    docker compose exec comfyui bash
    ```
6. When you’re done:
    ```bash
    docker compose down
    ```

This stops and removes the container but **keeps all your data** in the `data` directory.

---

### 8. Updating ComfyUI / image later

To update to the latest `cu128-slim` image and restart:

```bash
cd ~/comfyui-docker
docker compose pull
docker compose up -d
```

Your models, outputs, and workflows remain because they’re on the host via volumes.

---

### 9. Where to put your models?

The compose file mounts:

```yaml
- ./data/ComfyUI/models:/root/ComfyUI/models
```

So on **your host**, you put models into:

```bash
~/comfyui-docker/data/ComfyUI/models
```

Inside that folder you can mirror the usual ComfyUI structure, for example:

- `checkpoints` (SD1.5 / SDXL / Flux, etc.)
- `loras`
- `vae`
- etc.

Anything you drop there appears in `/root/ComfyUI/models` inside the container.

---

### 10. Optional: small quality‑of‑life tweaks

- Create a tiny helper script `~/bin/comfyui-up`:

  ```bash
  #!/bin/bash
  cd ~/comfyui-docker && docker compose up -d
  ```

  Make it executable:

  ```bash
  chmod +x ~/bin/comfyui-up
  ```

  Then you can just run `comfyui-up` from anywhere.

- Similarly, a `comfyui-down` script:

  ```bash
  #!/bin/bash
  cd ~/comfyui-docker && docker compose down
  ```

## 3. Using ComfyUI
### Image Creation
- Introduction video: https://youtu.be/g74Cq9Ip2ik?si=J_fsOnVY82ZtJdxv&t=223
- Find models: https://civitai.com
- Model rankings: https://imgsys.org/
- For Image Creation I started with: https://civitai.com/models/194768/jib-mix-realistic-xl
  - Download the workflow: https://pastebin.com/q2dfZ8d6
  - Manager -> Install Missing Custom Nodes
  - Download the checkpoint (*.safetensor) to the folder storage-models/models/checkpoints/:
    https://civitai.com/api/download/models/895084?type=Model&format=SafeTensor&size=pruned&fp=fp16
### VibeVoice
For Voice Cloning I started with: https://www.youtube.com/watch?v=cizQ70wYZyw
- The instructions are also here: https://github.com/Enemyx-net/VibeVoice-ComfyUI
- For my RTX4070TI with 16GB VRAM I choose: https://huggingface.co/FabioSarracino/VibeVoice-Large-Q8
- To install it I had to install git lfs: sudo apt install git-lfs
- And then: git clone https://huggingface.co/FabioSarracino/VibeVoice-Large-Q8 ~/Projects/comfyui-docker/storage/ComfyUI/models/vibevoice
- to generate audio for the kani-tts training, use the segements.txt or 5segments.txt for testing with the female-de-01.wav file
- The audio generated with TTS should have more than 500ms silence between the segments, so that we can process it with the kani-tts-training-docker
