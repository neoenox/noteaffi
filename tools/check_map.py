#!/usr/bin/env python3
"""実装マップの到達性チェック。docs/IMPLEMENTATION_MAP.md と実ファイルのズレを止める。

検査:
  1. docs/ と AGENTS.md が参照している `tools/...` のパスが実在する（古い記述を検出）
  2. `tools/` の .sh / .py / .js / .ps1（と tools/tests/*.sh）が、実装マップに載っているか
     `docs/legacy-tools.txt`（整理待ちの台帳）にある（＝「誰も知らない新しい実装」を検出）。
     `_` 始まり・`tmp_` 始まりは使い捨てとして対象外。
  3. AGENTS.md が実装マップへリンクしている（入口が切れていない）
  4. `docs/legacy-tools.txt` の行が実在し、実装マップへ昇格したものが残っていない（台帳を減る方向にだけ動かす）

使い方: python3 tools/check_map.py
終了コード: 0 合格 / 1 違反あり
"""
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
MAP = ROOT / 'docs' / 'IMPLEMENTATION_MAP.md'
AGENTS = ROOT / 'AGENTS.md'
LEGACY = ROOT / 'docs' / 'legacy-tools.txt'
DOC_GLOB = ['docs/*.md', 'docs/ADR/*.md']
TOOL_GLOBS = ('tools/*.sh', 'tools/*.py', 'tools/*.js', 'tools/*.ps1', 'tools/tests/*.sh')
PATH_RE = re.compile(r'`(tools/[A-Za-z0-9_./*-]+)`')


def legacy_entries() -> list[str]:
    """docs/legacy-tools.txt の1行1パス（# 始まりと空行は無視）。"""
    if not LEGACY.exists():
        return []
    out = []
    for line in LEGACY.read_text(encoding='utf-8').splitlines():
        line = line.strip()
        if line and not line.startswith('#'):
            out.append(line)
    return out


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

    bodies = ROOT / 'data' / 'bodies'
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

    # 1. 参照パスの実在（ワイルドカードは書かない。書くと検査が抜ける）
    referenced: set[str] = set()
    for f, text in docs.items():
        for ref in PATH_RE.findall(text):
            ref = ref.rstrip('.,')
            if '*' in ref or '?' in ref:
                errors.append(f'{f.relative_to(ROOT)}: ワイルドカードではなく実ファイルを書く: {ref}')
                continue
            referenced.add(ref)
            if not (ROOT / ref).exists():
                errors.append(f'{f.relative_to(ROOT)}: 存在しないパスを参照: {ref}')

    # 2. ツールの網羅（実装マップ or 旧スクリプト台帳のどちらかに載っていること）
    legacy = legacy_entries()
    legacy_set = set(legacy)
    candidates = set()
    for pat in TOOL_GLOBS:
        candidates.update(p for p in ROOT.glob(pat) if p.is_file())
    for p in sorted(candidates):
        rel = str(p.relative_to(ROOT))
        name = p.name
        if name.startswith('_') or name.startswith('tmp_'):
            continue
        if rel in referenced or rel in legacy_set:
            continue
        errors.append(
            f'実装マップに未記載のツール: {rel}'
            '（使うものなら docs/IMPLEMENTATION_MAP.md に、使い捨てなら tmp_ か _ 始まりの名前に）')

    # 4. 旧スクリプト台帳の整合
    for rel in legacy:
        if not (ROOT / rel).exists():
            errors.append(f'docs/legacy-tools.txt に存在しないファイル: {rel}（削除済みなら行も消す）')
        elif rel in referenced:
            errors.append(f'実装マップに載ったので docs/legacy-tools.txt から消す: {rel}')

    # 3. 入口のリンク
    agents = docs.get(AGENTS, '')
    if 'docs/IMPLEMENTATION_MAP.md' not in agents:
        errors.append('AGENTS.md から docs/IMPLEMENTATION_MAP.md へリンクしていない')

    # 5. 記事台帳（キーと API ID の取り違え防止）
    errors.extend(check_registry())

    for e in errors:
        print(f'FAIL {e}')
    print(f'\ncheck_map: {len(errors)} errors')
    return 1 if errors else 0


if __name__ == '__main__':
    raise SystemExit(main())
