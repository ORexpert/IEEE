#!/usr/bin/env python3
import argparse, json, math, csv
from pathlib import Path
from collections import defaultdict

THRESHOLDS=[0.5,0.6,0.7,0.8,0.9]

def get_box(d, keys):
    for k in keys:
        if k in d and d[k] is not None:
            v=d[k]
            if isinstance(v, dict):
                # try xyxy keys
                if all(x in v for x in ['x1','y1','x2','y2']):
                    return [float(v[x]) for x in ['x1','y1','x2','y2']]
                if all(x in v for x in ['xmin','ymin','xmax','ymax']):
                    return [float(v[x]) for x in ['xmin','ymin','xmax','ymax']]
            if isinstance(v, (list,tuple)) and len(v)>=4:
                return [float(x) for x in v[:4]]
    return None

def iou(a,b):
    if a is None or b is None: return 0.0
    ax1,ay1,ax2,ay2=a; bx1,by1,bx2,by2=b
    ix1=max(ax1,bx1); iy1=max(ay1,by1); ix2=min(ax2,bx2); iy2=min(ay2,by2)
    iw=max(0.0, ix2-ix1); ih=max(0.0, iy2-iy1)
    inter=iw*ih
    aa=max(0.0, ax2-ax1)*max(0.0, ay2-ay1)
    bb=max(0.0, bx2-bx1)*max(0.0, by2-by1)
    return inter/(aa+bb-inter+1e-9)

def bin_name(gt):
    x1,y1,x2,y2=gt
    side=math.sqrt(max(0,x2-x1)*max(0,y2-y1))
    if side < 16: return 'tiny'
    if side < 32: return 'small'
    if side < 96: return 'medium'
    return 'large'

def read_jsonl(path):
    arr=[]
    for line in Path(path).open('r',encoding='utf-8'):
        if line.strip(): arr.append(json.loads(line))
    return arr

def update(stats, key, iou_val):
    s=stats[key]
    s['count']+=1; s['miou']+=iou_val
    for t in THRESHOLDS:
        s[f'pr@{t}'] += 1 if iou_val>=t else 0

def finalize(stats):
    rows=[]
    for key,s in sorted(stats.items()):
        n=s['count']
        row={'group':key,'count':n,'mIoU':s['miou']/n if n else 0}
        for t in THRESHOLDS:
            row[f'Pr@{t}']=s[f'pr@{t}']/n if n else 0
        rows.append(row)
    return rows

def main():
    ap=argparse.ArgumentParser()
    ap.add_argument('--predictions', required=True)
    ap.add_argument('--jsonl', required=True)
    ap.add_argument('--output-csv', required=True)
    ap.add_argument('--output-json', required=True)
    args=ap.parse_args()
    preds=read_jsonl(args.predictions)
    refs=read_jsonl(args.jsonl)
    if len(preds)!=len(refs):
        print(f'[WARN] predictions count {len(preds)} != jsonl count {len(refs)}; using min length')
    stats=defaultdict(lambda: defaultdict(float))
    per=[]
    for p,r in zip(preds,refs):
        gt=get_box(r, ['bbox','box','gt_box','target_bbox'])
        pred=get_box(p, ['pred_box','prediction','box','bbox','pred_bbox','output_box'])
        if gt is None:
            continue
        val=iou(pred,gt)
        b=bin_name(gt)
        ds=r.get('dataset','UNKNOWN')
        update(stats,'overall',val); update(stats,b,val); update(stats,f'dataset/{ds}/overall',val); update(stats,f'dataset/{ds}/{b}',val)
        per.append({'dataset':ds,'bin':b,'iou':val,'pred_box':pred,'gt_box':gt})
    rows=finalize(stats)
    Path(args.output_csv).parent.mkdir(parents=True, exist_ok=True)
    with Path(args.output_csv).open('w',newline='',encoding='utf-8') as f:
        field=['group','count','mIoU']+[f'Pr@{t}' for t in THRESHOLDS]
        w=csv.DictWriter(f, fieldnames=field); w.writeheader(); w.writerows(rows)
    Path(args.output_json).write_text(json.dumps({'groups':rows,'num_predictions':len(preds),'num_refs':len(refs)}, indent=2), encoding='utf-8')
    print('[DONE]', args.output_csv)

if __name__=='__main__':
    main()
