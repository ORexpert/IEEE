# 3090 Settings

## LQVG Official-like Reproduction

Recommended:

```text
OS: Ubuntu 20.04/22.04
GPU: RTX 3090 x1 or x2
Python: 3.7
PyTorch: 1.8.1 + cu111
CUDA toolkit: 11.1
TORCH_CUDA_ARCH_LIST: 8.6
```

LQVG DIOR checkpoint details previously observed:

```text
checkpoint epoch: 68
backbone: resnet50
num_queries: 10
with_box_refine: True
binary: True
```

Official evaluation only needs one 3090. Two GPUs are useful if you later train.

## Our Controlled Model Evaluation

Recommended:

```text
Python: 3.10 or project default
PyTorch: current project-compatible CUDA build
Global resolution: 800 for existing checkpoint evaluation
Batch size eval: 4 if fits, otherwise 1 or 2
```

## Our DIOR-only Higher-Resolution Trial

Recommended first trial:

```text
Dataset: DIOR-RSVG only
Resolution: 1024
Epochs: 5
Batch size: 2
Grad accumulation: 4
LR: 1e-4
LoRA rank: 16
LoRA alpha: 32
LoRA dropout: 0.05
```

For local adapter:

```text
Target bin: small
Crop scale: 5.0
Minimum crop size: 256
Crop jitter: 0.2
Epochs: 2
LR: 5e-5
```
