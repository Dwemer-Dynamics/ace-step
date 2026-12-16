#!/bin/bash
# Start the ACE-Step API server for DwemerDistro on its GPU. ddistro_component links this file as start.sh.

set -euo pipefail

cd /home/dwemer/ace-step/
if [ -s log.txt ]; then
    cp -- log.txt log.previous.txt
fi
: > log.txt

ACESTEP_PORT=8026
if [ -r /etc/dwemerdistro_services.conf ]; then
    port="$(sed -n 's/^ACESTEP_PORT=\([0-9]\{2,5\}\)$/\1/p' /etc/dwemerdistro_services.conf | tail -n 1)"
    ACESTEP_PORT="${port:-$ACESTEP_PORT}"
fi

# ddistro_component downloads and verifies every checkpoint, so the server must never fetch models itself.
export ACESTEP_API_HOST=0.0.0.0 ACESTEP_API_PORT="$ACESTEP_PORT"
export ACESTEP_CHECKPOINTS_DIR=/home/dwemer/ace-step/checkpoints HF_HUB_OFFLINE=1
# The language model is optional for text-to-music; leave its VRAM to the game and the other voice services.
export ACESTEP_INIT_LLM=false ACESTEP_LM_BACKEND=pt
# torchcodec links NVIDIA's NPP libraries, which pip installs where the loader does not look (cu130, then cu128).
nvidia=/home/dwemer/ace-step/venv/lib/python3.11/site-packages/nvidia
export LD_LIBRARY_PATH="$nvidia/cu13/lib:$nvidia/npp/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
nohup /home/dwemer/ace-step/venv/bin/python -m acestep.api_server >>log.txt 2>&1 </dev/null &
