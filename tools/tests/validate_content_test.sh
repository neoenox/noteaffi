#!/usr/bin/env bash
# tools/validate_content.py の回帰テスト。わざと規約違反の本文を作り、チェックが止めることを確認する。
# 実行: bash tools/tests/validate_content_test.sh
set -u

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
FAIL=0
pass() { printf '  ok   %s\n' "$*"; }
fail() { printf '  FAIL %s\n' "$*"; FAIL=$((FAIL + 1)); }

AFF='https://hb.afl.rakuten.co.jp/ichiba/aaaa.bbbb.cccc.dddd/?pc=https%3A%2F%2Fitem.rakuten.co.jp%2Fshop%2Fitem%2F&link_type=text&ut=x'

# 正常な本文
cat > "$WORK/good.html" <<EOF
<h2>比較</h2><p>（PR）<a href="$AFF">商品A を楽天市場で見る</a></p><figure><img src="a.jpg" alt="商品Aの商品画像（楽天市場）"></figure>
EOF

# alt なし
sed 's/ alt="[^"]*"//' "$WORK/good.html" > "$WORK/no_alt.html"
# 直リンク
sed "s#href=\"$AFF\"#href=\"https://item.rakuten.co.jp/shop/item/\"#" "$WORK/good.html" > "$WORK/direct.html"
# （PR）なし
sed 's/（PR）//' "$WORK/good.html" > "$WORK/no_pr.html"
# 二重（PR）
sed 's/（PR）/（PR）（PR）/' "$WORK/good.html" > "$WORK/dup_pr.html"
# 見出しレベルの飛び
printf '<h2>見出し</h2><h4>飛んだ見出し</h4><p>（PR）<a href="%s">商品A</a></p>\n' "$AFF" > "$WORK/heading_skip.html"
# h1 が本文にある
printf '<h1>タイトル</h1><h2>見出し</h2><p>（PR）<a href="%s">商品A</a></p>\n' "$AFF" > "$WORK/h1.html"
# strict だけが止める（ラベル内（PR））
printf '<h2>見出し</h2><p><a href="%s">商品A を楽天市場で見る（PR）</a></p>\n' "$AFF" > "$WORK/label_pr.html"
# リンクの中身が空（文字も alt も無い）
printf '<h2>見出し</h2><p>（PR）<a href="%s"></a></p>\n' "$AFF" > "$WORK/empty_label.html"

expect() { # expect <期待終了コード> <説明> <引数...>
  local want="$1" desc="$2"; shift 2
  python3 "$REPO/tools/validate_content.py" "$@" > "$WORK/out.txt" 2>&1
  local got=$?
  if [ "$got" -eq "$want" ]; then pass "$desc (exit $got)"; else
    fail "$desc: exit $got (expected $want)"; sed 's/^/       /' "$WORK/out.txt" | head -5
  fi
}

echo "1) 正常な本文は通す"
expect 0 "good.html" "$WORK/good.html"

echo "2) 規約違反は止める"
expect 1 "alt なし"          "$WORK/no_alt.html"
expect 1 "楽天への直リンク"  "$WORK/direct.html"
expect 1 "（PR）なし"        "$WORK/no_pr.html"
expect 1 "（PR）（PR）"      "$WORK/dup_pr.html"
expect 1 "見出しレベルの飛び" "$WORK/heading_skip.html"
expect 1 "本文の h1"         "$WORK/h1.html"
expect 1 "空のリンク"        "$WORK/empty_label.html"

echo "3) 既存記事は strict で止まり、default では通る（表記統一の残件を可視化）"
expect 0 "label_pr.html default" "$WORK/label_pr.html"
expect 1 "label_pr.html strict"  --strict "$WORK/label_pr.html"

echo "4) 引数なしの既定入力（data/bodies）は合格する"
( cd "$REPO" && python3 tools/validate_content.py > "$WORK/all.txt" 2>&1 )
[ $? -eq 0 ] && pass "data/bodies 全13本" || { fail "既存本文が違反を出した"; tail -5 "$WORK/all.txt" | sed 's/^/       /'; }

echo
if [ "$FAIL" -eq 0 ]; then echo "validate_content_test: ALL PASS"; exit 0; fi
echo "validate_content_test: $FAIL failure(s)"; exit 1
