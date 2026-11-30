#!/usr/bin/env python3
"""note 記事本文（公開後HTML）の機械チェック。正本: docs/IMPLEMENTATION_MAP.md

検査する不変条件:
  1. すべての <img> に空でない alt がある
  2. 楽天リンクは必ず hb.afl.rakuten.co.jp 経由（直リンク禁止）
  3. アフィリエイトリンクを含むセクション（見出し〜次の見出し）に（PR）が1つ以上ある
  4. （PR）（PR）のような連続表記がない（二重表記）
  5. 本文に見出しレベルの飛びがない（本文は h2 始まり。h1 は note のタイトル欄）
  6. アフィリエイトリンクに、読めるアンカー文字か alt がある（画像だけの空リンクを作らない）

--strict を付けると、新規記事の標準である「（PR）をリンクの外（直前に独立テキスト）に置く」も検査する。
既存の公開記事7本はラベル内に（PR）を入れているため、--strict は新規記事にだけ使う（docs/ADR/0002-body-guard.md）。

使い方:
  python3 tools/validate_content.py                  # data/bodies/*.html（公開本文の控え）
  python3 tools/validate_content.py --strict FILE... # 新規記事の本文
  python3 tools/validate_content.py DIR              # ディレクトリ内の *.html

終了コード: 0 合格 / 1 違反あり / 2 入力なし
"""
import re
import sys
from pathlib import Path

AFFIL_RE = re.compile(r'href="(https://hb\.afl\.rakuten\.co\.jp/[^"]+)"')
AFFIL_LABEL_RE = re.compile(
    r'<a\b[^>]*href="(https://hb\.afl\.rakuten\.co\.jp/[^"]+)"[^>]*>(.*?)</a>', re.S)
DIRECT_RE = re.compile(r'href="https?://item\.rakuten\.co\.jp/[^"]*"')
IMG_RE = re.compile(r'<img\b[^>]*>', re.I)
ALT_RE = re.compile(r'\salt="([^"]*)"', re.I)
HEADING_RE = re.compile(r'<h([1-6])\b', re.I)
PR_RE = re.compile(r'[（(]PR[）)]')
SEC_SPLIT_RE = re.compile(r'(?=<h[1-6]\b)', re.I)
DUP_PR_RE = re.compile(r'[（(]PR[）)][\s　]*[（(]PR[）)]')


def strip_tags(s: str) -> str:
    return re.sub(r'<[^>]+>', '', s)


def check(text: str, strict: bool = False) -> tuple[list[str], dict]:
    errors: list[str] = []

    # 1. alt
    for m in IMG_RE.finditer(text):
        am = ALT_RE.search(m.group(0))
        if not am or not am.group(1).strip():
            errors.append(f'img に alt がない: {m.group(0)[:70]}')

    # 2. 直リンク禁止
    for m in DIRECT_RE.finditer(text):
        errors.append(f'楽天商品ページへの直リンク: {m.group(0)[:80]}')

    anchors = AFFIL_RE.findall(text)

    # 3. セクション単位の（PR）
    sections = SEC_SPLIT_RE.split(text)
    for sec in sections:
        if not AFFIL_RE.search(sec):
            continue
        if not PR_RE.search(strip_tags(sec)):
            h = re.search(r'<h[1-6][^>]*>(.*?)</h[1-6]>', sec, re.S)
            title = strip_tags(h.group(1)).strip()[:30] if h else '(見出しなし)'
            errors.append(f'アフィリエイトリンクのあるセクションに（PR）がない: {title}')

    # 4. 二重表記
    for m in DUP_PR_RE.finditer(strip_tags(text)):
        errors.append(f'（PR）の連続表記: {m.group(0)[:40]}')

    # 5. 見出しレベルの飛び
    levels = [int(m.group(1)) for m in HEADING_RE.finditer(text)]
    if levels and levels[0] == 1:
        errors.append('本文に <h1> がある（タイトルは note のタイトル欄に置く）')
    prev = 1
    for lv in levels:
        if lv - prev > 1:
            errors.append(f'見出しレベルの飛び: h{prev} -> h{lv}')
            break
        prev = lv

    # 6. リンクのラベル（画像リンクは alt でよい）が空でない
    for attr, label in AFFIL_LABEL_RE.findall(text):
        if strip_tags(label).strip():
            continue
        am = ALT_RE.search(label)
        if not am or not am.group(1).strip():
            errors.append(f'アフィリエイトリンクに文字も alt も無い: {attr[:80]}')

    # strict: （PR）はリンクの外に置く（ラベル内表記を禁止）
    if strict:
        for href, label in AFFIL_LABEL_RE.findall(text):
            if PR_RE.search(strip_tags(label)):
                errors.append(f'（PR）がリンクのラベル内にある: {strip_tags(label).strip()[:40]}')

    return errors, {'anchors': len(anchors), 'unique': len(set(anchors))}


def collect(args: list[str]) -> list[Path]:
    files: list[Path] = []
    for a in args:
        p = Path(a)
        if p.is_dir():
            files.extend(sorted(p.glob('*.html')))
        elif '*' in a or '?' in a:
            files.extend(sorted(Path().glob(a)))
        else:
            files.append(p)
    return files


def main() -> int:
    args = sys.argv[1:]
    strict = '--strict' in args
    args = [a for a in args if a != '--strict']
    files = collect(args) if args else sorted(Path('data/bodies').glob('*.html'))
    if not files:
        print('チェック対象がない（data/bodies/*.html が無い）', file=sys.stderr)
        return 2

    total = 0
    for f in files:
        if not f.exists():
            print(f'見つからない: {f}', file=sys.stderr)
            return 2
        errs, stats = check(f.read_text(encoding='utf-8'), strict=strict)
        total += len(errs)
        print(f'{"FAIL" if errs else "OK  "} {f.name}  links={stats["anchors"]}')
        for e in errs:
            print(f'     - {e}')

    mode = 'strict' if strict else 'default'
    print(f'\n{mode}: {len(files)} files, {total} errors')
    return 1 if total else 0


if __name__ == '__main__':
    raise SystemExit(main())
