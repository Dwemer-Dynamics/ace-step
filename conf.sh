#!/usr/bin/env bash

set -euo pipefail

clear
cat << EOF
ACE-Step music

This will configure the ACE-Step music generation service, used for bard songs.

It needs an NVIDIA GPU. It has no CPU mode.

EOF

echo "Select an option from the list:"
echo
echo "1. Enable service (GPU / CUDA)"
echo "0. Disable service"
echo

read -r -p "Select an option by picking the matching number: " selection

case "$selection" in
    0)
        echo "Disabling service. Run this again to enable it"
        rm -f /home/dwemer/ace-step/start.sh
        ;;
    1)
        ln -sf /home/dwemer/ace-step/start-gpu.sh /home/dwemer/ace-step/start.sh
        echo "[OK] ACE-Step enabled with GPU / CUDA mode"
        ;;
    *)
        echo "Invalid selection." >&2
        exit 1
        ;;
esac
