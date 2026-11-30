#!/usr/bin/env python3
"""週次ファネル記録（data/funnel.md の「3. 週次サマリ」）が止まっていないかを見る。

記録の規則は data/funnel.md の「0. 記録のルール」にある（毎週月曜に先週分を追記）。
最後の行が既定14日以上前なら FAIL にする。判定は日本時間の日付で行う。

使い方:
  python3 tools/check_funnel_staleness.py              # 既定: data/funnel.md / 14日 / 今日（JST）
  python3 tools/check_funnel_staleness.py --days 21    # 閾値を変える
  python3 tools/check_funnel_staleness.py --today 2026-12-14 --file fixture.md

終了コード: 0 記録は続いている / 1 止まっている / 2 週次サマリに日付の行が無い（入力なし）
"""
import argparse
import re
import sys
from datetime import date, datetime, timedelta, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
FUNNEL = ROOT / 'data' / 'funnel.md'
DATE_RE = re.compile(r'^\|\s*(\d{4})-(\d{2})-(\d{2})\s*\|')
SUMMARY_HEADING = '## 3.'
JST = timezone(timedelta(hours=9))


def summary_dates(text: str) -> list[date]:
    """「3. 週次サマリ」の節にある日付の行だけを読む（判断ログの日付は数えない）。"""
    in_section = False
    found: list[date] = []
    for line in text.splitlines():
        if line.startswith('## '):
            in_section = line.startswith(SUMMARY_HEADING)
            continue
        if not in_section:
            continue
        m = DATE_RE.match(line)
        if m:
            found.append(date(int(m.group(1)), int(m.group(2)), int(m.group(3))))
    return found


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument('--file', default=str(FUNNEL), help='記録ファイル（既定: data/funnel.md）')
    ap.add_argument('--days', type=int, default=14, help='これ以上前なら止まっているとみなす日数')
    ap.add_argument('--today', help='基準日 YYYY-MM-DD（既定: 日本時間の今日）')
    ns = ap.parse_args()

    src = Path(ns.file)
    if not src.exists():
        print(f'FAIL 記録ファイルがない: {src}', file=sys.stderr)
        return 2
    dates = summary_dates(src.read_text(encoding='utf-8'))
    if not dates:
        print(f'FAIL 週次サマリに日付の行が1つもない: {src}（記録が始まっていない）', file=sys.stderr)
        return 2

    today = date.fromisoformat(ns.today) if ns.today else datetime.now(JST).date()
    last = max(dates)
    age = (today - last).days
    if age >= ns.days:
        print(f'FAIL 週次記録が止まっている: 最後の行が {last}（{age}日前、閾値 {ns.days}日）')
        print('     note の記事別PV と楽天の計測ID別レポートを data/funnel.md の「3. 週次サマリ」に1行足す')
        return 1

    print(f'ok   週次記録: 最後の行 {last}（{age}日前、閾値 {ns.days}日）')
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
