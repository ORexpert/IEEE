#!/usr/bin/env python3
import argparse, json, csv
from pathlib import Path

def read_metric(path):
    p=Path(path)
    if not p.exists(): return {}
    try:
        return json.loads(p.read_text(encoding='utf-8'))
    except Exception:
        return {}

def flat_get(d, keys):
    for k in keys:
        if k in d: return d[k]
    return ''

def main():
    ap=argparse.ArgumentParser()
    ap.add_argument('--vlm-root', required=True)
    ap.add_argument('--output', required=True)
    args=ap.parse_args()
    root=Path(args.vlm_root)
    rows=[]
    candidates={
        'ours_baseline_dior': root/'runs/3090_ours_dior_eval/baseline_global/metrics.json',
        'ours_fglf_dior': root/'runs/3090_ours_dior_eval/fglf_sara/metrics.json',
        'ours_dior_only_g1024': root/'runs/3090_lora_dior_only_g1024/test_eval/metrics.json',
        'lqvg_bins': root/'runs/3090_external_lqvg_dior/our_split_metrics.json',
    }
    for name,p in candidates.items():
        d=read_metric(p)
        row={'method':name,'path':str(p)}
        # support either flat metrics or grouped rows
        for key,label in [('overall/pr@0.5','overall_pr50'),('overall/miou','miou'),('small/pr@0.5','small_pr50'),('large/pr@0.5','large_pr50')]:
            row[label]=flat_get(d,[key,key.replace('/','_')])
        rows.append(row)
    out=Path(args.output); out.parent.mkdir(parents=True, exist_ok=True)
    with out.open('w',newline='',encoding='utf-8') as f:
        w=csv.DictWriter(f, fieldnames=['method','overall_pr50','small_pr50','large_pr50','miou','path'])
        w.writeheader(); w.writerows(rows)
    print('[DONE]', out)

if __name__=='__main__': main()
