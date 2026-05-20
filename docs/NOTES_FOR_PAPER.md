# Notes for Paper Interpretation

This package is for verifying one dataset, DIOR-RSVG, under a more official-like Linux/RTX-3090 environment.

Possible outcomes:

1. **LQVG reproduces near published performance.**
   - Treat published specialist RSVG models as strong absolute references.
   - Do not claim SOTA.
   - Keep our paper framed as controlled PEFT small-object adaptation.

2. **LQVG still reproduces poorly.**
   - Inspect whether the CUDA deformable attention op compiled and was imported.
   - If fallback or patching is still required, report only as a reproduction attempt.

3. **Our DIOR-only 1024 training improves.**
   - Report as a secondary official-like controlled experiment.
   - Do not replace the native main benchmark unless all baselines are rerun under the same new protocol.

4. **Our DIOR-only training does not improve.**
   - Keep the original framing: FGLF-SARA improves small-object performance over matched controlled baselines.
