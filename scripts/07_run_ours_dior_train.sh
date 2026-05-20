#!/usr/bin/env bash
set -euo pipefail

VLM_ROOT=${1:?"Usage: bash scripts/07_run_ours_dior_train.sh /path/to/VLM"}
PKG_ROOT=$(cd "$(dirname "$0")/.." && pwd)
cd "$VLM_ROOT"
export CUDA_VISIBLE_DEVICES=${CUDA_VISIBLE_DEVICES:-0,1}

python "$PKG_ROOT/scripts/06_make_dior_only_jsonl.py" \
  --native-root data/rs_grounding/native \
  --out-root data/rs_grounding/dior_only

mkdir -p configs/3090_repro
cp "$PKG_ROOT/configs/lora_dior_only_g1024_3090.yaml" configs/3090_repro/lora_dior_only_g1024_3090.yaml
cp "$PKG_ROOT/configs/local_dior_gtcrop_small_3090.yaml" configs/3090_repro/local_dior_gtcrop_small_3090.yaml

OUT_BASE="runs/3090_lora_dior_only_g1024"

echo "[TRAIN] DIOR-only LoRA baseline g1024"
if python train.py --help 2>&1 | grep -q -- "--train-jsonl"; then
  python train.py \
    --config configs/3090_repro/lora_dior_only_g1024_3090.yaml \
    --data-root data/rs_grounding \
    --train-jsonl data/rs_grounding/dior_only/train_dior.jsonl \
    --val-jsonl data/rs_grounding/dior_only/val_dior.jsonl \
    --output-dir "$OUT_BASE" \
    --batch-size ${TRAIN_BATCH_SIZE:-2} 2>&1 | tee "$OUT_BASE.train.log"
else
  python train.py \
    --config configs/3090_repro/lora_dior_only_g1024_3090.yaml \
    --output-dir "$OUT_BASE" 2>&1 | tee "$OUT_BASE.train.log"
fi

echo "[EVAL] DIOR-only trained baseline on DIOR test"
python evaluate.py \
  --config configs/3090_repro/lora_dior_only_g1024_3090.yaml \
  --checkpoint "$OUT_BASE/checkpoint_best.pt" \
  --data-root data/rs_grounding \
  --jsonl data/rs_grounding/dior_only/test_dior.jsonl \
  --output-dir "$OUT_BASE/test_eval" \
  --batch-size ${EVAL_BATCH_SIZE:-4} \
  --global-only 2>&1 | tee "$OUT_BASE.test_eval.log" || true

echo "[INFO] If your project has a local-adapter training entrypoint, run it using configs/3090_repro/local_dior_gtcrop_small_3090.yaml"
echo "[DONE] DIOR-only training wrapper finished"
