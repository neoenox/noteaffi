# Webカメラ記事 作業中メモ

- 原稿は `draft/webcam_article.md`（新規作成）。note への反映、アフィリエイトリンク取得は未実施。未公開。
- 価格・ID・仕様の確定元は `data/products_webcam.md`（2026年11月28日確認）。
- 既存記事・既存データファイルは変更していない。

## 確定済みの価格・商品（2026年11月28日時点の楽天市場）

| 製品 | 価格（税込） | ショップ | shopId | itemId | me_id |
|---|---|---|---|---|---|
| Logicool C920n | 8,360円 | ロジクール 公式ストア | 386625 | 10000181 | 1386625 |
| Anker PowerConf C200 | 8,990円 | アンカー・ダイレクト楽天市場店 | 294713 | 10001044 | 1294713 |
| Logicool Brio 500（C940GR） | 17,800円 | ロジクール 公式ストア | 386625 | 10000491 | 1386625 |
| Elgato Facecam MK.2 | 18,670円 | コジマ楽天市場店 | 270903 | 11695063 | 1270903 |
| サンワサプライ CMS-V52S | 25,054円 | コジマ楽天市場店 | 270903 | 11103626 | 1270903 |

## 記事に含めない未確認項目

- me_id：5製品すべて未確認。shopIdからの推測はしない。
- 体験談・使用感・主観評価、楽天アフィリエイトURLは原稿に含まない。
- 各製品セクション末尾にはリンク挿入用の空行を1行残し、URL・プレースホルダー文字列は書いていない。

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
