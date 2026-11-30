# AGENTS.md

noteaffi は「note 記事を制作・公開する作業場」で、アプリではない。原稿は `draft/`、確定データと台帳は `data/`、
AIレビュー結果は `review/`、補助スクリプトは `tools/` にある。

## 最初に読むもの

1. **[docs/IMPLEMENTATION_MAP.md](docs/IMPLEMENTATION_MAP.md)** — 何をするときにどれを使うかの正本。新しい処理を書く前にここを見る。
2. [docs/ADR/](docs/ADR/) — なぜその形なのかの決定記録。覆すときは新しい ADR を足す。
3. [data/articles.md](data/articles.md) — 記事キー・API ID・公開URLの台帳（キーと数値IDは別物）。
4. [docs/TASK_POOL.md](docs/TASK_POOL.md) — 残件と優先順位。
5. [docs/PROGRESS.md](docs/PROGRESS.md) — 何をどこまでやったか、見つかったバグ。

## 変更前後に必ず走らせるもの

```bash
bash tools/check.sh          # 構文・リンク取得テスト・本文チェック（すべて）
```

## 守ること

- **楽天アフィリエイトリンクの取得は `tools/rakuten_link.sh` だけを使う。** 旧 `get_*_scoped.sh` は削除済みで、読み替え表は実装マップにある。
- **本文は `python3 tools/validate_content.py` を通す**（既定の入力は `data/bodies/*.html`＝公開本文の控え）。 新規記事は `--strict` も通す（（PR）はリンクの外・直前）。
- 価格・型番・`me_id` を推測で埋めない。確認できた値だけを、確認日つきで `data/products_*.md` に書く。
- 公開済み記事の本文を、表記統一のためだけに書き換えない（再公開が必要になる）。変えるなら人が判断する。
- 使い捨ての調査スクリプトは `tmp_` か `_` 始まりの名前で `tools/` に置く（それ以外の新しい `.sh` / `.py` / `.js` / `.ps1` は、実装マップに載っていないと `tools/check_map.py` が FAIL する）。
- 記事を1本作ったら `data/<topic>_status.md` に「何を・いつ・どのIDで」残す。
