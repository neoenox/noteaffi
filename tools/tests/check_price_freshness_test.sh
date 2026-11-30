#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/../.."
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

# 1. 古い確認日は FAIL
mkdir -p "$TMP/bodies"
cat > "$TMP/bodies/a.html" <<'EOF'
<p>価格 1,000円（2026年11月1日時点）</p>
EOF
if python3 tools/check_price_freshness.py --today 2026-11-30 --days 14 "$TMP/bodies" >/dev/null 2>&1; then
  echo "FAIL: 古い確認日が検出されなかった"
  exit 1
fi

# 2. 新しい確認日は OK
cat > "$TMP/bodies/a.html" <<'EOF'
<p>価格 1,000円（2026年11月25日時点）</p>
EOF
python3 tools/check_price_freshness.py --today 2026-11-30 --days 14 "$TMP/bodies"

# 3. 確認日なしは FAIL
cat > "$TMP/bodies/b.html" <<'EOF'
<p>価格のみ</p>
EOF
if python3 tools/check_price_freshness.py --today 2026-11-30 --days 14 "$TMP/bodies" >/dev/null 2>&1; then
  echo "FAIL: 確認日なしを検出しなかった"
  exit 1
fi

# 4. 閉じ括弧つきの範囲表記（27日／28日）時点）も、2日目まで読む
rm -f "$TMP/bodies/b.html"
cat > "$TMP/bodies/a.html" <<'EOF'
<p>価格 1,000円（2026年11月27日／28日）時点</p>
EOF
out=$(python3 tools/check_price_freshness.py --today 2026-11-30 --days 14 "$TMP/bodies")
printf '%s\n' "$out" | grep -q '最新確認日 2026-11-28' \
  || { echo "FAIL: 閉じ括弧つきの範囲表記を読めていない"; printf '%s\n' "$out"; exit 1; }

echo "check_price_freshness_test: OK"