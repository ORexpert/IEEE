#!/usr/bin/env bash
set -euo pipefail
VLM_ROOT=${1:?"Usage: bash run_step3_ours_dior_train_3090.sh /path/to/VLM"}
PKG_ROOT=$(cd "$(dirname "$0")" && pwd)

bash "$PKG_ROOT/scripts/00_check_gpu_env.sh"
bash "$PKG_ROOT/scripts/07_run_ours_dior_train.sh" "$VLM_ROOT"
python "$PKG_ROOT/scripts/08_collect_results.py" \
  --vlm-root "$VLM_ROOT" \
  --output "$VLM_ROOT/runs/3090_dior_repro_compare.csv"
