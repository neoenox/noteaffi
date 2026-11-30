#!/usr/bin/env python3
"""docs/ と tools/ の整合チェック。実装マップ・旧スクリプト台帳・記事台帳を実ファイルと突き合わせる。

  1. docs/ と AGENTS.md が参照する `tools/...` が実在する（古い記述・ワイルドカードを検出）
  2. `tools/` 直下の .sh / .py / .js / .ps1 が、実装マップか docs/legacy-tools.txt に載っている
     （＝「誰も知らない新しい実装」を検出。`_` 始まり・`tmp_` 始まりは使い捨てとして対象外）
  3. AGENTS.md から実装マップへリンクしている
  4. docs/legacy-tools.txt の行が実在する（消したのに残っていれば FAIL）
  5. data/articles.md のキーと API ID が形式どおりで重複せず、data/bodies の公開本文を網羅する
  6. data/measurement_ids.md の計測IDが形式どおりで重複せず、台帳の全記事をちょうど1回ずつ載せている
     （IDを決め忘れた記事と、2つのIDに載った記事を検出する）

使い方: python3 tools/check_map.py
終了コード: 0 合格 / 1 違反あり
"""
import re
from pathlib import Path

import article_registry

ROOT = Path(__file__).resolve().parents[1]
MAP = ROOT / 'docs' / 'IMPLEMENTATION_MAP.md'
AGENTS = ROOT / 'AGENTS.md'
LEDGER = ROOT / 'docs' / 'legacy-tools.txt'
BODIES = ROOT / 'data' / 'bodies'
MEASURE = ROOT / 'data' / 'measurement_ids.md'
KEY_RE = re.compile(r'`(n[0-9a-f]{12})`')
ID_RE = re.compile(r'[A-Za-z0-9]+')
MAX_MEASURE_IDS = 20
TOOL_GLOBS = ('tools/*.sh', 'tools/*.py', 'tools/*.js', 'tools/*.ps1', 'tools/tests/*.sh')
PATH_RE = re.compile(r'`(tools/[^`\s]*)`')  # 緩く拾って実在確認する（ワイルドカードや … も落ちる）


def doc_texts() -> dict[Path, str]:
    files = [AGENTS, *ROOT.glob('docs/**/*.md')]
    return {f: f.read_text(encoding='utf-8') for f in sorted(set(files)) if f.is_file()}


def ledger_entries() -> list[str]:
    if not LEDGER.exists():
        return []
    lines = (l.strip() for l in LEDGER.read_text(encoding='utf-8').splitlines())
    return [l for l in lines if l and not l.startswith('#')]


def tool_files() -> list[Path]:
    files = [p for g in TOOL_GLOBS for p in ROOT.glob(g) if p.is_file()]
    return sorted(p for p in set(files) if not p.name.startswith(('_', 'tmp_')))


def check_articles() -> list[str]:
    if not article_registry.ARTICLES.exists():
        return ['記事台帳がない: data/articles.md']
    rows = article_registry.rows()
    if not rows:
        return ['data/articles.md に記事の行が1つもない']

    errors: list[str] = []
    keys: dict[str, str] = {}
    ids: dict[str, str] = {}
    for title, key, api_id, _url in rows:
        if len(api_id) != 9:
            errors.append(f'API ID が9桁でない: {key} / {api_id}')
        if key in keys:
            errors.append(f'記事キーの重複: {key}（{keys[key]} と {title}）')
        if api_id in ids:
            errors.append(f'API ID の重複: {api_id}（{ids[api_id]} と {title}）')
        keys[key] = ids[api_id] = title
    for html in sorted(BODIES.glob('*.html')):
        if html.stem not in keys:
            errors.append(f'公開本文があるのに台帳に無い: {html.stem}（data/articles.md に1行足す）')
    return errors


def check_measurement_ids() -> list[str]:
    """計測IDの割り当て表（ADR 0003）が台帳と合っているか。3列の表の2列目を計測IDとして読む。"""
    if not MEASURE.exists():
        return ['計測IDの割り当て表がない: data/measurement_ids.md']

    errors: list[str] = []
    used: dict[str, str] = {}
    seen: dict[str, str] = {}
    for lineno, line in enumerate(MEASURE.read_text(encoding='utf-8').splitlines(), 1):
        cells = [c.strip() for c in line.strip().strip('|').split('|')]
        if len(cells) != 3:
            continue
        label, raw_id, keys = cells
        ident = raw_id.strip('`')
        if not ID_RE.fullmatch(ident):
            continue
        if ident in used:
            errors.append(f'計測IDの重複: {ident}（{used[ident]} と {label}）')
        used[ident] = label
        found = KEY_RE.findall(keys)
        if not found:
            errors.append(f'記事が1つも紐づいていない計測ID: {ident}（{label}）')
        for key in found:
            if key in seen:
                errors.append(f'記事が2つの計測IDに載っている: {key}（{seen[key]} と {ident}）')
            seen[key] = ident

    if len(used) > MAX_MEASURE_IDS:
        errors.append(f'計測IDが上限を超えている: {len(used)}個（上限 {MAX_MEASURE_IDS}個）')
    for _title, key, _api_id, _url in article_registry.rows():
        if key not in seen:
            errors.append(f'計測IDが決まっていない記事: {key}（data/measurement_ids.md に1行足す）')
    return errors


def main() -> int:
    if not MAP.exists():
        print('実装マップがない: docs/IMPLEMENTATION_MAP.md')
        return 1

    errors: list[str] = []
    docs = doc_texts()

    # 1. 参照パスの実在（ワイルドカードを書くと「実在しないパス」として落ちる）
    referenced: set[str] = set()
    for path, text in docs.items():
        for ref in PATH_RE.findall(text):
            referenced.add(ref)
            if not (ROOT / ref).exists():
                errors.append(f'{path.relative_to(ROOT)}: 存在しないパス: {ref}')

    # 2. ツールの網羅（実装マップ or 台帳のどちらかに載っていること）
    ledger = ledger_entries()
    listed = referenced | set(ledger)
    for p in tool_files():
        rel = str(p.relative_to(ROOT))
        if rel not in listed:
            errors.append(f'実装マップにも台帳にも無いツール: {rel}'
                          '（使うなら docs/IMPLEMENTATION_MAP.md に、使い捨てなら tmp_ か _ 始まりの名前に）')

    # 3. 入口のリンク
    if 'docs/IMPLEMENTATION_MAP.md' not in docs.get(AGENTS, ''):
        errors.append('AGENTS.md から docs/IMPLEMENTATION_MAP.md へリンクしていない')

    # 4. 台帳の行が実在する（削除したら行も消す）
    for rel in ledger:
        if not (ROOT / rel).exists():
            errors.append(f'台帳に存在しないファイル: {rel}（削除済みなら docs/legacy-tools.txt の行も消す）')

    # 5. 記事台帳
    errors.extend(check_articles())

    # 6. 計測IDの割り当て
    errors.extend(check_measurement_ids())

    for e in errors:
        print(f'FAIL {e}')
    print(f'\ncheck_map: {len(errors)} errors')
    return 1 if errors else 0


if __name__ == '__main__':
    raise SystemExit(main())
