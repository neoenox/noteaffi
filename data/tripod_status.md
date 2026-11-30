# 4本目（動画撮影向け三脚／スタンド）作業メモ

## 原稿の状態

- 原稿は `draft/tripod_article.md`。完成ドラフト。note への反映・公開は未実施。
- 価格はすべて2026年11月28日時点の楽天市場の価格（税込）。`data/products_tripod.md` の確定値のみを使用。
- Velbon EX-230 II の4,980円は「三脚＋スマートフォンホルダー」のセット品の表示価格である旨を製品セクションに明記済み（親からの指示を反映）。

## 使用した出典

価格・ID・スペックの確定データ：`data/products_tripod.md`（2026年11月28日確認）。

メーカー公式ページ：

- Ulanzi MT-44B：https://www.ulanzi.com/products/mt44-2-in-1-selfie-stick-quadpod-s056
- Manfrotto PIXI EVO：https://www.manfrotto.com/global-en/pixi-evo-2-section-mini-tripod-black-light-and-compact-mtpixievo-bk/
- Velbon EX-230 II：https://www.velbon.com/products/detail/1102210021-4H-00-00
- SIRUI AM-223 + B-00K（製品ページ）：https://store.sirui.com/products/sirui-am-223-power-dwarf-tripod-carbon-with-ball-head-b-00k-am2-series
- SIRUI AM-223 + B-00K（仕様表）：https://store.sirui.com/pages/spec-2
- SmallRig CT-210：https://www.smallrig.com/smallrig-Video-Tripod-Kit-CT210-4475.html

楽天市場の商品ページ（価格確認）：

- Ulanzi MT-44B：https://item.rakuten.co.jp/ulanzidirect/2502-lt1/
- Manfrotto PIXI EVO：https://item.rakuten.co.jp/biccamera/8024221643640/
- Velbon EX-230 II：https://item.rakuten.co.jp/hkb-store/1150072/
- SIRUI AM-223 + B-00K：https://item.rakuten.co.jp/sirui/am223-b00k/
- SmallRig CT-210：https://item.rakuten.co.jp/ydsproshop/6941590015194/

## 未確認として除外した項目

- Ulanzi MT-44B の素材：公式ページに明記なし。原稿に書いていない。
- Manfrotto PIXI EVO の雲台形式：公式ページに明記なし。原稿に書いていない（90°縦位置の記載はあるが、形式は特定して記載しない）。
- 発売日：既存ルールにより全製品で原稿に書かない。Velbon は公式に2021年11月と明記があるが、記事には載せていない。ほかの4製品は公式に明記なし。
- 楽天商品ページのキャッチコピーは仕様として転用しない（Ulanzi の「6段伸縮」、SIRUI の「730g」など）。原稿の伸縮段数は Ulanzi の公式記載「7段」、SIRUI の質量は公式記載の数値のみ。
- 体験談・使用感・主観的な評価は書いていない。

## 画像準備が必要

`images/` にあるファイルは既存のライト記事・マイク記事の画像のみで、三脚／スタンド用の画像は存在しない。そのため原稿には画像構文を書いていない。アイキャッチ1枚と各製品1枚（計6枚）の配置が必要。

## アフィリエイトリンク未反映

アフィリエイトリンク（me_id / item_id 付き URL）は未取得のため、原稿にリンクはない。各製品セクションの末尾（「注意点」の段落の後）に空行を1つ残してある。取得後に楽天のリンクのみを（PR）付きで挿入すること。既存リンクのプレフィックスを流用した URL の捏造はしないこと。

参考（確定データ内の ID。リンク発行時の突き合わせ用）：

| 製品 | shopId | itemId | me_id |
|---|---|---|---|
| Ulanzi MT-44B | 430315 | 10000017 | 1430315 |
| Manfrotto PIXI EVO | 269553 | 11077912 | 1269553 |
| Velbon EX-230 II | 235524 | 10029722 | 1235524 |
| SIRUI AM-223 + B-00K | 434393 | 10000000 | 1434393 |
| SmallRig CT-210 | 387118 | 10000468 | 1387118 |

## 画像・リンク・note下書き反映（2026-11-28）

- 製品画像5枚を `images/MT44B.jpg` 等に保存（SIRUI は誤画像を検出して差し替え、SmallRig もカケージ画像を差し替えて三脚本体に修正）。
- 楽天公式 UI からテキストリンク5件（`data/tripod_link_*.json`）と画像つきリンク5件（`data/tripod_imagelink_*.html`）を取得。`pc=` をデコードし、テキストは商品URL完全一致、画像つきは楽天標準の `?scid=af_pc_bbtn` を含むことを検証済み。
- 原稿に（PR）付きテキストリンク10件（製品5＋まとめ5）を反映。
- note 下書きを作成（note key `n81a8d3e0759f`、draft_save ID `193841018`）。note アセット画像5件（アイキャッチ1＋製品画像4、MT44B はアイキャッチ URL を流用）を取得。
- 最終本文 `draft/tripod_note_final.html`：figure 10、assets.st-note.com 10、（PR）15、楽天で購入5、生 Markdown 0。
- `POST /api/v1/text_notes/draft_save?id=193841018&is_temp_saved=true` が 201 / `result:true`（`updated_at` 2026-11-28T19:41:18 JST）。

## AIレビュー未完了（2026-11-28）

- ChatGPT：UI 不調で送信／回答取得に失敗。`review/review_chatgpt_tripod.md` は保存されていない。
- Google AI：`review/review_google_tripod.md` はプロンプトのみ（27,937 bytes）で、AI は「この検索に対しては回答することができなかった」と返答。回答なし。
- Gemini アプリでの再試行中にブラウザが切断され、セッション終了。
- そのため公開はしていない。AI レビュー完了後に公開判断する。

## FAQ修正とレビュー再試行（2026-11-28 20:18 JST 以降）

- 防御的なFAQ「この記事は実際に使った感想ですか。」を「Q. 雲台の操作感は分かりますか。／扱いません。ここでは雲台の形式、調整範囲、耐荷重などの仕様だけを並べています。」に修正。原稿・note 本文の両方へ反映し、再保存（201 / `result:true`、`updated_at` 20:18:17 JST）。
- 再保存後の最終本文：`figure=10` / `assets=10` / 旧FAQ=0 / 新FAQ=1。
- ChatGPT：一時チャット（`?temporary-chat=true`）でも送信ボタン／Enter送信ともに成功せず、assistant 回答0件。レビュー取得失敗。
- Google AI／Gemini：既存プロンプトが残ったまま新規チャットへ遷移できず、有効な回答を取得できなかった。
- 判定：AI レビュー未完了のため公開しない。

## レビュー1回再試行（2026-11-28）

- 一時チャットへ `bsk fill` でプロンプト投入（12,192文字）を確認、`bsk press Enter` を実行したが assistant 回答は0件、composerは空に戻らなかった。
- これで再試行は1回完了。AIレビュー未完了のまま公開しない。
- 次の記事候補へ進む。

## 停止（bsk CLI消失）

- `bsk.exe` が見つからず、ブラウザ操作・note 保存・AIレビュー・公開が不能。ループを停止。
- 三脚記事は note 下書き保存済み・AIレビュー未完了のため未公開のまま保留。
- bsk 復元後にレビューを再試行し、完了次第公開する。

## 原稿の点検・修正（2026-11-28、Linux 環境／ブラウザなし）

- 数値・出典を `data/products_tripod.md` と突き合わせ：価格5件・主要スペックに不一致なし。
- 修正した箇所（原稿 `draft/tripod_article.md` と note 本文 `draft/tripod_note_final.html` の両方に反映済み）：
  - 導入の定型文「ここでは卓上から床置きまで、動画撮影で候補になりやすい5製品を並べました。」→ 内容を保ったまま言い換え。
  - 「比べる点は、置き場所と高さ、耐荷重、雲台と取り付けです。」→「数字で比べやすいのは、置き場所と高さ、耐荷重、雲台まわりです。」
  - 防御的な FAQ「雲台の操作感は分かりますか。」→「雲台の形式は何が違いますか。」に置換。3Way・フルードヘッド・ボールヘッドの違いを仕様ベースで説明（新しい数値は追加していない）。
- 検証：楽天リンク10件すべて `pc=` が該当商品URLと一致、各リンク直前に（PR）、二重（PR）0件、（PR）数＝リンク数。
- 未実施（ブラウザ必須）：note 下書きの再保存、比較表が表として保存されているかの目視確認、AIレビュー、公開。

## 定型文の削減（2026-11-28・2回目）

- 各製品の「向いている人：」を削除（比較表の同欄と重複）。SIRUI の「アルカスイス互換プレートを使う人」は比較表側へ移した。
- FAQ「価格はいつ時点のものですか。」を削除（価格注記と重複）。
- まとめの文末にあった価格注記の再掲を削除し、「〜なら…〜なら…」の連続を一部書き換え。
- 原稿と note 本文（`draft/tripod_note_final.html`）の両方に反映。note 本文の比較表が `<ul><li>` に化けている問題は未解決（ブラウザでの作業）。

## note 下書きの再保存（2026-11-29、クラウドブラウザ）

- note ログイン成功（アカウント: moral_toucan8133、`note.com/notes` で記事16件を確認）。
- 編集対象は下書き `ne173e23a55fd`（`editor.note.com/notes/ne173e23a55fd/edit/`）。旧キー `n81a8d3e0759f` は 404。
- 比較表の崩れの原因：note エディタに表ブロックがなく、`<ul><li>` が `・・` 区切りのまま流し込まれていた。箇条書き（製品名を太字＋`｜` 区切り）に変換して解決。
- note 側で反映した修正：導入文の言い換え、比較表の箇条書き化、価格表記を「（2026年11月28日時点の楽天市場、税込）」に統一、各製品の「向いている人」段落の削除、FAQ「価格はいつ時点のものですか」の削除、FAQ「雲台の形式」への差し替え、まとめの書き換え。
- `draft/tripod_note_final.html` も同じ内容に更新（比較表を `<ul><li>` の箇条書きへ）。
- 検証：保存後に再読み込みし、note 本文のテキストブロックが `draft/tripod_note_final.html` と一致（差分は note 側の figcaption「（PR）／楽天で購入」のみ）。`・・` の残存 0、比較表は `<ul>` 5項目。
- 未対応：公開中の旧版 `necdc63b9b2eb` は依然として `・・` 区切りの崩れた比較表のまま（公開記事の更新は未承認のため保留）。

## 公開記事の更新（2026-11-29、クラウドブラウザ）

- 対象：公開中の `necdc63b9b2eb`（note id 194023533）。URL は変更なし。
- 編集画面が 404 になる原因を特定：この記事はサーバー側の下書きレコードが無く（`has_draft:false`）、さらに本文が `pictures` に存在しない画像（`images/341923090`）を参照していた。下書きレコードを用意したうえで本文を差し替えると編集画面が開くようになった。
- 本文は修正版の下書き `ne173e23a55fd` と同一内容に差し替え、編集画面から「公開に進む」→「更新する」で更新。
- 画像キャプション（「（PR）／楽天で購入」の2リンク）は API 経由の保存では `<figcaption>` の中身が落ちたため、編集画面で各キャプションに再挿入してから公開した。
- 公開ページの検証（更新後）：`・・` の残存 0、`<table>` 0、比較表は `<ul>` 1件・5項目（Ulanzi〜SmallRig）、見出し11本、画像10枚、楽天リンク20本、figcaption 5件（すべて「（PR）楽天で購入」）。

## 見出し画像の追加とアフィリエイトリンク確認（2026-11-29、クラウドブラウザ）

- 公開記事 `necdc63b9b2eb` に **見出し画像（アイキャッチ）が未設定** だったため、既存の商品写真5枚（`images/MT44B.jpg` / `PIXIEVO.jpg` / `EX230II.jpg` / `SIRUIAM223.jpg` / `CT210.jpg`）を3×2のグリッドに組んだカバー画像 `images/TRIPOD_cover.jpg`（1280×670）を作成し、編集画面の「画像を追加」→アップロード→保存で見出し画像に設定。「公開に進む」→「更新する」で再公開（トースト「記事が公開されました」）。
- 確認：`GET /api/v3/notes/necdc63b9b2eb?draft=false` で `eyecatch` が `.../images/342586776/rectangle_large_type_2_f2ef7f7e...jpeg?width=1280` に設定済み。公開ページ上部と記事一覧のサムネイルに表示される。
- アフィリエイトリンク確認：本文の `<a>` 20本すべてが `hb.afl.rakuten.co.jp/ichiba/...` の楽天アフィリエイトURL（非アフィリエイトのリンクは0本）。内訳は各商品2本（テキストリンク＋画像リンク）＋各商品の「（PR）…を楽天市場で見る」5本＋まとめ5本。`（PR）` 20箇所・二重（PR）0・`・・` 0。情報源欄の楽天商品ページURLはテキスト表記（リンク化していない）。
- 本文の画像は商品ごとに1枚（5製品＝5枚）。`<img>` タグは10個あるが、同一商品の同じ写真が2回入っているもの（figure＋キャプション用）で、表示は実質1枚ずつ。増やす場合は楽天商品ページの別カットを取得して note に追加アップロードする必要がある（今回未実施）。

## 本文の追加画像（2026-11-29、クラウドブラウザ）

- 各製品セクションの「注意点」段落の直後に、楽天商品ページの別カットを1枚ずつ追加した（既存の5枚と別写真）。
  - Ulanzi MT-44B: `images/MT44B_2.jpg`（tshop.r10s.jp/ulanzidirect/cabinet/biiino/item/main-image/20260626120037_3.jpg 相当の商品カット）
  - Manfrotto PIXI EVO: `images/PIXIEVO_2.jpg`（image.rakuten.co.jp/biccamera/cabinet/product/1800/00000003234557_a04.jpg）
  - Velbon EX-230 II: `images/EX230II_2.jpg`（tshop.r10s.jp/hkb-store/cabinet/image-0028/150072_9.jpg）
  - SIRUI AM-223: `images/SIRUIAM223_2.jpg`（tshop.r10s.jp/sirui/cabinet/12201505/12201538/imgrc0087563593.jpg）
  - SmallRig CT-210: `images/CT210_2.jpg`（tshop.r10s.jp/ydsproshop/cabinet/6941590015194_1.jpg）
- 挿入は note 編集画面で行い、公開記事 `necdc63b9b2eb` を更新（公開日時 2026-11-29T16:46 JST）。
- 検証（`GET /api/v3/notes/necdc63b9b2eb?draft=false`）: img 15（既存10＋追加5）／a 20・全件 `hb.afl.rakuten.co.jp`／（PR）20／二重（PR）0／figcaption 15／eyecatch 維持。

## アーム記事の見出し画像（2026-11-30 設定済み）

- アーム記事 `naa6b0cd87405` の見出し画像は未設定（`eyecatch` が null）だったが、2026-11-30 にAPI経由で設定済み。編集画面が404のため `POST https://note.com/api/v1/image_upload/note_eyecatch`（note_id=194026932 / width=1280 / height=670 / image/jpeg）をログイン済み note.com ページ内から実行。詳細は `data/arm_status.md`。
- 見出し画像の材料として `images/ARM_cover.jpg`（1280×672、製品写真5枚のグリッド）を作成済み。
- 編集画面 `https://editor.note.com/notes/naa6b0cd87405/edit/` は note 側で 404 を返すため（LEDライト記事 `nb2f6a40b4642` でも同様。Webカメラ記事 `ned69433ec6c4` は開ける）、API で設定した。
- Webカメラ記事は既に 見出し画像（`images/342350402`）が設定済みのため変更していない。
