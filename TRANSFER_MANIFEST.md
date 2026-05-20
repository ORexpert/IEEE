# Transfer Manifest for RTX 3090 x2 DIOR-RSVG Runs

Copy this folder to the 3090 Linux server. The following external assets must exist on the server or be downloaded there.

## Required Existing VLM Project Files

```text
VLM/train.py
VLM/evaluate.py
VLM/evaluate_local_first_sara.py      # if available
VLM/evaluate_decoupled_sara.py        # if available
VLM/configs/
VLM/tinyground_rs/
```

## Required Data

```text
VLM/data/raw/DIOR-RSVG/JPEGImages/
VLM/data/raw/DIOR-RSVG/Annotations/
VLM/data/raw/DIOR-RSVG/train.txt
VLM/data/raw/DIOR-RSVG/val.txt
VLM/data/raw/DIOR-RSVG/test.txt

VLM/data/rs_grounding/native/train_native.jsonl
VLM/data/rs_grounding/native/val_native.jsonl
VLM/data/rs_grounding/native/test_dior_rsvg.jsonl
```

## Required Our Checkpoints

```text
VLM/runs/lora_native_baseline_full_g800/checkpoint_best.pt
VLM/runs/local_native_gtcrop_small_quick/checkpoint_best.pt
VLM/runs/shared_sara_native_diagnostic_1ep/checkpoint_best.pt   # optional
```

## Downloaded by Scripts

```text
VLM/external_baselines/LQVG/
VLM/external_baselines/LQVG/checkpoints/dior_lqvg_best.pth
```

## Not Included in Git

Do not commit:

```text
data/
runs/
external_baselines/
*.pth
*.pt
wandb/
```
