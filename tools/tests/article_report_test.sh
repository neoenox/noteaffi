#!/usr/bin/env bash
# tools/article_report.py の回帰テスト。フィクスチャの本文で、型の集計とリンク対応表が
# 期待どおり出ること、入力不備（pc= なし・控えなし）で止まることを固定する。
# ネットワークも data/bodies も使わない（--bodies / --registry / --out-dir で差し替える）。
# 実行: bash tools/tests/article_report_test.sh
set -u

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
FAIL=0
pass() { printf '  ok   %s\n' "$*"; }
fail() { printf '  FAIL %s\n' "$*"; FAIL=$((FAIL + 1)); }

mkdir -p "$WORK/bodies" "$WORK/bad_link" "$WORK/missing" "$WORK/out" "$WORK/out_bad" "$WORK/out_missing"
REPORT="$WORK/out/article_type_report.md"
LINKS="$WORK/out/affiliate_links.md"

REG="$WORK/reg.md"
cat > "$REG" <<'EOF'
# テスト用の台帳

| 記事 | note キー | API ID | 公開URL |
|---|---|---|---|
| 記事A 結論と表がある | `n111111111111` | 111111111 | https://note.com/x/n/n111111111111 |
| 記事B 結論も表もない | `n222222222222` | 222222222 | https://note.com/x/n/n222222222222 |
EOF

LINK1='https://hb.afl.rakuten.co.jp/ichiba/aaaa.bbbb.cccc.dddd/?pc=https%3A%2F%2Fitem.rakuten.co.jp%2Fshop1%2Fitem1%2F&amp;link_type=text'
LINK2='https://hb.afl.rakuten.co.jp/ichiba/eeee.ffff.0000.1111/?pc=https%3A%2F%2Fitem.rakuten.co.jp%2Fshop2%2Fitem2%2F&amp;link_type=text'

cat > "$WORK/bodies/n111111111111.html" <<EOF
<p>（PR）テスト記事A。</p>
<h2>結論：最初に決めること</h2>
<p>価格は1,000円です（2026年11月30日時点の楽天市場の価格）。注意点はこちら。</p>
<h2>比較表</h2>
<table><tbody><tr><td>項目</td><td>値</td></tr></tbody></table>
<h2>よくある質問</h2><p>Q. テスト？</p>
<h2>まとめ</h2>
<p><a href="$LINK1">商品1</a></p>
<h2>この記事の想定読者</h2>
<h2>情報源（確認日：2026年11月30日）</h2>
<p>関連：テスト</p>
EOF

cat > "$WORK/bodies/n222222222222.html" <<EOF
<p>（PR）テスト記事B。</p>
<h2>この記事の想定読者</h2>
<p>価格は2,000円（2026年11月27日／28日時点の楽天市場の価格）。</p>
<p><a href="$LINK1">商品1</a></p>
<p><a href="$LINK2">商品2</a></p>
<h2>情報源</h2>
EOF

# 不備1: pc= の無いアフィリエイトリンク（商品URLを逆引きできない）
cat > "$WORK/bad_link/n333333333333.html" <<'EOF'
<h2>まとめ</h2>
<p><a href="https://hb.afl.rakuten.co.jp/ichiba/aaaa.bbbb.cccc.dddd/">商品1</a></p>
EOF
cat > "$WORK/reg_bad.md" <<'EOF'
| 記事C | `n333333333333` | 333333333 | https://note.com/x/n/n333333333333 |
EOF

# 不備2: 台帳にあるのに本文の控えが無い
cat > "$WORK/reg_missing.md" <<'EOF'
| 記事A | `n111111111111` | 111111111 | https://note.com/x/n/n111111111111 |
| 記事X | `n999999999999` | 999999999 | https://note.com/x/n/n999999999999 |
EOF

run() { # run <説明> <出力先> <bodies> <registry>
  python3 "$REPO/tools/article_report.py" --bodies "$3" --registry "$4" --out-dir "$2" > "$WORK/run.txt" 2>&1
  local got=$?
  printf '%s' "$got" > "$WORK/exit.txt"
  printf '  (exit %s) %s\n' "$got" "$1"
}

has() { # has <ファイル> <説明> <文字列>
  if grep -qF -- "$3" "$1"; then pass "$2"; else fail "$2（見つからない: $3）"; fi
}

run "フィクスチャで生成" "$WORK/out" "$WORK/bodies" "$REG"
[ "$(cat "$WORK/exit.txt")" = 0 ] && pass "正常系の終了コード 0" || { fail "正常系の終了コード $(cat "$WORK/exit.txt")"; sed 's/^/       /' "$WORK/run.txt" | head -6; }

has "$REPORT" "結論の集計が本文から出る" "があるのは 1/2 本"
has "$REPORT" "表組みの有無を数える" '`<table>` を使っているのは 1/2 本'
has "$REPORT" "混在した価格日を2日として数える" "11/27・11/28 が 1本"
has "$REPORT" "情報源の確認日の有無を数える" "「（確認日：…）」まで書いているのは 1/2 本"
has "$REPORT" "関連リンクの有無を数える" "「関連：」の一文があるのは 1/2 本"
has "$REPORT" "記事ごとの見出し構成を出す" "見出し: 結論：最初に決めること → 比較表"
has "$REPORT" "欠けている型の項目を名指しする" "欠け: 結論、比較表、よくある質問、まとめ、確認日、関連リンク"
has "$REPORT" "型の合計を出す" "型: 8/8（全部あり）"

has "$LINKS" "リンクの総数を数える" "リンク 3 箇所 / ユニークな商品URL 2 本"
has "$LINKS" "記事をまたぐリンクIDを数える" "**1 種が複数記事で共用**"
has "$LINKS" "共用している商品を数える" "同じ商品URLを2記事以上で使っているもの: 1 本"
has "$LINKS" "記事ごとに商品URLを出す" "https://item.rakuten.co.jp/shop1/item1/"
has "$LINKS" "計測IDが無いことを明記する" "既存リンクには計測IDが付いていない"

run "pc= の無いアフィリエイトリンク" "$WORK/out_bad" "$WORK/bad_link" "$WORK/reg_bad.md"
[ "$(cat "$WORK/exit.txt")" = 1 ] && pass "不備1の終了コード 1" || fail "不備1の終了コード $(cat "$WORK/exit.txt")（expected 1）"
grep -qF "pc= が無いアフィリエイトリンク" "$WORK/run.txt" && pass "不備1は理由を出す" || fail "不備1の理由が出ていない"

run "台帳にあるが控えが無い" "$WORK/out_missing" "$WORK/bodies" "$WORK/reg_missing.md"
[ "$(cat "$WORK/exit.txt")" = 1 ] && pass "不備2の終了コード 1" || fail "不備2の終了コード $(cat "$WORK/exit.txt")（expected 1）"
grep -qF "本文の控えが無い: n999999999999" "$WORK/run.txt" && pass "不備2は欠けているキーを出す" || fail "不備2のキーが出ていない"

echo
if [ "$FAIL" -eq 0 ]; then echo "article_report_test: ALL PASS"; exit 0; fi
echo "article_report_test: $FAIL failure(s)"; exit 1
