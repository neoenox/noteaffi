#!/usr/bin/env python3
"""data/articles.md（記事台帳）の読み取り。台帳の書式を知っているのはこのファイルだけ。

キー・API ID・公開URLを読むコードを書きたいときは、ここを import する。
自前の正規表現を書くと、台帳の書式を変えたときに読めているつもりで読めていない箇所ができる。

使い方（import して使う）:
    import article_registry
    for title, key, api_id, url in article_registry.rows(): ...
"""
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
ARTICLES = ROOT / 'data' / 'articles.md'
ROW_RE = re.compile(r'^\| (.+?) \| `(n[0-9a-f]{12})` \| (\d+) \| (\S+) \|', re.M)


def rows(path: str | Path | None = None) -> list[tuple[str, str, str, str]]:
    """台帳の順に (記事名, noteキー, API ID, 公開URL) を返す。台帳が無ければ空。

    path を渡すと別の台帳を読む（回帰テストのフィクスチャ用）。既定は data/articles.md。
    """
    src = Path(path) if path is not None else ARTICLES
    if not src.exists():
        return []
    return ROW_RE.findall(src.read_text(encoding='utf-8'))
