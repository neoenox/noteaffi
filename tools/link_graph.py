#!/usr/bin/env python3
"""公開記事間のリンクグラフと、商品の共有（カニバリ候補）を報告する。

入力: data/bodies/*.html と data/articles.md（台帳）。
出力: 標準出力に、孤立記事・行き止まり・同一商品を共有する記事群を出す。
本文は書き換えない。

使い方:
  python3 tools/link_graph.py
  python3 tools/link_graph.py --json   # 機械読み取り用

終了コード: 0 常に（報告ツール。失敗検査ではない）
"""
import argparse
import json
import re
from pathlib import Path

import article_registry

ROOT = Path(__file__).resolve().parents[1]
BODIES = ROOT / 'data' / 'bodies'
NOTE_URL_RE = re.compile(r'https://note\.com/[^"\s<>]+')
RELATED_RE = re.compile(r'関連[：:]\s*(.*?)(?:\n|$)', re.S)
H2_RE = re.compile(r'<h2[^>]*>(.*?)</h2>', re.S)
TAG_RE = re.compile(r'<[^>]+>')
AFFIL_RE = re.compile(r'href="(https://hb\.afl\.rakuten\.co\.jp/[^"]+)"')
PC_RE = re.compile(r'[?&]pc=([^&"]+)')


def clean(s: str) -> str:
    return ' '.join(s.replace('<', ' ').split())


def product_urls(html: str) -> set[str]:
    out: set[str] = set()
    for m in AFFIL_RE.finditer(html):
        pm = PC_RE.search(m.group(1))
        if pm:
            from urllib.parse import unquote
            out.add(unquote(pm.group(1)))
    return out


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument('--json', action='store_true')
    ns = ap.parse_args()

    arts = article_registry.rows()
    keys = {r[1]: r[0] for r in arts}
    url_to_key = {r[3]: r[1] for r in arts if r[3]}

    nodes: dict[str, set[str]] = {k: set() for k in keys}
    for title, key, api_id, url in arts:
        f = BODIES / f'{key}.html'
        if not f.exists():
            continue
        html = f.read_text(encoding='utf-8')
        # 関連リンクから note 記事URLを拾う
        for m in NOTE_URL_RE.finditer(html):
            u = m.group(0).rstrip('.,)')
            if u in url_to_key and url_to_key[u] != key:
                nodes[key].add(url_to_key[u])

    indeg = {k: 0 for k in keys}
    for k, outs in nodes.items():
        for t in outs:
            indeg[t] = indeg.get(t, 0) + 1

    orphans = [k for k in keys if indeg.get(k, 0) == 0]
    deadends = [k for k in keys if not nodes.get(k)]

    # 同一商品を共有する記事群
    prod_map: dict[str, set[str]] = {}
    for title, key, api_id, url in arts:
        f = BODIES / f'{key}.html'
        if not f.exists():
            continue
        for u in product_urls(f.read_text(encoding='utf-8')):
            prod_map.setdefault(u, set()).add(key)
    shared = {u: ks for u, ks in prod_map.items() if len(ks) > 1}

    if ns.json:
        print(json.dumps({
            'nodes': {k: sorted(v) for k, v in nodes.items()},
            'orphans': orphans,
            'deadends': deadends,
            'shared_products': {u: sorted(v) for u, v in shared.items()},
        }, ensure_ascii=False, indent=2))
        return 0

    print(f'記事 {len(keys)} 本 / 内部リンク {sum(len(v) for v in nodes.values())} 本')
    print()
    print('孤立（どこからもリンクされていない）:')
    for k in orphans:
        print(f'  - {k}  {keys[k][:40]}')
    if not orphans:
        print('  なし')
    print()
    print('行き止まり（関連リンクが無い）:')
    for k in deadends:
        print(f'  - {k}  {keys[k][:40]}')
    if not deadends:
        print('  なし')
    print()
    print(f'同一商品を共有している記事群: {len(shared)} 商品')
    for u, ks in list(shared.items())[:20]:
        print(f'  - {", ".join(sorted(ks))}  <- {u[:60]}')
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
