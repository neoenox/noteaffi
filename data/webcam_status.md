# Webカメラ記事 作業中メモ

- 原稿は `draft/webcam_article.md`（新規作成）。note への反映、アフィリエイトリンク取得は未実施。未公開。
- 価格・ID・仕様の確定元は `data/products_webcam.md`（2026年11月28日確認）。
- 既存記事・既存データファイルは変更していない。

## 確定済みの価格・商品（2026年11月28日時点の楽天市場）

| 製品 | 価格（税込） | ショップ | shopId | itemId | me_id |
|---|---|---|---|---|---|
| Logicool C920n | 8,360円 | ロジクール 公式ストア | 386625 | 10000181 | 未確認 |
| Anker PowerConf C200 | 8,990円 | アンカー・ダイレクト楽天市場店 | 294713 | 10001044 | 未確認 |
| Logicool Brio 500（C940GR） | 17,800円 | ロジクール 公式ストア | 386625 | 10000491 | 未確認 |
| Elgato Facecam MK.2 | 18,670円 | コジマ楽天市場店 | 270903 | 11695063 | 未確認 |
| サンワサプライ CMS-V52S | 25,054円 | コジマ楽天市場店 | 270903 | 11103626 | 未確認 |

## 記事に含めない未確認項目

- me_id：5製品すべて未確認。shopIdからの推測はしない。
- 体験談・使用感・主観評価、楽天アフィリエイトURLは原稿に含まない。
- 各製品セクション末尾にはリンク挿入用の空行を1行残し、URL・プレースホルダー文字列は書いていない。

## 画像準備完了・リンク取得は保留（2026-11-29）

- 製品画像5枚を楽天商品ページの `og:image` から取得し、目視で製品一致を確認済み。
  - `images/WEBCAM_C920N.jpg`（650×650）
  - `images/WEBCAM_C200.jpg`（1250×1250）
  - `images/WEBCAM_BRIO500.jpg`（650×650）
  - `images/WEBCAM_FACECAMMK2.jpg`（800×800）
  - `images/WEBCAM_CMSV52S.jpg`（800×800）
- 楽天アフィリエイトは CDP `9224` で未ログイン（SSO 画面へリダイレクト）。テキストリンク5件＋画像つきリンク5件は未取得。
- ログイン後に CDP で公式 UI からリンクを取得し、`pc=` を `data/products_webcam.md` の商品URLと照合してから原稿へ反映する。
- 原稿・note 下書き・公開は未実施。

## 公開完了（2026-11-29）

- 楽天アフィリエイトへログイン後、CDP からテキストリンク5件（`data/webcam_link_*.json`）と画像つきリンク5件（`data/webcam_imagelink_*.html`）を取得。`pc=` を全件デコードし、`data/products_webcam.md` の商品URLと一致することを確認。
- 原稿に（PR）付きテキストリンク10件（製品5＋まとめ5）と画像5行を反映。note アセット画像5件を取得し、`draft/webcam_note_final.html` を生成（`figure=10` / `assets=10` / 生Markdown0 / `（PR）=15`）。
- note 下書き（draft ID `194040801`）に `editorView.pasteHTML()` で本文を投入し、文字数カウンタ356・`a=20` / `fig=10` / `assets=10` / `（PR）=15` を確認後、保存・公開。
- 公開 key `ned69433ec6c4`。URL: https://note.com/moral_toucan8133/n/ned69433ec6c4
- 公開ページを HTTP 検証：HTTP 200、タイトル「配信・Web会議向けのWebカメラ5選｜価格と仕様で比べてみた｜モラリスト」、`figure=11`、`hb.afl=30`、`（PR）=30`。

## AIレビューと修正（2026-11-29）

- ChatGPT レビューを CDP で実行し、`review/review_chatgpt_webcam.md`（7,019 bytes）に保存。判定「大幅修正」。
- `review/webcam_triage.md` を作成。採用したのは「出典URLの明示」のみ。まとめリンク誤りの指摘は、`pc=` デコードで5件すべて商品URL一致を確認し誤検知と判断。
- 原稿・note 本文・公開済み記事へ情報源セクション（5製品の楽天商品URL）を追加し、「更新する」で再公開。
- 再検証：公開ページに情報源あり、`figure=11`、`hb.afl=30`、`（PR）=30`。


## 補足：merge で失われていたローカル作業記録（復元）

以下は 5410661 側にのみ存在し、merge 時に remote 版を採用したことで落ちていた節を復元したもの。

## 原稿の点検・修正（2026-11-28、Linux 環境／ブラウザなし）

- 数値・出典を `data/products_webcam.md` と突き合わせ：価格5件・主要スペックに不一致なし。
- 修正した箇所（`draft/webcam_article.md`）：
  - 裏付けのない「ロングセラーモデル」「定番」の表現を削除。
  - 「PC側のポート形状と変換アダプタの有無を確認しておくと安心です」→ 事実ベースの記述に変更。同梱ケーブルの有無は公式記載がないため書かない。
  - 「仕様上は十分です」→「候補になります」に緩和。
  - 見出しの価格表記を他記事と同じ形式（見出しは製品名のみ、直後に価格＋確認日の文）に統一。区切り線 `---` を削除。
  - 「**こんな人向け**：…に向いています。」→「向いている人：…」に統一し、各製品に「注意点」を追加（既存の確定データの範囲のみ）。
  - 「情報源（確認日：2026年11月28日）」セクションを追加（楽天商品ページ5件）。
- 未解決：`data/products_webcam.md` にメーカー公式ページの URL が記録されていないため、情報源は楽天商品ページのみ。公式URLの追記が必要。
- 未実施（ブラウザ必須）：me_id の確認とアフィリエイトリンク取得（（PR）表記も同時に必要）、note 下書き作成、AIレビュー、公開。

## 情報源の追記と定型文の削減（2026-11-28）

- メーカー公式ページの URL を特定し、`data/products_webcam.md` と原稿の「情報源」に追記した。
  - Logicool C920n: https://www.logicool.co.jp/ja-jp/shop/p/hd-pro-webcam-c920n
  - Anker PowerConf C200: https://www.ankerjapan.com/products/a3369
  - Logicool Brio 500: https://www.logicool.co.jp/ja-jp/shop/p/brio-500-webcam
  - Elgato Facecam MK.2: https://www.elgato.com/ww/ja/p/facecam-mk2 ／ 技術仕様 https://help.elgato.com/hc/en-us/articles/24162700661517-Elgato-Facecam-MK-2-Technical-Specifications
  - サンワサプライ CMS-V52S: https://www.sanwa.co.jp/product/syohin?code=CMS-V52S
- 原稿から削除：各製品の「向いている人：」（比較表の同欄と重複）、まとめの5連「〜なら」構文を書き換え、価格注記の二重括弧を「（2026年11月28日時点の楽天市場、税込）」に短縮。

## アフィリエイトリンク取得と原稿への挿入（2026-11-29、Linux／クラウドブラウザ）

- 楽天アフィリエイト（ログイン済み）で5製品のリンクを取得し、`data/webcam_link_<製品>.json` に `linkUrl` / `html` / `pictUrl` / `pictHtml` を保存した（C920N / C200 / BRIO500 / FACECAMMK2 / CMSV52S）。
- 5件とも `pc=` が `data/products_webcam.md` の楽天URLと一致することを確認（推測・ID流用なし）。
- me_id をリンク作成画面のURLから確認し、`data/products_webcam.md` と本ファイルの表に記録した（C920n/Brio 500: 1386625、C200: 1294713、Facecam MK.2/CMS-V52S: 1270903）。
- `draft/webcam_article.md` の各製品セクション末尾（注意点の直後）に「（PR）[製品名 を楽天市場で見る](リンク)」を1本ずつ挿入。挿入後：リンク5件／（PR）5件／二重（PR）0件／`pc=` 全件一致。
- 未実施：note 下書き作成（note 未ログインのため）、AIレビュー、公開。

