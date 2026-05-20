#!/usr/bin/env bash
set -euo pipefail

echo "[GPU] nvidia-smi"
nvidia-smi || true

echo "[PYTHON]"
python - <<'PY'
import sys
print(sys.version)
try:
    import torch
    print('torch', torch.__version__)
    print('cuda', torch.version.cuda)
    print('cuda_available', torch.cuda.is_available())
    if torch.cuda.is_available():
        for i in range(torch.cuda.device_count()):
            print(i, torch.cuda.get_device_name(i), torch.cuda.get_device_capability(i), round(torch.cuda.get_device_properties(i).total_memory/1024**3,2),'GB')
except Exception as e:
    print('torch import failed:', repr(e))
PY
