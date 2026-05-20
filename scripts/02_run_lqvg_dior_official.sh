#!/usr/bin/env bash
set -euo pipefail

VLM_ROOT=${1:?"Usage: bash scripts/02_run_lqvg_dior_official.sh /path/to/VLM"}
LQVG_DIR="$VLM_ROOT/external_baselines/LQVG"
OUT_DIR="$VLM_ROOT/runs/3090_external_lqvg_dior"
mkdir -p "$OUT_DIR"

if [ ! -d "$LQVG_DIR" ]; then
  echo "[ERROR] LQVG repo not found: $LQVG_DIR" >&2
  exit 1
fi
cd "$LQVG_DIR"

if [ ! -f checkpoints/dior_lqvg_best.pth ]; then
  echo "[ERROR] checkpoint missing: $LQVG_DIR/checkpoints/dior_lqvg_best.pth" >&2
  exit 1
fi

export CUDA_VISIBLE_DEVICES=${CUDA_VISIBLE_DEVICES:-0}
export TORCH_CUDA_ARCH_LIST=${TORCH_CUDA_ARCH_LIST:-8.6}

echo "[LQVG] CUDA_VISIBLE_DEVICES=$CUDA_VISIBLE_DEVICES"

HELP=$(python inference_rsvg.py --help 2>&1 || true)
SAVE_ARG=""
if echo "$HELP" | grep -q -- "--save_predictions"; then
  SAVE_ARG="--save_predictions $OUT_DIR/our_split_predictions.jsonl"
  echo "[LQVG] inference script supports --save_predictions"
else
  echo "[LQVG] inference script does NOT support --save_predictions; official metrics only unless you patch it"
fi

MAX_ARG=""
if echo "$HELP" | grep -q -- "--max_eval_samples"; then
  MAX_ARG=${MAX_EVAL_SAMPLES:+"--max_eval_samples $MAX_EVAL_SAMPLES"}
fi

CMD="python -u inference_rsvg.py --dataset_file rsvg --num_queries 10 --with_box_refine --binary --freeze_text_encoder --resume checkpoints/dior_lqvg_best.pth --backbone resnet50 --num_workers ${NUM_WORKERS:-4} $MAX_ARG $SAVE_ARG"

echo "[LQVG] command: $CMD" | tee "$OUT_DIR/official_command.txt"
set +e
$CMD 2>&1 | tee "$OUT_DIR/official_result_raw.log"
STATUS=${PIPESTATUS[0]}
set -e

echo "[LQVG] status=$STATUS" | tee "$OUT_DIR/status.txt"
if [ "$STATUS" -ne 0 ]; then
  echo "[ERROR] LQVG official eval failed. Check $OUT_DIR/official_result_raw.log" >&2
  exit "$STATUS"
fi

# Extract common metrics from logs if possible.
python - <<PY
import re, pathlib, csv
out = pathlib.Path('$OUT_DIR')
log = (out/'official_result_raw.log').read_text(errors='ignore')
keys = ['Pr@0.5','Pr@0.6','Pr@0.7','Pr@0.8','Pr@0.9','mIoU','meanIoU']
rows=[]
for k in keys:
    pat = re.compile(re.escape(k)+r'[^0-9]*([0-9.]+)', re.I)
    m = pat.search(log)
    if m:
        rows.append((k, m.group(1)))
# Try alternative patterns
for patname, pat in [('pr50', r'0\.5[^0-9]*([0-9.]+)'), ('miou', r'mean.*iou[^0-9]*([0-9.]+)')]:
    m = re.search(pat, log, re.I)
    if m:
        rows.append((patname, m.group(1)))
with (out/'official_result.csv').open('w', newline='') as f:
    w=csv.writer(f); w.writerow(['metric','value']); w.writerows(rows)
print('[DONE] wrote', out/'official_result.csv')
PY
