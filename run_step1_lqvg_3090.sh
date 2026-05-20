#!/usr/bin/env bash
set -euo pipefail
VLM_ROOT=${1:?"Usage: bash run_step1_lqvg_3090.sh /path/to/VLM"}
PKG_ROOT=$(cd "$(dirname "$0")" && pwd)

bash "$PKG_ROOT/scripts/00_check_gpu_env.sh"
bash "$PKG_ROOT/scripts/01_setup_lqvg_3090.sh" "$VLM_ROOT"
python "$PKG_ROOT/scripts/03_check_dior_split.py" \
  --official-test "$VLM_ROOT/data/raw/DIOR-RSVG/test.txt" \
  --our-jsonl "$VLM_ROOT/data/rs_grounding/native/test_dior_rsvg.jsonl" \
  --output "$VLM_ROOT/runs/3090_external_lqvg_dior/split_check.md"
bash "$PKG_ROOT/scripts/02_run_lqvg_dior_official.sh" "$VLM_ROOT"

PRED="$VLM_ROOT/runs/3090_external_lqvg_dior/our_split_predictions.jsonl"
if [ -f "$PRED" ]; then
  python "$PKG_ROOT/scripts/04_eval_lqvg_with_our_bins.py" \
    --predictions "$PRED" \
    --jsonl "$VLM_ROOT/data/rs_grounding/native/test_dior_rsvg.jsonl" \
    --output-csv "$VLM_ROOT/runs/3090_external_lqvg_dior/our_split_result.csv" \
    --output-json "$VLM_ROOT/runs/3090_external_lqvg_dior/our_split_metrics.json"
else
  echo "[WARN] no prediction JSONL found at $PRED; size-bin metrics skipped"
fi
