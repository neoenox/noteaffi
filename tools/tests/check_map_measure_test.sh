#!/usr/bin/env bash
# tools/check_map.py の計測ID検査（check_measurement_ids）の回帰テスト。
# 台帳と割り当て表をフィクスチャに差し替えて、壊し方ごとに落ちることを確かめる。
# 落ち方が1件でも、その行がFAILになることが目的なので、件数ではなくメッセージを見る。
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/../.."
python3 - <<'PY'
import sys, tempfile
from pathlib import Path

sys.path.insert(0, 'tools')
import article_registry, check_map

ARTICLES = (
    '| 記事 | note キー | API ID | 公開URL |\n|---|---|---|---|\n'
    '| A | `naaaaaaaaaaaa` | 111111111 | https://note.com/x/n/naaaaaaaaaaaa |\n'
    '| B | `nbbbbbbbbbbbb` | 222222222 | https://note.com/x/n/nbbbbbbbbbbbb |\n'
)

CASES = {
    '正常': ('| 系統 | 計測ID | 記事 |\n|---|---|---|\n'
             '| マイク | `mic` | `naaaaaaaaaaaa` |\n'
             '| 照明 | `light` | `nbbbbbbbbbbbb` |\n', []),
    'IDの列が違う': ('| 系統 | 計測ID | 記事 |\n|---|---|---|\n'
                     '| マイク | mic_id | `naaaaaaaaaaaa` |\n'
                     '| 照明 | `light` | `nbbbbbbbbbbbb` |\n',
                     ['2列目が計測ID（半角英数字）になっていない行']),
    'IDの重複': ('| 系統 | 計測ID | 記事 |\n|---|---|---|\n'
                 '| マイク | `mic` | `naaaaaaaaaaaa` |\n'
                 '| 照明 | `mic` | `nbbbbbbbbbbbb` |\n',
                 ['計測IDが重複している: mic']),
    '台帳に無いキー': ('| 系統 | 計測ID | 記事 |\n|---|---|---|\n'
                       '| マイク | `mic` | `naaaaaaaaaaaa`, `ncccccccccccc` |\n'
                       '| 照明 | `light` | `nbbbbbbbbbbbb` |\n',
                       ['台帳に無い記事のキー: ncccccccccccc']),
    '同じ記事が2行': ('| 系統 | 計測ID | 記事 |\n|---|---|---|\n'
                      '| マイク | `mic` | `naaaaaaaaaaaa` |\n'
                      '| 照明 | `light` | `naaaaaaaaaaaa`, `nbbbbbbbbbbbb` |\n',
                      ['記事が2つの計測IDに載っている: naaaaaaaaaaaa']),
    '紐づけ忘れ': ('| 系統 | 計測ID | 記事 |\n|---|---|---|\n'
                   '| マイク | `mic` | `naaaaaaaaaaaa` |\n',
                   ['計測IDが決まっていない記事: nbbbbbbbbbbbb']),
}

fail = 0
for name, (table, want) in CASES.items():
    with tempfile.TemporaryDirectory() as d:
        tmp = Path(d)
        (tmp / 'articles.md').write_text(ARTICLES, encoding='utf-8')
        (tmp / 'measure.md').write_text(table, encoding='utf-8')
        article_registry.ARTICLES = tmp / 'articles.md'
        check_map.MEASURE = tmp / 'measure.md'
        errors = check_map.check_measurement_ids()
    joined = '\n'.join(errors)
    missing = [w for w in want if w not in joined]
    if missing:
        print(f'FAIL {name}: 出ていない {missing} / 実際 {errors}')
        fail += 1

if fail:
    print(f'check_map_measure_test: {fail} failure(s)')
    sys.exit(1)
print('check_map_measure_test: OK')
PY
