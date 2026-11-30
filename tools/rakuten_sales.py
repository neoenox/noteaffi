#!/usr/bin/env python3
"""楽天アフィリエイトの注文明細 CSV を計測ID別・系統別に集計する。

楽天のレポートから落とした CSV を入力にする（列名は画面によって違うので引数で指定する）。
計測IDは `data/measurement_ids.md` の割り当て表と突き合わせて系統にまとめる。

使い方:
  python3 tools/rakuten_sales.py sales.csv
  python3 tools/rakuten_sales.py sales.csv --id-col 計測ID --amount-col 成果報酬 --date-col 注文日
  python3 tools/rakuten_sales.py sales.csv --detail   # 明細も出す

終了コード: 0 集計できた / 2 入力不備
"""
import argparse
import csv
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
MEASURE = ROOT / 'data' / 'measurement_ids.md'
KEY_RE = re.compile(r'`(n[0-9a-f]{12})`')
CELL_RE = re.compile(r'[|｜]')


def id_to_system(path: Path = MEASURE) -> dict[str, str]:
    """計測ID -> 系統名。割り当て表の2列目が計測ID、1列目が系統。"""
    out: dict[str, str] = {}
    if not path.exists():
        return out
    for line in path.read_text(encoding='utf-8').splitlines():
        if not CELL_RE.search(line):
            continue
        cells = [c.strip() for c in line.strip().strip('|').split('|')]
        if len(cells) < 2:
            continue
        ident = cells[1].strip('`')
        if ident and not ident.startswith('-'):
            out.setdefault(ident, cells[0])
    return out


def money(s: str) -> float:
    return float(re.sub(r'[^0-9.\-]', '', s) or 0)


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument('csv_path')
    ap.add_argument('--id-col', default='計測ID')
    ap.add_argument('--amount-col', default='成果報酬')
    ap.add_argument('--date-col', default='注文日')
    ap.add_argument('--measure', default=str(MEASURE))
    ap.add_argument('--detail', action='store_true')
    ns = ap.parse_args()

    p = Path(ns.csv_path)
    if not p.exists():
        print(f'CSV が無い: {p}', file=sys.stderr)
        return 2

    with p.open(encoding='utf-8-sig', newline='') as f:
        rows = list(csv.DictReader(f))
    if not rows:
        print('CSV に行が無い', file=sys.stderr)
        return 2
    missing = [c for c in (ns.id_col, ns.amount_col) if c not in rows[0]]
    if missing:
        print(f'列が無い: {", ".join(missing)}　実際の列: {", ".join(rows[0])}', file=sys.stderr)
        return 2

    systems = id_to_system(Path(ns.measure))
    by_id: dict[str, list[float]] = {}
    for r in rows:
        ident = (r.get(ns.id_col) or '').strip().strip('`') or '(IDなし)'
        by_id.setdefault(ident, []).append(money(r.get(ns.amount_col) or '0'))

    by_sys: dict[str, list[float]] = {}
    for ident, amounts in by_id.items():
        by_sys.setdefault(systems.get(ident, '（表に無いID）'), []).extend(amounts)

    print(f'明細 {len(rows)} 行 / 計測ID {len(by_id)} 種')
    print()
    print('| 系統 | 計測ID | 注文 | 売上 |')
    print('|---|---|---:|---:|')
    for sysname, amounts in sorted(by_sys.items(), key=lambda kv: -sum(kv[1])):
        ids = ', '.join(sorted(i for i in by_id if systems.get(i, '（表に無いID）') == sysname))
        print(f'| {sysname} | {ids} | {len(amounts)} | {sum(amounts):,.0f} |')
    print()
    unknown = [i for i in by_id if i not in systems and i != '(IDなし)']
    if unknown:
        print(f'割り当て表に無い計測ID: {", ".join(unknown)}（data/measurement_ids.md を確認）')
    if ns.detail:
        print()
        print('| 計測ID | 注文 | 売上 |')
        print('|---|---:|---:|')
        for ident, amounts in sorted(by_id.items(), key=lambda kv: -sum(kv[1])):
            print(f'| {ident} | {len(amounts)} | {sum(amounts):,.0f} |')
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
