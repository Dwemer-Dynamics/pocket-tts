#!/bin/bash
# Regenerate the hashed uv lock files that ddistro_component installs from, one per PyTorch channel.
# They hold the package's dependencies; ddistro_component installs the package itself. --no-sources
# ignores pyproject's CPU-only torch index, so --torch-backend picks each channel's wheels.
# Usage: scripts/lock.sh [path/to/uv]   (uv 0.13.15, the version DwemerDistro Core pins)
set -euo pipefail

cd "$(dirname "$0")/.."
uv="${1:-uv}"
common=(--quiet --python-version 3.11 --python-platform x86_64-manylinux_2_28 --generate-hashes --no-header --no-annotate --no-sources)
for channel in cu130 cpu; do
    "$uv" pip compile "${common[@]}" --torch-backend "$channel" pyproject.toml -o "locks/$channel.txt"
done
"$uv" pip compile "${common[@]}" --torch-backend cu128 --constraints locks/cu128-constraints.txt pyproject.toml -o locks/cu128.txt
