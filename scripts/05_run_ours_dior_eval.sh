#!/usr/bin/env bash
set -euo pipefail

VLM_ROOT=${1:?"Usage: bash scripts/05_run_ours_dior_eval.sh /path/to/VLM"}
OUT_DIR="$VLM_ROOT/runs/3090_ours_dior_eval"
mkdir -p "$OUT_DIR"
cd "$VLM_ROOT"
export CUDA_VISIBLE_DEVICES=${CUDA_VISIBLE_DEVICES:-0}

TEST_JSONL="data/rs_grounding/native/test_dior_rsvg.jsonl"
DATA_ROOT="data/rs_grounding"
GLOBAL_CKPT="runs/lora_native_baseline_full_g800/checkpoint_best.pt"
LOCAL_CKPT="runs/local_native_gtcrop_small_quick/checkpoint_best.pt"
SHARED_CKPT="runs/shared_sara_native_diagnostic_1ep/checkpoint_best.pt"

if [ ! -f "$TEST_JSONL" ]; then echo "[ERROR] missing $TEST_JSONL" >&2; exit 1; fi
if [ ! -f "$GLOBAL_CKPT" ]; then echo "[ERROR] missing $GLOBAL_CKPT" >&2; exit 1; fi

echo "[OURS] evaluating LoRA baseline on DIOR"
python evaluate.py \
  --config configs/lora_native_baseline_full.yaml \
  --checkpoint "$GLOBAL_CKPT" \
  --data-root "$DATA_ROOT" \
  --jsonl "$TEST_JSONL" \
  --output-dir "$OUT_DIR/baseline_global" \
  --batch-size ${BATCH_SIZE:-4} \
  --global-only 2>&1 | tee "$OUT_DIR/baseline_global.log" || true

if [ -f "evaluate_local_first_sara.py" ] && [ -f "$LOCAL_CKPT" ]; then
  echo "[OURS] evaluating FGLF-SARA local-first on DIOR"
  python evaluate_local_first_sara.py \
    --global-checkpoint "$GLOBAL_CKPT" \
    --local-checkpoint "$LOCAL_CKPT" \
    --data-root "$DATA_ROOT" \
    --jsonl "$TEST_JSONL" \
    --output-dir "$OUT_DIR/fglf_sara" \
    --crop-scale 5.0 \
    --min-crop-size 256 \
    --batch-size ${BATCH_SIZE:-4} 2>&1 | tee "$OUT_DIR/fglf_sara.log" || true
else
  echo "[WARN] evaluate_local_first_sara.py or local checkpoint missing; skipping FGLF eval" | tee "$OUT_DIR/fglf_sara.log"
fi

if [ -f "$SHARED_CKPT" ]; then
  echo "[OURS] evaluating Shared SARA global-only on DIOR"
  python evaluate.py \
    --config configs/sara_groundingdino_globalheavy_full.yaml \
    --checkpoint "$SHARED_CKPT" \
    --data-root "$DATA_ROOT" \
    --jsonl "$TEST_JSONL" \
    --output-dir "$OUT_DIR/shared_sara_global_only" \
    --batch-size ${BATCH_SIZE:-4} \
    --global-only 2>&1 | tee "$OUT_DIR/shared_sara_global_only.log" || true
else
  echo "[WARN] shared SARA checkpoint missing; skipping shared eval" | tee "$OUT_DIR/shared_sara_global_only.log"
fi

echo "[DONE] outputs at $OUT_DIR"
