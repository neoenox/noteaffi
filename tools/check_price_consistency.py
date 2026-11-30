#!/usr/bin/env python3
"""同じ商品を複数の記事で使っているとき、記事ごとの価格が食い違っていないか検査する。

入力: data/bodies/*.html（公開本文の控え）。**ネットワーク不要**。本文は書き換えない。

商品の同一性は楽天アフィリエイトURLの `pc=`（商品ページURL）で判定する。
価格は、次のどちらかで「1商品につき1価格」と構造的に確定できる箇所だけを拾う。

  1. h2/h3 の区切りの中に、商品リンクが1本・価格が1つだけある
  2. li/tr の行の中に価格が1つだけあり、その行に現れる商品名（リンクの文言）が1つに定まる

どちらでも決まらない箇所は推測せず「未比較」として数え、件数を必ず表示する。
2記事以上で価格が取れた商品について、値が食い違えば FAIL。

使い方:
  python3 tools/check_price_consistency.py
  python3 tools/check_price_consistency.py --bodies DIR

終了コード: 0 食い違いなし / 1 食い違いあり / 2 入力なし
"""
import argparse
import html as html_mod
import re
import sys
from pathlib import Path
from urllib.parse import unquote

AFF_HREF_RE = re.compile(r'href="(https://hb\.afl\.rakuten\.co\.jp/[^"]+)"')
AFF_LINK_RE = re.compile(
    r'<a\b[^>]*href="(https://hb\.afl\.rakuten\.co\.jp/[^"]+)"[^>]*>(.*?)</a>', re.S)
PC_RE = re.compile(r'[?&]pc=([^&"]+)')
PRICE_RE = re.compile(r'(?<![\d,])(\d{1,3}(?:,\d{3})*|\d+)円')
HEAD_RE = re.compile(r'<h[23][^>]*>')
ROW_RE = re.compile(r'<(?:li|tr)\b')
TAG_RE = re.compile(r'<[^>]+>')
BOILER_RE = re.compile(r'(を楽天市場で見る|楽天で購入|を楽天で見る|^[（(]PR[）)]$)')


def clean(s: str) -> str:
    return ' '.join(html_mod.unescape(TAG_RE.sub('', s)).split())


def squash(s: str) -> str:
    return re.sub(r'\s+', '', s)


def product_url(href: str) -> str:
    m = PC_RE.search(href)
    return unquote(m.group(1)) if m else ''


def prices_in(chunk: str) -> set[int]:
    return {int(m.group(1).replace(',', '')) for m in PRICE_RE.finditer(chunk)}


def links_in(html: str) -> list[tuple[str, str]]:
    """(商品URL, リンクの文言から「〜を楽天市場で見る」等を除いた商品名) の並び。"""
    out = []
    for m in AFF_LINK_RE.finditer(html):
        url = product_url(m.group(1))
        if not url:
            continue
        name = BOILER_RE.sub('', clean(m.group(2))).strip()
        out.append((url, name))
    return out


def urls_in(chunk: str) -> set[str]:
    out = set()
    for m in AFF_HREF_RE.finditer(chunk):
        url = product_url(m.group(1))
        if url:
            out.add(url)
    return out


def heading_blocks(html: str) -> list[str]:
    pos = [0] + [m.start() for m in HEAD_RE.finditer(html)] + [len(html)]
    return [html[pos[i]:pos[i + 1]] for i in range(len(pos) - 1)]


def article_prices(html: str) -> dict[str, set[int]]:
    """商品URL -> この記事で構造的に確定できた価格の集合。"""
    found: dict[str, set[int]] = {}

    def add(url: str, price: int) -> None:
        found.setdefault(url, set()).add(price)

    for block in heading_blocks(html):
        urls = urls_in(block)
        prices = prices_in(block)
        if len(urls) == 1 and len(prices) == 1:
            add(next(iter(urls)), next(iter(prices)))

    names = [(url, squash(name)) for url, name in links_in(html) if len(squash(name)) >= 4]
    for row in ROW_RE.split(html):
        prices = prices_in(row)
        if len(prices) != 1:
            continue
        text = squash(clean(row))
        matched = {url for url, name in names if name in text}
        if len(matched) == 1:
            add(next(iter(matched)), next(iter(prices)))
    return found


def label(url: str) -> str:
    return url.replace('https://item.rakuten.co.jp/', '')


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument('--bodies', default='data/bodies')
    ns = ap.parse_args()

    bodies = Path(ns.bodies)
    files = sorted(bodies.glob('*.html'))
    if not files:
        print(f'本文の控えが無い: {bodies}', file=sys.stderr)
        return 2

    usage: dict[str, set[str]] = {}
    priced: dict[str, dict[str, set[int]]] = {}
    for f in files:
        html = f.read_text(encoding='utf-8')
        for url, _ in links_in(html):
            usage.setdefault(url, set()).add(f.stem)
        for url, prices in article_prices(html).items():
            priced.setdefault(url, {})[f.stem] = prices

    shared = {u: arts for u, arts in usage.items() if len(arts) >= 2}
    compared, conflicts, uncompared = 0, 0, []
    for url in sorted(shared):
        per = priced.get(url, {})
        if len(per) < 2:
            uncompared.append(url)
            continue
        compared += 1
        values = {p for ps in per.values() for p in ps}
        if len(values) < 2:
            print(f'OK   {label(url)}  {", ".join(f"{p:,}円" for p in sorted(values))}')
            continue
        conflicts += 1
        detail = ' / '.join(
            f'{", ".join(f"{p:,}円" for p in sorted(ps))}（{art}）'
            for art, ps in sorted(per.items()))
        print(f'FAIL {label(url)}  {detail}')

    if uncompared:
        print('\n未比較（価格が片方の記事に無い、または1商品1価格と確定できない）:')
        for url in uncompared:
            print(f'  - {label(url)}  （{", ".join(sorted(shared[url]))}）')

    print(f'\nprice_consistency: 共有 {len(shared)} 商品 / 比較 {compared} / '
          f'未比較 {len(uncompared)} / 食い違い {conflicts}')
    return 1 if conflicts else 0


if __name__ == '__main__':
    raise SystemExit(main())
