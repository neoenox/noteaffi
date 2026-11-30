#!/usr/bin/env python3
"""実装マップの到達性チェック。docs/IMPLEMENTATION_MAP.md と実ファイルのズレを止める。

検査:
  1. docs/ と AGENTS.md が参照している `tools/...` のパスが実在する（古い記述を検出）
  2. `tools/*.sh` と `tools/*.py`（と tools/tests/*.sh）が、実装マップに載っている
     （＝「誰も知らない新しい実装」を検出）。`_` 始まり・`tmp_` 始まりは対象外。
  3. AGENTS.md が実装マップへリンクしている（入口が切れていない）

使い方: python3 tools/check_map.py
終了コード: 0 合格 / 1 違反あり
"""
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
MAP = ROOT / 'docs' / 'IMPLEMENTATION_MAP.md'
AGENTS = ROOT / 'AGENTS.md'
DOC_GLOB = ['docs/*.md', 'docs/ADR/*.md']
PATH_RE = re.compile(r'`(tools/[A-Za-z0-9_./*-]+)`')


def doc_texts() -> dict[Path, str]:
    files = [MAP, AGENTS]
    for g in DOC_GLOB:
        files.extend(ROOT.glob(g))
    out = {}
    for f in sorted(set(files)):
        if f.exists():
            out[f] = f.read_text(encoding='utf-8')
    return out


REGISTRY = ROOT / 'data' / 'articles.md'
KEY_RE = re.compile(r'^n[0-9a-f]{12}$')
ROW_RE = re.compile(r'^\| (.+?) \| `(n[0-9a-f]{12})` \| (\d+) \|', re.M)


def check_registry() -> list[str]:
    """data/articles.md の重複・形式・公開本文との網羅を検査する。"""
    errs: list[str] = []
    if not REGISTRY.exists():
        return [f'記事台帳がない: {REGISTRY.relative_to(ROOT)}']
    rows = ROW_RE.findall(REGISTRY.read_text(encoding='utf-8'))
    if not rows:
        return ['data/articles.md に記事の行が1つもない']

    seen_keys: dict[str, str] = {}
    seen_ids: dict[str, str] = {}
    for title, key, aid in rows:
        if not KEY_RE.match(key):
            errs.append(f'記事キーの形式が違う: {key}')
        if not (len(aid) == 9 and aid.isdigit()):
            errs.append(f'API ID が9桁の数値でない: {key} / {aid}')
        if key in seen_keys:
            errs.append(f'記事キーの重複: {key}（{seen_keys[key]} と {title}）')
        if aid in seen_ids:
            errs.append(f'API ID の重複: {aid}（{seen_ids[aid]} と {title}）')
        seen_keys[key] = title
        seen_ids[aid] = title

    bodies = ROOT / 'tmp' / 'bodies_after'
    if bodies.is_dir():
        for html in sorted(bodies.glob('*.html')):
            if html.stem not in seen_keys:
                errs.append(f'公開本文があるのに台帳に無い: {html.stem}（data/articles.md に1行足す）')
    return errs


def main() -> int:
    errors: list[str] = []
    docs = doc_texts()
    if MAP not in docs:
        print(f'実装マップがない: {MAP}', file=sys.stderr)
        return 1

    # 1. 参照パスの実在
    referenced: set[str] = set()
    globs: list[str] = []
    for f, text in docs.items():
        for ref in PATH_RE.findall(text):
            ref = ref.rstrip('.,')
            if '*' in ref:
                globs.append(ref)
                continue
            referenced.add(ref)
            if not (ROOT / ref).exists():
                errors.append(f'{f.relative_to(ROOT)}: 存在しないパスを参照: {ref}')

    # 2. ツールの網羅
    candidates = set()
    for pat in ('tools/*.sh', 'tools/*.py', 'tools/tests/*.sh'):
        candidates.update(p for p in ROOT.glob(pat) if p.is_file())
    for p in sorted(candidates):
        rel = str(p.relative_to(ROOT))
        name = p.name
        if name.startswith('_') or name.startswith('tmp_'):
            continue
        if rel in referenced:
            continue
        if any(p.match(g) for g in globs):
            continue
        errors.append(f'実装マップに未記載のツール: {rel}（docs/IMPLEMENTATION_MAP.md に1行足す）')

    # 3. 入口のリンク
    agents = docs.get(AGENTS, '')
    if 'docs/IMPLEMENTATION_MAP.md' not in agents:
        errors.append('AGENTS.md から docs/IMPLEMENTATION_MAP.md へリンクしていない')

    # 4. 記事台帳（キーと API ID の取り違え防止）
    errors.extend(check_registry())

    for e in errors:
        print(f'FAIL {e}')
    print(f'\ncheck_map: {len(errors)} errors')
    return 1 if errors else 0


if __name__ == '__main__':
    raise SystemExit(main())
