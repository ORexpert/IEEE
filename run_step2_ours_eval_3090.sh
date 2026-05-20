#!/usr/bin/env bash
set -euo pipefail
VLM_ROOT=${1:?"Usage: bash run_step2_ours_eval_3090.sh /path/to/VLM"}
PKG_ROOT=$(cd "$(dirname "$0")" && pwd)

bash "$PKG_ROOT/scripts/00_check_gpu_env.sh"
bash "$PKG_ROOT/scripts/05_run_ours_dior_eval.sh" "$VLM_ROOT"
python "$PKG_ROOT/scripts/08_collect_results.py" \
  --vlm-root "$VLM_ROOT" \
  --output "$VLM_ROOT/runs/3090_ours_dior_eval/compare_ours_dior.csv"
