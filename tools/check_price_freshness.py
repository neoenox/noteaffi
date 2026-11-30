#!/usr/bin/env python3
"""公開記事の価格確認日が古くなっていないかを検査する。

data/bodies/*.html の「YYYY年M月D日時点」を拾い、閾値（既定14日）より古い
確認日があれば FAIL にする。再公開の判断材料として使う（このツールは本文を書き換えない）。
「2026年11月27日／28日）時点」のような閉じ括弧つきの範囲表記も読む。

使い方:
  python3 tools/check_price_freshness.py              # data/bodies/*.html, 14日
  python3 tools/check_price_freshness.py --days 7
  python3 tools/check_price_freshness.py --today 2026-11-30
  python3 tools/check_price_freshness.py FILE...

終了コード: 0 合格 / 1 古い確認日あり / 2 入力なし
"""
import argparse
import re
import sys
from datetime import date, timedelta
from pathlib import Path

DATE_RE = re.compile(r'(\d{4})年(\d{1,2})月(\d{1,2})日(?:\s*[／/]\s*(\d{1,2})日)?[）)]?時点')

DEFAULT_DAYS = 14


def parse_dates(text: str) -> list[date]:
    out: list[date] = []
    for m in DATE_RE.finditer(text):
        y, mo, d = int(m.group(1)), int(m.group(2)), int(m.group(3))
        for day in (d, int(m.group(4)) if m.group(4) else None):
            if day:
                try:
                    dt = date(y, mo, day)
                except ValueError:
                    continue
                if dt not in out:
                    out.append(dt)
    return out


def collect(args: list[str]) -> list[Path]:
    files: list[Path] = []
    for a in args:
        p = Path(a)
        if p.is_dir():
            files.extend(sorted(p.glob('*.html')))
        else:
            files.append(p)
    return files


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument('--days', type=int, default=DEFAULT_DAYS)
    ap.add_argument('--today', default=None)
    ap.add_argument('files', nargs='*')
    ns = ap.parse_args()

    today = date.fromisoformat(ns.today) if ns.today else date.today()
    cutoff = today - timedelta(days=ns.days)

    files = collect(ns.files) if ns.files else sorted(Path('data/bodies').glob('*.html'))
    if not files:
        print('チェック対象がない', file=sys.stderr)
        return 2

    total = 0
    for f in files:
        if not f.exists():
            print(f'見つからない: {f}', file=sys.stderr)
            return 2
        dates = parse_dates(f.read_text(encoding='utf-8'))
        stale = [d for d in dates if d < cutoff]
        if not dates:
            print(f'FAIL {f.name}: 価格の確認日が1つも無い')
            total += 1
            continue
        if stale:
            for d in stale:
                print(f'FAIL {f.name}: 価格確認日が古い（{d.isoformat()}、閾値 {cutoff.isoformat()}）')
            total += len(stale)
        else:
            print(f'OK   {f.name}: 最新確認日 {max(dates).isoformat()}')

    print(f'\nprice_freshness: {len(files)} files, {total} stale')
    return 1 if total else 0


if __name__ == '__main__':
    raise SystemExit(main())
