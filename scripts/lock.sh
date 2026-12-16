#!/bin/bash
# Regenerate the hashed uv lock files that DwemerDistro's ddistro_component installs from, one per PyTorch channel.
# Usage: scripts/lock.sh [path/to/uv]   (uv 0.13.15, the version DwemerDistro Core pins)
# The input is pyproject.toml's dependencies without PyTorch and nano-vllm; --torch-backend supplies PyTorch for
# each channel. Platform markers drop the Windows and macOS entries. requirements.txt's flash-attn is not used,
# because Linux has no prebuilt wheel for it; the API server runs its language model on the PyTorch backend.
set -euo pipefail

cd "$(dirname "$0")/.."
uv="${1:-uv}"
input="$(mktemp)"
trap 'rm -f "$input"' EXIT
python3 - "$input" <<'EOF'
import re, sys, tomllib
deps = tomllib.load(open("pyproject.toml", "rb"))["project"]["dependencies"]
skip = re.compile(r"^(torch|torchvision|torchaudio|nano-vllm)\s*[=<>;]")
with open(sys.argv[1], "w") as out:
    out.writelines(dep + "\n" for dep in deps if not skip.match(dep))
    # torchcodec is built against one PyTorch release; a newer one fails to load its libraries on torch 2.10.
    out.write("torch==2.10.*\ntorchvision==0.25.*\ntorchaudio==2.10.*\ntorchcodec==0.10.*\npython-dotenv\n")
EOF
mkdir -p locks
for channel in cu130 cu128; do
    # The CUDA build of torchcodec also links NVIDIA's NPP libraries, which PyTorch does not install.
    case "$channel" in
        cu130) npp='nvidia-npp==13.*' ;;
        cu128) npp='nvidia-npp-cu12==12.*' ;;
    esac
    printf '%s\n' "$npp" | "$uv" pip compile --quiet --python-version 3.11 --python-platform x86_64-manylinux_2_28 \
        --torch-backend "$channel" --generate-hashes --no-header --no-annotate "$input" - -o "locks/$channel.txt"
done
