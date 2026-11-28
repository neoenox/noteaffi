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
