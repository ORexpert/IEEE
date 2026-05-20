#!/usr/bin/env python3
import argparse, json
from pathlib import Path

def keep(d):
    ds=str(d.get('dataset','')).lower()
    return 'dior' in ds

def filt(src, dst):
    src=Path(src); dst=Path(dst); dst.parent.mkdir(parents=True, exist_ok=True)
    n=m=0
    with src.open('r',encoding='utf-8') as f, dst.open('w',encoding='utf-8') as o:
        for line in f:
            if not line.strip(): continue
            n+=1; d=json.loads(line)
            if keep(d):
                m+=1; o.write(json.dumps(d, ensure_ascii=False)+'\n')
    print(f'{src} -> {dst}: kept {m}/{n}')
    return m

def main():
    ap=argparse.ArgumentParser()
    ap.add_argument('--native-root', default='data/rs_grounding/native')
    ap.add_argument('--out-root', default='data/rs_grounding/dior_only')
    args=ap.parse_args()
    nr=Path(args.native_root); out=Path(args.out_root)
    pairs=[('train_native.jsonl','train_dior.jsonl'),('val_native.jsonl','val_dior.jsonl'),('test_dior_rsvg.jsonl','test_dior.jsonl')]
    for a,b in pairs:
        filt(nr/a, out/b)

if __name__=='__main__': main()
