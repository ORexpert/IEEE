# RTX 3090 x2 DIOR-RSVG Reproduction Package

This package is designed to be committed to Git and copied to a Linux server with **2 x RTX 3090**. It runs a one-dataset check on **DIOR-RSVG**:

1. **Step 1:** LQVG published/SOTA-style official DIOR-RSVG reproduction.
2. **Step 2:** Our controlled Grounding-DINO-LoRA / FGLF-SARA DIOR-RSVG evaluation.
3. **Step 3:** Optional DIOR-only training for our model with a more official-like setup.

The package contains scripts/config templates only. It does **not** include datasets, model checkpoints, or external repositories.

---

## Recommended Repository Layout

Put this package inside or beside your existing VLM project:

```text
/workspace/
  VLM/                                  # your existing project root
  rsvg_3090_repro_git_package/          # this package
```

Expected files in the existing VLM project:

```text
VLM/data/rs_grounding/native/test_dior_rsvg.jsonl
VLM/data/rs_grounding/native/train_native.jsonl
VLM/data/rs_grounding/native/val_native.jsonl
VLM/data/raw/DIOR-RSVG/JPEGImages/
VLM/data/raw/DIOR-RSVG/Annotations/
VLM/data/raw/DIOR-RSVG/train.txt
VLM/data/raw/DIOR-RSVG/val.txt
VLM/data/raw/DIOR-RSVG/test.txt

VLM/runs/lora_native_baseline_full_g800/checkpoint_best.pt
VLM/runs/local_native_gtcrop_small_quick/checkpoint_best.pt
VLM/runs/shared_sara_native_diagnostic_1ep/checkpoint_best.pt
```

The DIOR-RSVG official test split and our `test_dior_rsvg.jsonl` were previously verified to have 7,500 samples with source-index overlap 7,500 and ordered source-index match True. Re-check this on the 3090 machine before interpreting results.

---

## Step 0. GPU/driver sanity check

```bash
cd /workspace/rsvg_3090_repro_git_package
bash scripts/00_check_gpu_env.sh
```

---

## Step 1. LQVG official-like reproduction on DIOR-RSVG

LQVG's official setup is old and should be isolated from the current VLM environment:

- Ubuntu Linux recommended
- Python 3.7
- PyTorch 1.8.1 + CUDA 11.1
- Compiled CUDA op: `models/ops`
- RTX 3090 compute capability: 8.6

Create the environment:

```bash
conda env create -f envs/lqvg_3090_py37_cu111.yml
conda activate lqvg_py37_cu111
```

Run setup + official DIOR test:

```bash
cd /workspace/rsvg_3090_repro_git_package
bash run_step1_lqvg_3090.sh /workspace/VLM
```

Outputs:

```text
/workspace/VLM/runs/3090_external_lqvg_dior/
```

If the CUDA operator build succeeds, this should be much closer to the official LQVG environment than the previous Windows/PyTorch-2 fallback attempt.

---

## Step 2. Our controlled DIOR-RSVG evaluation

Create/use the current VLM environment:

```bash
conda env create -f envs/ours_3090.yml
conda activate vlm_ours_3090
```

Run DIOR evaluation:

```bash
cd /workspace/rsvg_3090_repro_git_package
bash run_step2_ours_eval_3090.sh /workspace/VLM
```

Outputs:

```text
/workspace/VLM/runs/3090_ours_dior_eval/
```

This evaluates:

- LoRA global baseline on DIOR-RSVG test
- Frozen-Global Local-First SARA on DIOR-RSVG test
- Shared SARA/global-only if the relevant scripts/checkpoints exist

---

## Step 3. Optional DIOR-only training for our model

Purpose: check whether our controlled model improves under DIOR-only, higher-resolution, longer training.

Recommended first setting for RTX 3090 x2 / 24GB:

```text
Dataset: DIOR-RSVG only
Resolution: 1024
Epochs: 5
Batch size: 2
Gradient accumulation: 4
LR: 1e-4
LoRA rank: 16
LoRA alpha: 32
LoRA dropout: 0.05
```

Run:

```bash
cd /workspace/rsvg_3090_repro_git_package
conda activate vlm_ours_3090
bash run_step3_ours_dior_train_3090.sh /workspace/VLM
```

Outputs:

```text
/workspace/VLM/data/rs_grounding/dior_only/
/workspace/VLM/runs/3090_lora_dior_only_g1024/
/workspace/VLM/runs/3090_local_dior_gtcrop_small/
```

Note: wrapper commands may need minor adjustment if your `train.py` or local-adapter training CLI differs from the current project scripts.

---

## Interpretation Rules

- If LQVG reproduces close to the published result, report specialist RSVG models as much stronger in absolute official DIOR-RSVG accuracy.
- Do **not** claim our method beats SOTA. Our claim remains controlled PEFT small-object improvement over matched LoRA/Shared-SARA baselines.
- If our DIOR-only 1024 training improves substantially, report it as a secondary official-like controlled experiment, not as the original main native benchmark.
- If LQVG still reproduces poorly, inspect whether `models/ops` was compiled and imported correctly.

