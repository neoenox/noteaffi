#!/usr/bin/env python3
"""新規記事の作業ファイルを雛形から作る（標準手順の1〜4を抜けなく始めるため）。

作るもの（既にあれば触らない）:
  data/products_<topic>.md   確定データの置き場（空欄。推測で埋めない）
  draft/<topic>_article.md   本文の下書きの骨格（8項目の見出し）
  data/<topic>_status.md     作業記録（固定の見出し。計測IDを最初に書く）

使い方:
  python3 tools/new_article.py camera --system cam
  python3 tools/new_article.py camera --system mic --force   # 既存も上書き

注意: 計測IDは `data/measurement_ids.md` の系統名（1列目）か、その行のIDを渡す。
表に無いIDは警告する（先に表へ足す）。

終了コード: 0 作成した / 1 既存ファイルあり（--force で上書き） / 2 引数エラー
"""
import argparse
import os
import re
import sys
from pathlib import Path

ROOT = Path(os.environ.get('NOTEAFFI_ROOT') or Path(__file__).resolve().parents[1])
MEASURE = ROOT / 'data' / 'measurement_ids.md'

HEADINGS = ['想定読者', '結論', '比較表', '商品ごとの詳細', 'よくある質問', 'まとめ', '情報源', '関連リンク']

# 作業記録（data/<topic>_status.md）の見出し。既存10本は作成時の様式のまま書き換えず、
# 新規だけこの型に揃える（TASK_POOL #3）。並びは既存10本で共通していた順（確定データ→除外項目→
# リンク/画像→公開→履歴）。
STATUS_HEADINGS = [
    ('確定データと出典', '確認日（YYYY年M月D日時点の楽天市場）と出典URL、採用しなかった判断を書く。'
                          '価格・shopId・itemId・me_id の正本は確定データのファイル'),
    ('除外した未確認項目', '確認できず記事に含めなかった項目を理由つきで残す（推測で埋めない）'),
    ('リンク・画像の状況', 'テキストリンク・画像つきリンク・製品画像を、取得済みなら保存先のファイル名つきで書く'),
    ('公開と検証', '公開キー・公開URL・公開ページの検証結果（HTTP、（PR）件数、figure 数など）を書く'),
    ('更新履歴', '作業した日ごとに1行追記する（1行1件。日付は JST）'),
]


def status_body(topic: str, ident: str, system: str) -> str:
    head = (
        f'# {topic} の作業記録\n\n'
        '- 記事名: \n'
        f'- 計測ID: `{ident}`（{system or "系統未確認"}）\n'
        f'- 原稿: `draft/{topic}_article.md`\n'
        f'- 確定データ: `data/products_{topic}.md`\n'
        '- 状態: 未着手\n'
        '- 公開キー: \n'
        '- 公開URL: \n'
        '- 備考: \n'
    )
    return head + ''.join(f'\n## {h}\n\n{t}\n' for h, t in STATUS_HEADINGS)


def known_ids(path: Path | None = None) -> tuple[dict[str, str], dict[str, str]]:
    """(計測ID -> 系統名, 系統名 -> 計測ID) を返す。"""
    by_ident: dict[str, str] = {}
    by_system: dict[str, str] = {}
    path = path or MEASURE
    if not path.exists():
        return by_ident, by_system
    for line in path.read_text(encoding='utf-8').splitlines():
        if '|' not in line:
            continue
        cells = [c.strip() for c in line.strip().strip('|').split('|')]
        if len(cells) < 2:
            continue
        ident = cells[1].strip('`')
        if ident and not ident.startswith('-'):
            by_ident[ident] = cells[0]
            by_system.setdefault(cells[0], ident)
    return by_ident, by_system


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument('topic')
    ap.add_argument('--system', required=True, help='系統名または計測ID')
    ap.add_argument('--force', action='store_true')
    ns = ap.parse_args()

    if not re.fullmatch(r'[a-z0-9_]+', ns.topic):
        print('topic は半角英小文字・数字・_ だけ', file=sys.stderr)
        return 2

    by_ident, by_system = known_ids(MEASURE)
    if ns.system in by_ident:
        ident, system = ns.system, by_ident[ns.system]
    elif ns.system in by_system:
        ident, system = by_system[ns.system], ns.system
    else:
        ident, system = ns.system, ''
        print(f'注意: `{ns.system}` は data/measurement_ids.md に無い。先に系統行を足すこと', file=sys.stderr)

    files = {
        ROOT / 'data' / f'products_{ns.topic}.md': (
            f'# {ns.topic} の確定データ\n\n'
            '価格・確認日・shopId・itemId・me_id を書く。**推測で埋めない**。\n\n'
            '| 商品 | 価格 | 確認日 | shopId | itemId | me_id |\n|---|---:|---|---|---|---|\n'
        ),
        ROOT / 'draft' / f'{ns.topic}_article.md': (
            f'# {ns.topic} の記事（下書き）\n\n'
            f'計測ID: `{ident}`（{system or "系統未確認"}）\n\n'
            + '\n'.join(f'## {h}\n' for h in HEADINGS)
        ),
        ROOT / 'data' / f'{ns.topic}_status.md': status_body(ns.topic, ident, system),
    }

    existing = [p for p in files if p.exists()]
    if existing and not ns.force:
        for p in existing:
            print(f'既にある: {p.relative_to(ROOT)}（上書きするなら --force）')
        return 1

    for p, body in files.items():
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_text(body, encoding='utf-8')
        print(f'wrote {p.relative_to(ROOT)}')
    print(f'\n次: data/measurement_ids.md の系統行に記事キーを足す（公開後）。計測ID `{ident}` でリンクを作る。')
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
