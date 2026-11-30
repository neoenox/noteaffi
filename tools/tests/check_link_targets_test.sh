#!/usr/bin/env bash
# check_link_targets.py の分類（生存・リンク切れ・判定不能）を、HTTP を差し替えて固定する。
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/../.."

PYTHONPATH=tools python3 - <<'EOF'
import sys
import check_link_targets as m


def run(status):
    m.targets = lambda bodies: {'https://example.test/item': {'fixture'}}
    m.probe = lambda url, timeout: (url, status, '')
    sys.argv = ['check_link_targets.py']
    return m.main()


# 403・429 はアクセス制限・レート制限なので「判定不能」（2）。404・410 はリンク切れ（1）。
for status, want in [(200, 0), (301, 0), (403, 2), (429, 2), (404, 1), (410, 1), (0, 2)]:
    got = run(status)
    print(f'status={status} exit={got}')
    if got != want:
        print(f'FAIL: status={status} の終了コードが {got}（期待 {want}）', file=sys.stderr)
        raise SystemExit(1)

print('check_link_targets_test: OK')
EOF
