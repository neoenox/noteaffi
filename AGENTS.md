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

## 実行環境（ブラウザ・ログイン）

- **note はログイン済み。** アカウントは「モラリスト」（`moral_toucan8133`）。note への反映は Freebuff の
  クラウドブラウザのログイン済みタブから行う。最終確認は 2026-11-30（13記事の `draft_save` と公開更新が
  すべて 200 で完了）。
- **作業を始めるたびに「ログインしていますか」と人に聞かない。** 聞くのは、ログイン画面・別アカウント・
  401/403 が実際に画面に出たときだけ。そのときも「ログインしてください」ではなく、何が表示されているかを伝える。
- クラウドワークスペースのシェルにはブラウザが無い（`bsk`・`chrome` とも無し、CDP も応答しない）。
  そのため楽天アフィリエイトのリンク取得は、ログイン済みブラウザのある環境で実行する。クラウドブラウザでの
  楽天アフィリエイトのログイン状態は未確認（note とは別のセッション）。

## 守ること

- **楽天アフィリエイトリンクの取得は `tools/rakuten_link.sh` だけを使う。** 旧 `get_*_scoped.sh` は削除済みで、読み替え表は実装マップにある。
- **本文は `python3 tools/validate_content.py` を通す**（既定の入力は `data/bodies/*.html`＝公開本文の控え）。 新規記事は `--strict` も通す（（PR）はリンクの外・直前）。
- 価格・型番・`me_id` を推測で埋めない。確認できた値だけを、確認日つきで `data/products_*.md` に書く。
- 公開済み記事の本文を、表記統一のためだけに書き換えない（再公開が必要になる）。変えるなら人が判断する。
- 使い捨ての調査スクリプトは `tmp/` に置く（配下は `.gitignore` 済みなので履歴を汚さない）。`tools/` 直下の `tmp_` 接頭辞は廃止し、`tools/check_map.py` が FAIL にする。`_` 始まりも対象外にはならない（`check_map.py` はサブディレクトリも含めてコードを台帳と突き合わせる）。残してよいのはコードでない調査メモ・画像・ログ（`_*.txt` など）だけ。
- 新しい `.sh` / `.py` / `.js` / `.ps1` を `tools/` に置くときは実装マップに1行足す（載っていないと `tools/check_map.py` が FAIL する）。
- 記事を1本作ったら `data/<topic>_status.md` に「何を・いつ・どのIDで」残す。見出しは `tools/new_article.py` が作る雛形（`STATUS_HEADINGS`）に合わせる。既存10本の見出しは書き換えない。
- **note へ反映したら `python3 tools/check_live_bodies.py` を通す**（公開ページと `data/bodies` の控えを突き合わせる）。控えが実物とずれると、以後の機械チェックが見当違いの文章を検査し続ける。
