#!/usr/bin/env python3
"""楽天アフィリエイトリンクの飛び先（商品ページ）が生きているかを確認する。

`data/bodies/*.html` のアフィリエイトURLから `pc=` を取り出し、HTTP で取得して
404/410 や、リンク切れページへのリダイレクトを検出する。**ネットワーク必須**なので
`tools/check.sh` には入れない。手動または定期実行で使う。

使い方:
  python3 tools/check_link_targets.py --list          # 対象URLを出すだけ（ネットワーク不要）
  python3 tools/check_link_targets.py                 # 取得して確認
  python3 tools/check_link_targets.py --timeout 10 --jobs 4

終了コード: 0 すべて生存 / 1 死んでいるリンクあり（4xx・5xx） / 2 入力なし、または判定不能

ネットワークが遮断されていると全件が「取得できず」になる。403・429 もアクセス制限・レート制限であって
リンク切れとは限らない。これらは「判定不能」に数え、死んだリンクが0件なら終了コード2で止める。
"""
import argparse
import re
import sys
import urllib.error
import urllib.request
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
from urllib.parse import unquote

AFFIL_RE = re.compile(r'href="(https://hb\.afl\.rakuten\.co\.jp/[^"]+)"')
PC_RE = re.compile(r'[?&]pc=([^&"]+)')
UA = 'Mozilla/5.0 (compatible; noteaffi-link-check)'


def targets(bodies: Path) -> dict[str, set[str]]:
    out: dict[str, set[str]] = {}
    for f in sorted(bodies.glob('*.html')):
        for m in AFFIL_RE.finditer(f.read_text(encoding='utf-8')):
            pm = PC_RE.search(m.group(1))
            if pm:
                out.setdefault(unquote(pm.group(1)), set()).add(f.stem)
    return out


def probe(url: str, timeout: int) -> tuple[str, int, str]:
    req = urllib.request.Request(url, headers={'User-Agent': UA}, method='GET')
    try:
        with urllib.request.urlopen(req, timeout=timeout) as r:
            return url, r.status, ''
    except urllib.error.HTTPError as e:
        return url, e.code, ''
    except Exception as e:  # noqa: BLE001 - ネットワーク例外は種類が多い
        return url, 0, str(e)[:80]


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument('--bodies', default='data/bodies')
    ap.add_argument('--list', action='store_true')
    ap.add_argument('--timeout', type=int, default=15)
    ap.add_argument('--jobs', type=int, default=4)
    ns = ap.parse_args()

    bodies = Path(ns.bodies)
    found = targets(bodies)
    if not found:
        print('アフィリエイトリンクが無い', file=sys.stderr)
        return 2

    if ns.list:
        for u, keys in found.items():
            print(f'{u}  <- {", ".join(sorted(keys))}')
        print(f'\n{len(found)} unique URLs')
        return 0

    dead = unknown = 0
    with ThreadPoolExecutor(max_workers=ns.jobs) as ex:
        for url, status, err in ex.map(lambda u: probe(u, ns.timeout), found):
            if status in (200, 301, 302):
                continue
            where = ', '.join(sorted(found[url]))
            if status in (403, 429):
                unknown += 1
                reason = 'アクセス制限' if status == 403 else 'レート制限'
                print(f'不明 {status} {url}  <- {where}  ({reason}。リンク切れとは限らない)')
                continue
            if status == 0:
                unknown += 1
                print(f'不明 {url}  <- {where}  ({err})')
                continue
            dead += 1
            print(f'FAIL {status} {url}  <- {where}')
    print(f'\nlink_targets: {len(found)} URLs, {dead} dead, {unknown} 判定不能')
    if dead:
        return 1
    if unknown:
        print('判定不能: 取得失敗または 403・429 がある（リンク切れとは限らない）', file=sys.stderr)
        return 2
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
