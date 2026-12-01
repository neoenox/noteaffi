#!/usr/bin/env bash
# このリポジトリの機械チェックをまとめて実行する唯一の入口。
# 規約の正本: docs/IMPLEMENTATION_MAP.md / 決定: docs/ADR/
#
#   bash tools/check.sh
#
# 終了コード: 0 すべて合格 / 1 失敗あり（入力が無い場合も失敗）
set -u
cd "$(dirname "${BASH_SOURCE[0]}")/.." || exit 1
FAIL=0
LOG="$(mktemp)"
trap 'rm -f "$LOG"' EXIT

note() { printf '\n== %s ==\n' "$*"; }
run() { # run <説明> <コマンド...>: 失敗したときだけ出力を見せる
  local label="$1"
  shift
  if "$@" >"$LOG" 2>&1; then
    echo "ok   $label"
  else
    printf 'FAIL %s\n' "$label"
    tail -20 "$LOG" | sed 's/^/     /'
    FAIL=$((FAIL + 1))
  fi
}

note "シェル構文"
for f in tools/*.sh tools/tests/*.sh; do
  run "$f" bash -n "$f"
done

note "Python 構文"
run "py_compile" python3 -m py_compile tools/*.py

note "リンク取得ツールの回帰テスト"
run "rakuten_link_test" bash tools/tests/rakuten_link_test.sh

note "本文の機械チェック（公開本文の控え data/bodies）"
run "validate_content" python3 tools/validate_content.py

note "本文チェック自体の回帰テスト（わざと違反させて止まるか）"
run "validate_content_test" bash tools/tests/validate_content_test.sh

note "記事の型・価格確認日のレポートとリンク対応表の回帰テスト"
run "article_report_test" bash tools/tests/article_report_test.sh

note "生成物が最新か（再生成して差分が出たら失敗）"
run "article_report_fresh_test" bash tools/tests/article_report_fresh_test.sh

note "実装マップと記事台帳のズレ"
run "check_map" python3 tools/check_map.py
run "check_map_tmp_test" bash tools/tests/check_map_tmp_test.sh
run "check_map_underscore_test" bash tools/tests/check_map_underscore_test.sh

note "価格の鮮度チェックの回帰テスト"
run "check_price_freshness_test" bash tools/tests/check_price_freshness_test.sh

note "週次記録の停滞検査の回帰テスト（日付固定・ネットワーク不要）"
run "check_funnel_staleness_test" bash tools/tests/check_funnel_staleness_test.sh

note "リンク切れ判定の分類の回帰テスト（ネットワーク不要）"
run "check_link_targets_test" bash tools/tests/check_link_targets_test.sh

note "共有商品の価格の食い違い（ネットワーク不要）"
run "price_consistency" python3 tools/check_price_consistency.py
run "check_price_consistency_test" bash tools/tests/check_price_consistency_test.sh

note "計測IDの割り当て表の読み取りの回帰テスト"
run "check_map_measure_test" bash tools/tests/check_map_measure_test.sh

note "新規記事の雛形作成の回帰テスト"
run "new_article_test" bash tools/tests/new_article_test.sh

note "公開ページと控えの突き合わせツールの回帰テスト（ネットワーク不要）"
run "check_live_bodies_test" bash tools/tests/check_live_bodies_test.sh

note "note 公開ラッパーの回帰テスト（bsk スタブ・ネットワーク不要）"
run "note_publish_test" bash tools/tests/note_publish_test.sh

note "結果"
if [ "$FAIL" -eq 0 ]; then
  echo "check: ALL PASS"
  exit 0
fi
echo "check: $FAIL failure(s)"
exit 1
