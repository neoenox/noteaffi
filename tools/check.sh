#!/usr/bin/env bash
# このリポジトリの機械チェックをまとめて実行する唯一の入口。
# 規約の正本: docs/IMPLEMENTATION_MAP.md / 決定: docs/ADR/
#
#   bash tools/check.sh            # 全部
#   bash tools/check.sh --quick    # 構文チェックのみ
#
# 終了コード: 0 すべて合格 / 1 失敗あり
set -u
REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO" || exit 1
FAIL=0
note() { printf '\n== %s ==\n' "$*"; }
ng() { printf 'FAIL %s\n' "$*"; FAIL=$((FAIL + 1)); }

note "シェル構文 (bash -n)"
while IFS= read -r f; do
  bash -n "$f" 2>/tmp/bashn.err || { ng "$f: $(cat /tmp/bashn.err | head -2)"; }
done < <(find tools -name '*.sh' -o -name 'rakuten_link.sh' | sort)
[ "$FAIL" -eq 0 ] && echo "ok"

note "Python 構文 (py_compile)"
python3 -m py_compile tools/*.py 2>/tmp/pyc.err || { ng "$(head -3 /tmp/pyc.err)"; }

if [ "${1:-}" = "--quick" ]; then
  note "結果"
  [ "$FAIL" -eq 0 ] && { echo "check: ALL PASS (quick)"; exit 0; }
  echo "check: $FAIL failure(s)"; exit 1
fi

note "リンク取得ツールの回帰テスト"
bash tools/tests/rakuten_link_test.sh > /tmp/rakuten_test.log 2>&1 \
  && echo "ok" || { ng "rakuten_link_test"; tail -15 /tmp/rakuten_test.log; }

note "本文の機械チェック（既存公開記事）"
python3 tools/validate_content.py || ng "validate_content (tmp/bodies_after)"

note "実装マップの到達性"
python3 tools/check_map.py || ng "check_map（実装マップと実ファイルのズレ）"

note "本文チェック自体の回帰テスト"
bash tools/tests/validate_content_test.sh > /tmp/validate_test.log 2>&1 \
  && echo "ok" || { ng "validate_content_test"; tail -20 /tmp/validate_test.log; }

note "結果"
if [ "$FAIL" -eq 0 ]; then echo "check: ALL PASS"; exit 0; fi
echo "check: $FAIL failure(s)"; exit 1
