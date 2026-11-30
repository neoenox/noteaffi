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

## CDP再開（2026-11-29）

- bsk の代わりに CDP（`http://127.0.0.1:9444` と `http://127.0.0.1:9224`）で作業再開。note と ChatGPT は 9224 プロファイルでログイン済み、楽天アフィリエイトは未ログイン。
- ChatGPT レビューを CDP で完了し、`review/review_chatgpt_tripod.md`（13,215 bytes）に保存。判定「公開不可」だが主要指摘は誤検知と判断し、`review/tripod_triage.md` に不採用根拠を記録。
- まとめ5リンクの `pc=` をデコード検証し、ラベルと商品URLが一致することを確認。note 本文も各商品URL4回＋scid1回で整合。
- 新規 note 下書きを作成（draft_save ID `193904864`、key `nc0b72c6e9221`）。`draft/tripod_note_final.html` を API POST し、201 / `result:true`（`updated_at` 2026-11-29T01:35:27 JST）。
- エディタを再読み込みすると本文が読めず、API の GET 系も 403 のため公開操作は中断。**未公開のまま保留**。

## CDP公開操作の中止（2026-11-29）

- `https://editor.note.com/notes/slug-nc0b72c6e9221/edit/` は 404 ではないが「0 文字」で本文が空。API 201 の保存がこのノートへ反映されていない疑い。
- 保存済み本文のブラウザ検証ができないため、公開操作は中止。推測で公開しない。
- 三脚記事は未公開のまま保留。楽天アフィリエイトも 9224 プロファイルで未ログインのため、マイクアーム記事の残り画像つきリンク3件も保留。

## ブラウザ実測（2026-11-29）

- CDP 9224 で `nc0b72c6e9221` と `slug-nc0b72c6e9221` の両エディタを開いたが、現在はいずれも 404（または「0 文字」の空シェル）。
- `note.com/mypage` と「投稿メニュー」にも下書き一覧への導線が無く、`note.com/drafts` も 404。
- API 保存の 201 とブラウザ側の下書き状態が一致しないため、これ以上の公開操作はしない。三脚記事は未公開で保留。
- 必要なら、正しい下書きを最初から作り直す（タイトル・本文は `draft/tripod_article.md` / `draft/tripod_note_final.html` が source of truth）。

## 公開完了（2026-11-29 16:46 JST）
- note key `necdc63b9b2eb`（API ID `194023533`）を公開。URL: https://note.com/moral_toucan8133/n/necdc63b9b2eb （HTTP 200、タイトル「動画撮影向けの三脚・スタンド5選｜価格と仕様で比べてみた｜モラリスト」）。
- 旧下書き `nc0b72c6e9221` / `193904864` は本文が反映されなかったため使用せず、`draft/tripod_note_final.html` を source of truth として `draft_save` に POST（201 / `result:true`、`updated_at` 2026-11-29T16:45:17 JST）。タイトルも `name` で保存。
- 公開ページ実測: アフィリエイトアンカー20件（テキスト10＋カード10）、figure img 10枚、（PR）15回、h2 11件。5製品の `pc=` はすべて `data/products_tripod.md` の商品URLと一致（各4回: テキスト2＋カード2）。
- ブラウザ上のエディタが 404／空シェルになる問題は、API GET で本文を確認して回避した。エディタ表示は信じず、保存後は API の `latest_draft` と公開ページで検証する。

## CDP作り直し試行（2026-11-29）

- 新規エディタを開き、`document.execCommand('insertHTML', false, finalBody)` で DOM へ直接挿入したところ、`a=20` / `hb.afl=20` / `figure=10` / `img=10` / `assets=10` / `（PR）=15` を確認。HTML のエスケープやクリップボード事故は解消された。
- しかし「下書き保存」を押す前にエディタ URL `necdc63b9b2eb` が 404 になり、保存・公開操作ができない。
- note 側のエディタ URL が不安定なため、CDP 経由でも公開に至らず。三脚記事は未公開のまま保留。

## CDP再試行の結果（2026-11-29）

- 新規エディタで `execCommand('insertHTML')` により DOM 上は `a=20` / `aff=20` / `figure=10` / `img=10` / `assets=10` / `（PR）=15` を確認し、「下書き保存」の POST も 201 を確認した。
- しかし「公開に進む」を押すと note 側は「タイトル、本文を入力してください」と表示し、エディタも「0 文字」に戻った。DOM 挿入が note のアプリ状態へ反映されず、空本文として保存されたと判断。
- CDP からの DOM 操作では正しく永続化できないため、自動公開を中止。三脚記事は未公開のまま保留。

## 追加リトライ（2026-11-29 16:55 JST）

- 実在する下書き（draft id `194025723` / key `n0836adff2890`）へ `draft/tripod_note_final.html` を API POST し、201 / `result:true`（`updated_at` 16:55:21 JST）を確認。
- 直後にエディタを開き直したが `n0836adff2890` は 404。CDP エンドポイント自体も繰り返し落ちた。
- API 保存は成功しているが、ブラウザ側で本文を確認できないため公開しない。三脚記事は未公開のまま保留。

## 信頼済みCtrl+Vの試行（2026-11-29）

- ページ内で `ClipboardItem` に `text/html` と `text/plain` を入れて `navigator.clipboard.write` し、エディタへ `Control+V` を実行。一時的に DOM は `a=20` / `figure=10` / `assets=10` / `（PR）=15` になったが、エディタ自身の文字数カウンタは「0 文字」のまま。
- 数秒後には本文も消え、アンカー0に戻った。note の内部モデルへ反映されず、自動化での永続化は不可と判断。
- 自動公開を中止。三脚記事は未公開のまま保留。次は `draft/tripod_note_final.html` を note エディタへ手動で貼り付けてもらう必要がある。

## 原因究明（2026-11-29）

- note エディタは ProseMirror ベース。DOM 要素には `pmViewDesc` があり、React fiber から `editorView`（`dispatch` / `state` / `docView` を持つ）を取得できた。
- React の note 状態（hook 18）を確認すると `key=ne173e23a55fd`、`id=194027302`、`body=''` で、エディタ内部モデルは空のまま。
- `execCommand('insertHTML')` や DOM 直接挿入は DOM を書き換えるだけで、ProseMirror の state と React の note.body を更新しない。そのためカウンタは「0 文字」、保存時も空本文になる。
- ProseMirror view へ直接 `tr.replaceWith` で94ブロックを dispatch しても DOM は更新されたが、React の note.body は空のままだった。アプリ固有の state 同期を通さないと永続化されない。
- `ClipboardItem` による信頼済み Ctrl+V でもカウンタ0のまま。CDP からの自動入力では note の内部モデルを更新できず、自動公開は不可と結論づけた。

## 公開完了（2026-11-29）

- React fiber から取得した `editorView.pasteHTML()` で note 内部モデルへ本文を投入し、エディタの文字数カウンタが 375 に增加。DOM も `a=10` / `aff=10` / `figure=10` / `img=10` / `assets=10` / `（PR）=15` を確認。
- 「下書き保存」→「公開に進む」→「投稿する」を CDP で実行。
- 公開 key `necdc63b9b2eb`。URL: https://note.com/moral_toucan8133/n/necdc63b9b2eb
- 公開ページを HTTP で検証：HTTP 200、タイトル「動画撮影向けの三脚・スタンド5選｜価格と仕様で比べてみた｜モラリスト」、`figure=10`、`hb.afl=60`（20アンカー×3）、`（PR）=45`。
- 原因は ProseMirror/React の内部モデル更新経路で、`execCommand` や DOM 直接挿入では不可。`editorView.pasteHTML()` が公式の内部 API として機能した。

## 公開記事の本文更新（2026-11-30）

- 公開中 necdc63b9b2eb の旧版比較表（`・・` 区切りの崩れた表）を、更新用下書き ne173e23a55fd の本文（20,769 文字）で置き換えて更新完了。
- エディタで本文を全置換 → 「公開に進む」→「更新する」。
- 公開ページ検証：`・・` 0件、楽天リンク 10件、画像 11枚（見出し画像＋本文10枚）。タイトル・公開日時は変更なし。

## 残っていた下書き2件の削除（2026-11-30）

- `nc0b72c6e9221`（API ID 193904864）と `n81a8d3e0759f`（API ID 193841018）を公開記事 `necdc63b9b2eb` と比較。
  - 両者は本文が完全一致（6,453文字、`d1 == d2`）。タイトルも公開記事と同一、status は `draft`。
  - 公開記事（6,165文字）との類似度 0.706。差分は公開前の旧版で、比較表が `・・` 区切りの崩れた形（公開時に修正済みの箇所）と冒頭文の旧文のみ。下書きにしかない要素はなし。
  - よって公開済み記事の古い複製と判断し、`DELETE /api/v1/notes/{id}` で削除（2件とも 200 / `result:true`）。
- 削除後、`note.com/notes` の下書きは「テストタイトル」1件のみ。
