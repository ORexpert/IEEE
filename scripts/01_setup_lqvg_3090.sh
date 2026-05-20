#!/usr/bin/env bash
set -euo pipefail

VLM_ROOT=${1:?"Usage: bash scripts/01_setup_lqvg_3090.sh /path/to/VLM"}
PKG_ROOT=$(cd "$(dirname "$0")/.." && pwd)
LQVG_DIR="$VLM_ROOT/external_baselines/LQVG"
DIOR_RAW="$VLM_ROOT/data/raw/DIOR-RSVG"
OUT_DIR="$VLM_ROOT/runs/3090_external_lqvg_dior"
mkdir -p "$VLM_ROOT/external_baselines" "$OUT_DIR"

if [ ! -d "$LQVG_DIR/.git" ]; then
  echo "[LQVG] cloning official repo"
  git clone https://github.com/LANMNG/LQVG "$LQVG_DIR"
else
  echo "[LQVG] repo already exists: $LQVG_DIR"
fi

cd "$LQVG_DIR"
echo "[LQVG] commit: $(git rev-parse HEAD)" | tee "$OUT_DIR/commit.txt"

if [ ! -d "$DIOR_RAW" ]; then
  echo "[ERROR] DIOR raw root not found: $DIOR_RAW" >&2
  exit 1
fi

mkdir -p data/DIOR_RSVG
ln -sfn "$DIOR_RAW/JPEGImages" data/DIOR_RSVG/JPEGImages
ln -sfn "$DIOR_RAW/Annotations" data/DIOR_RSVG/Annotations
ln -sfn "$DIOR_RAW/train.txt" data/DIOR_RSVG/train.txt
ln -sfn "$DIOR_RAW/val.txt" data/DIOR_RSVG/val.txt
ln -sfn "$DIOR_RAW/test.txt" data/DIOR_RSVG/test.txt

echo "[LQVG] data symlinks:"
ls -l data/DIOR_RSVG | tee "$OUT_DIR/data_symlinks.txt"

mkdir -p checkpoints checkpoints_download
if [ ! -f checkpoints/dior_lqvg_best.pth ]; then
  echo "[LQVG] downloading checkpoint folder with gdown"
  python -m pip install -q gdown || true
  gdown --folder 'https://drive.google.com/drive/folders/1uC9TAPOwiIbHcee6hSO_3b2Mwr-zDGtg?usp=drive_link' -O checkpoints_download || true
  CKPT=$(find checkpoints_download -type f \( -name '*.pth' -o -name '*.pt' \) | head -n 1 || true)
  if [ -z "$CKPT" ]; then
    echo "[WARN] checkpoint not found after automatic download. Manually download DIOR-RSVG checkpoint and place it at:" | tee "$OUT_DIR/checkpoint_manual_download.txt"
    echo "$LQVG_DIR/checkpoints/dior_lqvg_best.pth" | tee -a "$OUT_DIR/checkpoint_manual_download.txt"
  else
    cp "$CKPT" checkpoints/dior_lqvg_best.pth
    echo "[LQVG] checkpoint copied from $CKPT"
  fi
else
  echo "[LQVG] checkpoint exists: checkpoints/dior_lqvg_best.pth"
fi

if [ -f checkpoints/dior_lqvg_best.pth ]; then
  ls -lh checkpoints/dior_lqvg_best.pth | tee "$OUT_DIR/checkpoint_size.txt"
fi

echo "[LQVG] building CUDA ops for RTX 3090 (sm_86)"
export TORCH_CUDA_ARCH_LIST="8.6"
if [ -d models/ops ]; then
  (cd models/ops && python setup.py build install) | tee "$OUT_DIR/build_ops.log"
else
  echo "[WARN] models/ops not found" | tee "$OUT_DIR/build_ops.log"
fi

echo "[LQVG] setup complete"
