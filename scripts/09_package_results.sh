#!/usr/bin/env bash
set -euo pipefail
VLM_ROOT=${1:?"Usage: bash scripts/09_package_results.sh /path/to/VLM"}
OUT="$VLM_ROOT/runs/3090_dior_repro_results_$(date +%Y%m%d_%H%M%S).tar.gz"
cd "$VLM_ROOT"
tar -czf "$OUT" \
  runs/3090_external_lqvg_dior \
  runs/3090_ours_dior_eval \
  runs/3090_lora_dior_only_g1024 2>/dev/null || true

echo "[DONE] $OUT"
