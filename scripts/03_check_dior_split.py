#!/usr/bin/env python3
import argparse, json, re
from pathlib import Path

def read_official_ids(path: Path):
    ids=[]
    for line in path.read_text(encoding='utf-8', errors='ignore').splitlines():
        line=line.strip()
        if not line:
            continue
        # accept plain int, filename, or text containing an index
        m=re.search(r'(\d+)', line)
        if m:
            ids.append(int(m.group(1)))
        else:
            ids.append(line)
    return ids

def get_source_id(d):
    for k in ['source_index','source_id','index','id','sample_id']:
        if k in d:
            v=d[k]
            if isinstance(v,int): return v
            m=re.search(r'(\d+)', str(v))
            if m: return int(m.group(1))
            return str(v)
    # fallback from image path
    for k in ['image','image_path','file_name','path']:
        if k in d:
            m=re.search(r'(\d+)', str(d[k]))
            if m: return int(m.group(1))
    return None

def read_jsonl_ids(path: Path):
    ids=[]; bad=0
    for line in path.open('r', encoding='utf-8'):
        if not line.strip(): continue
        d=json.loads(line)
        sid=get_source_id(d)
        if sid is None:
            bad += 1
        ids.append(sid)
    return ids,bad

def main():
    ap=argparse.ArgumentParser()
    ap.add_argument('--official-test', required=True)
    ap.add_argument('--our-jsonl', required=True)
    ap.add_argument('--output', required=True)
    args=ap.parse_args()
    official=read_official_ids(Path(args.official_test))
    ours,bad=read_jsonl_ids(Path(args.our_jsonl))
    so=set(official); sj=set(ours)
    ordered = len(official)==len(ours) and all(a==b for a,b in zip(official,ours))
    out=[]
    out.append('# DIOR-RSVG Split Check')
    out.append('')
    out.append(f'- Official split file: `{args.official_test}`')
    out.append(f'- Our JSONL split: `{args.our_jsonl}`')
    out.append(f'- Official test count: {len(official)}')
    out.append(f'- Our JSONL test count: {len(ours)}')
    out.append(f'- JSONL missing source id count: {bad}')
    out.append(f'- Unique overlap: {len(so & sj)}')
    out.append(f'- Official minus ours: {len(so - sj)}')
    out.append(f'- Ours minus official: {len(sj - so)}')
    out.append(f'- Ordered source-index match: {ordered}')
    out.append(f'- First official IDs: {official[:10]}')
    out.append(f'- First our IDs: {ours[:10]}')
    out.append('')
    if ordered:
        out.append('Conclusion: official DIOR_RSVG/test.txt and our JSONL are source-index identical and ordered.')
    elif len(so & sj)==len(so)==len(sj):
        out.append('Conclusion: same set of IDs but ordering differs.')
    else:
        out.append('Conclusion: split differs; avoid direct apples-to-apples comparison.')
    Path(args.output).parent.mkdir(parents=True, exist_ok=True)
    Path(args.output).write_text('\n'.join(out), encoding='utf-8')
    print('\n'.join(out))

if __name__=='__main__':
    main()
