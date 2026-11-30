#!/usr/bin/env python3
"""公開ページの本文が data/bodies の控えと一致しているかを確認する。

note の編集画面から直接直されると、控え（validate_content.py の入力）だけが古いまま残り、
`tools/check.sh` は実物と違う文章を検査し続ける。公開反映のあとにこれを走らせて突き合わせる。

比べるもの:
  1. 本文テキスト（空白を除いたもの。`id="note-body"` の中だけを見る）
  2. 楽天アフィリエイトURLの並び（リンク先だけ差し替えられた場合を捕まえる）

使い方:
  python3 tools/check_live_bodies.py                     # 台帳の全記事を取得して比較
  python3 tools/check_live_bodies.py --only n516ac2ee59e8
  python3 tools/check_live_bodies.py --live-dir DIR      # 保存済みページで比較（ネットワーク不要）

終了コード: 0 すべて一致 / 1 不一致または取得失敗（取得失敗は「本文が違う」とは別に表示する）
"""
import argparse
import html
import re
import sys
import urllib.error
import urllib.request
from html.parser import HTMLParser
from pathlib import Path

import article_registry

ROOT = Path(__file__).resolve().parents[1]
BODIES = ROOT / 'data' / 'bodies'
AFFILIATE = 'hb.afl.rakuten.co.jp'
UA = 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0 Safari/537.36'


class BodyParser(HTMLParser):
    """公開ページから `id="note-body"` の div の中身（テキストとアフィリエイトURL）を取り出す。

    div の深さだけを数える。note の HTML は p などが暗黙に閉じられるため、
    全タグで数えると本文の途中で終わってしまう。
    """

    def __init__(self) -> None:
        super().__init__(convert_charrefs=True)
        self.depth = 0
        self.inside = False
        self.done = False
        self.text: list[str] = []
        self.links: list[str] = []

    def handle_starttag(self, tag, attrs):
        a = dict(attrs)
        if not self.inside and not self.done and a.get('id') == 'note-body':
            self.inside, self.depth = True, 1
            return
        if not self.inside:
            return
        if tag == 'div':
            self.depth += 1
        href = a.get('href', '')
        if AFFILIATE in href:
            self.links.append(href)

    def handle_endtag(self, tag):
        if self.inside and tag == 'div':
            self.depth -= 1
            if self.depth == 0:
                self.inside, self.done = False, True

    def handle_data(self, data):
        if self.inside:
            self.text.append(data)


def normalize(text: str) -> str:
    """空白と文字参照の差を無視する（note 側はタグ間に改行を入れてくるため）。"""
    return re.sub(r'\s+', '', html.unescape(text))


def snapshot(path: Path) -> tuple[str, list[str]]:
    raw = path.read_text(encoding='utf-8')
    text = normalize(re.sub(r'<[^>]+>', '', raw))
    links = [html.unescape(u) for u in re.findall(r'href="([^"]+)"', raw) if AFFILIATE in u]
    return text, links


def fetch(url: str) -> str:
    req = urllib.request.Request(url, headers={'User-Agent': UA})
    with urllib.request.urlopen(req, timeout=30) as res:
        return res.read().decode('utf-8', 'replace')


def first_difference(pos: int, live: str, local: str) -> list[str]:
    return [
        f'  {pos}文字目で相違',
        f'  公開: …{live[max(0, pos - 40):pos + 40]}…',
        f'  控え: …{local[max(0, pos - 40):pos + 40]}…',
    ]


def check(title: str, key: str, url: str, live_dir: Path | None) -> list[str]:
    body = BODIES / f'{key}.html'
    if not body.exists():
        return [f'{key}（{title}）: 控えがない: data/bodies/{key}.html']
    if live_dir is not None:
        page = live_dir / f'{key}.html'
        if not page.exists():
            return [f'{key}（{title}）: 保存ページがない: {page}']
        raw = page.read_text(encoding='utf-8')
    else:
        try:
            raw = fetch(url)
        except (urllib.error.URLError, OSError) as exc:
            return [f'{key}（{title}）: 取得できない（本文の比較は未実施）: {exc}']

    parser = BodyParser()
    parser.feed(raw)
    if not parser.done:
        return [f'{key}（{title}）: 公開ページに本文（id="note-body"）が見つからない']

    live_text = normalize(''.join(parser.text))
    local_text, local_links = snapshot(body)
    errors: list[str] = []
    if live_text != local_text:
        pos = next((i for i, (x, y) in enumerate(zip(live_text, local_text)) if x != y),
                   min(len(live_text), len(local_text)))
        errors += [f'{key}（{title}）: 本文が控えと違う（公開 {len(live_text)}字 / 控え {len(local_text)}字）']
        errors += first_difference(pos, live_text, local_text)
    live_links = [html.unescape(u) for u in parser.links]
    if live_links != local_links:
        for n, (x, y) in enumerate(zip(live_links, local_links), 1):
            if x != y:
                errors += [f'{key}（{title}）: アフィリエイトURLが違う（{n}件目）',
                           f'  公開: {x}', f'  控え: {y}']
                break
        else:
            errors += [f'{key}（{title}）: アフィリエイトURLの件数が違う'
                       f'（公開 {len(live_links)}件 / 控え {len(local_links)}件）']
    return errors


def main() -> int:
    ap = argparse.ArgumentParser(description='公開ページと data/bodies の控えを突き合わせる')
    ap.add_argument('--only', action='append', default=[], metavar='KEY',
                    help='この note キーだけ確認する（複数可）')
    ap.add_argument('--live-dir', metavar='DIR',
                    help='保存済みの公開ページ（<キー>.html）を使う。ネットワーク不要')
    args = ap.parse_args()

    entries = article_registry.rows()
    if not entries:
        print('記事台帳に記事がない: data/articles.md')
        return 1
    if args.only:
        known = {key for _, key, _, _ in entries}
        unknown = [k for k in args.only if k not in known]
        if unknown:
            print(f'台帳に無いキー: {", ".join(unknown)}')
            return 1
        entries = [e for e in entries if e[1] in args.only]

    live_dir = Path(args.live_dir) if args.live_dir else None
    if live_dir is not None and not live_dir.is_dir():
        print(f'保存ページのディレクトリがない: {live_dir}')
        return 1

    errors: list[str] = []
    failed = 0
    for title, key, _api_id, url in entries:
        found = check(title, key, url, live_dir)
        failed += 1 if found else 0
        errors += found
        print(('FAIL ' if found else 'ok   ') + f'{key}  {title}')

    print()
    if errors:
        print('\n'.join(errors))
        print(f'\n公開ページと控えが一致しない: {failed}件（反映するか、控えを更新する）')
        return 1
    print(f'公開ページと控えは一致: {len(entries)}件')
    return 0


if __name__ == '__main__':
    sys.exit(main())
