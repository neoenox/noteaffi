# 画像つきアフィリエイトリンク取得結果（動画制作向けUSBマイク）

取得日: 2026-11-27（JST）
使用環境: bsk scope `rakuten` / session `jnfl` / browser instance `133d3412`
取得元: 楽天アフィリエイト公式リンク作成画面 `https://affiliate.rakuten.co.jp/link/pc/item?type=item&me_id=<ME_ID>&item_id=<ITEM_ID>`
操作: 画面上の「画像とテキスト」（`label[for="view_type_picttext"]`）を選択し、textarea `#codebox` の生成 HTML をそのまま保存。リンクの推測・ID の流用はしていない。

## 結果一覧（最終成功）

| 製品 | me_id / item_id | 試行回数 | 最終成功時刻 | 画面で見た状態 | 成果物 |
|---|---|---:|---|---|---|
| Shure MV7+ | 1396221 / 10000312 | 3回目で成功 | 2026-11-27 21:45:53 | 商品パネル描画（画像とテキスト選択済み、textarea 3,268文字） | `data/mic_imagelink_MV7PLUS.html` |
| RODE NT-USB Mini | 1220240 / 10009037 | 3回目で成功 | 2026-11-27 21:46:10 | 商品パネル描画（同上、textarea 3,178文字） | `data/mic_imagelink_NTUSBMINI.html` |
| Blue Yeti | 1386625 / 10000174 | 1回目で成功 | 2026-11-27 21:45:21 | 1回目ポールでは未描画（ラベル0件・textareaなし）、6秒後に商品パネル描画（textarea 3,281文字） | `data/mic_imagelink_YETI.html` |
| Blue Yeti Nano | 1386625 / 10000173 | 1回目で成功 | 2026-11-27 21:45:35 | 1回目ポールでは未描画（ラベル0件・textareaなし）、6秒後に商品パネル描画（textarea 3,260文字） | `data/mic_imagelink_YETINANO.html` |

保存した4ファイルはいずれも UTF-8（BOM なし）で、`hb.afl.rakuten.co.jp`・`<table`・`link_type=picttext` を含み、`pc` パラメータの商品 URL が `data/mic_status.md` の各商品 URL と一致することを確認した。

## 失敗・やり直しの記録

- 2026-11-27 21:42:16〜21:42:18（MV7+ / NT-USB Mini / Yeti / Yeti Nano の初回バッチ）
  - 画面状態: bsk の `open` が「unused strict observation が必要」として拒否され、ブラウザには直前の MV7+ の商品リンク画面が残ったままだった。
  - 結果: 古い画面の textarea を読んでいたため、同じ内容の HTML を4製品分に書き出してしまったが、ブラウザ URL の確認で気付き、4ファイルすべて削除して破棄した（成果物としては未保存）。
  - 試行回数: 各1回。`/link/error` への遷移はなし。
- 2026-11-27 21:43:32〜21:45:04（MV7+ / NT-USB Mini の再取得）
  - 画面状態: 商品パネルは正常に描画され、textarea にも画像つき HTML が生成されていた。
  - 失敗原因: 抽出スクリプト側の `decodeURIComponent(v)` が HTML 内の `%`（CSS の `100%` など）で `URIError: URI malformed` を起こし、HTML を取り出せなかった（ページ側のエラーではない）。
  - 試行回数: MV7+ 10回（21:43:46〜21:44:18）、NT-USB Mini 10回（21:44:32〜21:45:04）。`/link/error` への遷移はなし。
  - 対処: 商品 URL の一致判定を `encodeURIComponent()` を使った文字列比較に変更し、21:45:46 以降に再実行して成功した。
- Yeti / Yeti Nano はページ読み込み直後の1回目ポールで未描画（ヘッダーとフッターのみ、ラベル0件）だったが、再描画待ち6秒で商品パネルが表示され、生成 HTML を取得できた。`/link/error` は発生していない。

## 注意事項

- `data/mic_imagelink_AT2020XP.html`（既存）は変更していない。
- 記事原稿（`draft/`）は変更していない。記事は公開していない。
- 操作した bsk セッションは `jnfl` のみ。他のエージェントのセッションは閉じていない。
- 取得した HTML のリンク先・トラッキング ID は公式 UI が発行したものであり、既存リンクの ID の流用・捏造はない。
