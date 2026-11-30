#!/usr/bin/env bash
# 共有商品の価格の食い違い検出を、フィクスチャで固定する（ネットワーク不要）。
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/../.."
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

LINK='<a href="https://hb.afl.rakuten.co.jp/ichiba/aaaa.bbbb.cccc.dddd/?pc=https%3A%2F%2Fitem.rakuten.co.jp%2Fshop%2Falpha%2F&amp;link_type=text">Alpha USB を楽天市場で見る</a>'

# 1. 2記事で同じ価格なら OK
mkdir -p "$TMP/same"
for art in a b; do
  cat > "$TMP/same/$art.html" <<EOF
<h3>Alpha USB（1,000円／2026年11月30日時点）</h3>
<p>$LINK</p>
EOF
done
out=$(python3 tools/check_price_consistency.py --bodies "$TMP/same")
printf '%s\n' "$out" | grep -q '比較 1' \
  || { echo "FAIL: 共有商品を比較していない"; printf '%s\n' "$out"; exit 1; }

# 2. 2記事で価格が違えば FAIL
mkdir -p "$TMP/diff"
cat > "$TMP/diff/a.html" <<EOF
<h3>Alpha USB（1,000円／2026年11月30日時点）</h3>
<p>$LINK</p>
EOF
cat > "$TMP/diff/b.html" <<EOF
<h3>Alpha USB（1,200円／2026年11月30日時点）</h3>
<p>$LINK</p>
EOF
set +e
out=$(python3 tools/check_price_consistency.py --bodies "$TMP/diff")
code=$?
set -e
[ "$code" -eq 1 ] || { echo "FAIL: 食い違いを検出しなかった（終了コード $code）"; printf '%s\n' "$out"; exit 1; }
printf '%s\n' "$out" | grep -q '1,000円' && printf '%s\n' "$out" | grep -q '1,200円' \
  || { echo "FAIL: 食い違う両方の価格を出していない"; printf '%s\n' "$out"; exit 1; }

# 3. 行の中の「商品名＋価格」でも対応が取れる
mkdir -p "$TMP/row"
cat > "$TMP/row/a.html" <<EOF
<h3>Alpha USB（9,999円／2026年11月30日時点）</h3>
<p>$LINK</p>
EOF
cat > "$TMP/row/b.html" <<EOF
<ul><li>Alpha USB ｜ 9,999円 ｜ 仕様A</li></ul>
<p>$LINK</p>
EOF
out=$(python3 tools/check_price_consistency.py --bodies "$TMP/row")
printf '%s\n' "$out" | grep -q '比較 1' \
  || { echo "FAIL: 行単位の対応が取れていない"; printf '%s\n' "$out"; exit 1; }

# 4. 1商品1価格と確定できない箇所は比較しない（推測しない）
mkdir -p "$TMP/amb"
cat > "$TMP/amb/a.html" <<EOF
<h3>Alpha USB（1,000円／2026年11月30日時点）とBeta（2,000円）</h3>
<p>$LINK<a href="https://hb.afl.rakuten.co.jp/ichiba/aaaa.bbbb.cccc.dddd/?pc=https%3A%2F%2Fitem.rakuten.co.jp%2Fshop%2Fbeta%2F&amp;link_type=text">Beta USB を楽天市場で見る</a></p>
EOF
cat > "$TMP/amb/b.html" <<EOF
<h3>Alpha USB（1,000円／2026年11月30日時点）</h3>
<p>$LINK</p>
EOF
out=$(python3 tools/check_price_consistency.py --bodies "$TMP/amb")
printf '%s\n' "$out" | grep -q '比較 0' \
  || { echo "FAIL: あいまいな箇所を比較してしまっている"; printf '%s\n' "$out"; exit 1; }

# 5. 入力が無ければ終了コード2
mkdir -p "$TMP/empty"
set +e
python3 tools/check_price_consistency.py --bodies "$TMP/empty" >/dev/null 2>&1
code=$?
set -e
[ "$code" -eq 2 ] || { echo "FAIL: 入力なしの終了コードが $code（期待 2）"; exit 1; }

echo "check_price_consistency_test: OK"
