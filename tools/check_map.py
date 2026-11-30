#!/usr/bin/env python3
"""docs/ と tools/ の整合チェック。実装マップ・旧スクリプト台帳・記事台帳を実ファイルと突き合わせる。

  1. docs/ と AGENTS.md が参照する `tools/...` が実在する（古い記述・ワイルドカードを検出）
  2. `tools/` 配下（サブディレクトリも含む）の .sh / .py / .js / .ps1 が、実装マップか
     docs/legacy-tools.txt に載っている（＝「誰も知らない新しい実装」を検出）。
     `_` 始まりも対象外にしない。例外はコードでない調査メモ・画像・ログ（`_*.txt` など）だけ
  2b. `tools/` 配下に `tmp_` 始まりを置いていない（使い捨ての置き場は `tmp/`。ここに置くと履歴に残る）
  3. AGENTS.md から実装マップへリンクしている
  4. docs/legacy-tools.txt の行が実在する（消したのに残っていれば FAIL）
  5. data/articles.md のキーと API ID が形式どおりで重複せず、data/bodies の公開本文を網羅する
  6. data/measurement_ids.md の台帳の全記事がちょうど1回だけ載っている（IDを決め忘れた記事を検出）
  7. data/funnel.md の記事別表に台帳の全記事が出ている（記事を足したのに週次記録の型へ足し忘れた分を検出）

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
FUNNEL = ROOT / 'data' / 'funnel.md'
KEY_RE = re.compile(r'`(n[0-9a-f]{12})`')
IDENT_RE = re.compile(r'[A-Za-z0-9]+')  # 楽天の計測IDは半角英数字
TOOL_GLOBS = ('tools/**/*.sh', 'tools/**/*.py', 'tools/**/*.js', 'tools/**/*.ps1')  # `**` は tools/ 直下も含む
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
    # tmp_ は 2b が専用のメッセージで落とすので、ここでは外して二重に数えない
    return sorted(p for p in set(files)
                  if '__pycache__' not in p.parts and not p.name.startswith('tmp_'))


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
    """計測IDの割り当て表（ADR 0003）が台帳と対応しているか。

    noteキーを含む行をデータ行とし、2列目を計測IDとして読む。上限個数は楽天側の話で、
    ここで強制できる数字ではない（実機で要確認）ので検査しない。
    """
    if not MEASURE.exists():
        return ['計測IDの割り当て表がない: data/measurement_ids.md']

    ledger = {row[1] for row in article_registry.rows()}
    errors: list[str] = []
    owner: dict[str, str] = {}
    idents: set[str] = set()
    for line in MEASURE.read_text(encoding='utf-8').splitlines():
        keys = KEY_RE.findall(line)
        if not keys:  # 見出し・区切り・説明文
            continue
        cells = [c.strip() for c in line.strip().strip('|').split('|')]
        ident = cells[1].strip('`') if len(cells) > 1 else ''
        if not IDENT_RE.fullmatch(ident):
            errors.append(f'2列目が計測ID（半角英数字）になっていない行: {line.strip()}')
            continue
        if ident in idents:
            errors.append(f'計測IDが重複している: {ident}（同じIDの成果は分けられない）')
        idents.add(ident)
        for key in keys:
            if key not in ledger:
                errors.append(f'台帳に無い記事のキー: {key}（{ident} の行）')
            if owner.get(key, ident) != ident:
                errors.append(f'記事が2つの計測IDに載っている: {key}（{owner[key]} と {ident}）')
            owner.setdefault(key, ident)

    for key in sorted(ledger - owner.keys()):
        errors.append(f'計測IDが決まっていない記事: {key}（data/measurement_ids.md に1行足す）')
    return errors


def check_funnel() -> list[str]:
    """週次記録の型（data/funnel.md）が台帳の全記事を含んでいるか。

    過去週の表をコピーして残す運用なので、重複は許す（載っているかだけを見る）。
    """
    if not FUNNEL.exists():
        return ['週次記録の型がない: data/funnel.md']

    ledger = {row[1] for row in article_registry.rows()}
    listed = set(KEY_RE.findall(FUNNEL.read_text(encoding='utf-8')))
    errors = [f'台帳に無い記事のキー: {key}（data/funnel.md）' for key in sorted(listed - ledger)]
    errors += [f'週次記録の型に記事が無い: {key}（data/funnel.md の記事別表に1行足す）'
               for key in sorted(ledger - listed)]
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

    # 2b. 使い捨ての置き場（tools/ に溜めない）
    for p in sorted(ROOT.glob('tools/**/tmp_*')):
        if p.is_file():
            errors.append(f'使い捨てのスクリプトは tmp/ に置く: {p.relative_to(ROOT)}'
                          '（tmp/ は .gitignore 済み。tools/ 配下の tmp_ 接頭辞は廃止）')

    # 2. ツールの網羅（実装マップ or 台帳のどちらかに載っていること）
    ledger = ledger_entries()
    listed = referenced | set(ledger)
    for p in tool_files():
        rel = str(p.relative_to(ROOT))
        if rel not in listed:
            hint = ('（`_` 始まりでも対象外にしない。使うなら docs/IMPLEMENTATION_MAP.md に載せ、'
                    '使い捨てなら tmp/ に置く。残してよいのは `_*.txt` などの調査メモ・画像・ログだけ）'
                    if p.name.startswith('_') else
                    '（使うなら docs/IMPLEMENTATION_MAP.md に、使い捨てなら tmp/ に置く）')
            errors.append(f'実装マップにも台帳にも無いツール: {rel}{hint}')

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

    # 7. 週次記録の型の網羅
    errors.extend(check_funnel())

    for e in errors:
        print(f'FAIL {e}')
    print(f'\ncheck_map: {len(errors)} errors')
    return 1 if errors else 0


if __name__ == '__main__':
    raise SystemExit(main())
