#!/usr/bin/env bash
# This is intentionally not a one-click script because LQVG and our project require different conda environments.
# Run manually:
#   conda activate lqvg_py37_cu111
#   bash run_step1_lqvg_3090.sh /workspace/VLM
#   conda activate vlm_ours_3090
#   bash run_step2_ours_eval_3090.sh /workspace/VLM
#   bash run_step3_ours_dior_train_3090.sh /workspace/VLM
