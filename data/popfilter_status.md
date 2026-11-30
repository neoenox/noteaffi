# ポップフィルター／ウィンドスクリーン記事 執筆ステータス（2026年11月29日）

## 成果物

- 原稿：`draft/popfilter_article.md`（新規作成）
- 確定データ：`data/products_popfilter.md`（読み取り専用、変更なし）
- 既存7記事・既存画像・既存JSONは変更していない。

## 出典（2026年11月29日確認）

価格は各楽天商品ページの `itemprop="price"`（税込）を確認した値。仕様はメーカー公式ページ／公式データシートに記載された値のみを使用した。

| 製品 | 価格（税込） | 楽天商品ページ | メーカー公式 |
|---|---|---|---|
| SHURE A7WS | 5,022円 | https://item.rakuten.co.jp/chuya-online/206055/ | https://www.shure.com/en-US/products/accessories/a7ws |
| RODE WS2 | 4,400円 | https://item.rakuten.co.jp/ikebe/696949/ | https://rode.com/en-us/products/ws2 ／ https://edge.rode.com/pdf/page/392/modules/8/ws2_datasheet.pdf |
| audio-technica AT8175 | 3,300円 | https://item.rakuten.co.jp/audio-technica/140316810/ | https://www.audio-technica.co.jp/product/AT8175 |
| RODE WS7 | 9,504円 | https://item.rakuten.co.jp/shasinyasan/0698813001293/ | https://rode.com/en-us/products/ws7 |
| SHURE A58WS-BLK | 2,420円 | https://item.rakuten.co.jp/chuya-online/205923/ | https://www.shure.com/en-US/products/accessories/a58ws |

記事末尾の「情報源」には楽天商品URLのみを記載した（メーカー公式URLは原稿に載せていない）。

## 記事に記載した確認済み値

- A7WS：SKU A7WS／対応 SM7・SM7A・SM7B／目的 ブレスノイズとウィンドノイズの低減／ブラック
- WS2：高品質フォーム／10g／110mmH×85mmW×85mmD／PodMic・Podcaster・Procaster・Broadcaster（製品ページ）／NT1-A・NT1・NT2-A にも使用可／NT1-A・NT1・NT2-A ほかデータシート記載の対応機種／プラシーヴ音によるカプセルの過負荷を防ぐ
- AT8175：型番 AT8175／JAN 4961310159184／H88×W74×D63mm／約31.1g／適応 AT2020USB-X・AT2020USB+・AT2020・AT2035・AT2050／Web配信・ボーカル・ナレーションのポップノイズ低減／公式ページに「生産完了」表示
- WS7：NTG3／スロット長最大186mm・直径19〜20mm／オープンセルフォーム＋音響透過性の人工ファー＋ゴム製ベース／後方からの風の侵入を防ぐ／「Easy to fit and remove」とのみ明記
- A58WS-BLK：SKU A58WS-BLK／対応 PGA48・PGA58・SM48・SM58・Beta 58A・565SD／ブラック／6色展開（BLK・BLU・GRA・GRN・RED・YEL）／ブレスノイズとウィンドノイズの低減

## 除外した未確認項目

公式に記載がないため記事には書いていない。

- A7WS：形状（円筒形等の明記なし）、対応マイク径、素材、装着方法、付属品
- WS2：形状、対応マイク径、装着方法、付属品
- AT8175：取り付け方法（公式は画像のみでテキスト記載なし）、形状、素材、付属品
- WS7：装着方法の詳細、寸法の数値、付属品、カラー
- A58WS-BLK：素材（メタキーワードの "foam" は仕様記載ではない）、形状、対応マイク径、装着方法、付属品

## 発売日の扱い

AT8175のみ公式ページに2022年11月26日の明記があるが、既存記事のルールに従い記事には記載していない。他4製品は公式に明記がなく、発売日に触れていない。

## リンク／画像の未反映

- 楽天アフィリエイトリンクは未挿入。各製品セクション末尾（`注意点` 段落の後、次の見出しの前）に挿入用の空行を1つ残している。URL・プレースホルダー文字列は原稿に書いていない。
- 画像行（`![...]`）は原稿にない。親が別途挿入する。
- 商品ページで確認できたIDは下記のとおり。リンク取得時に商品URLと突き合わせること。

| 製品 | shopId | itemId | me_id |
|---|---|---|---|
| A7WS | 200868 | 10295662 | 未確認 |
| WS2 | 198039 | 10143255 | 未確認 |
| AT8175 | 410120 | 10000135 | 未確認 |
| WS7 | 197116 | 10032260 | 1197116（商品ページ末尾の紹介リンクで確認） |
| A58WS-BLK | 200868 | 10239656 | 未確認 |

me_id 未確認の4製品では shopId から me_id を推測しないこと。

## その他の執筆上の判断

- タイトルに「公開情報だけで」は入れていない。
- 「実際に使った感想ですか」のような防御的なQ&Aは入れていない。冒頭で仕様と価格の比較であることを明記している。
- 楽天商品ページのキャッチコピーは仕様として転用していない。
- 体験談・使用感・主観評価は書いていない。
- 価格注記は全箇所「2026年11月29日時点の楽天市場の価格（税込）」に統一している。
- 対象はマイク本体ではなくポップフィルター／ウィンドスクリーン単体。

## 公開と読みやすさ改善（2026-11-29）

- 楽天リンク10件・画像5件を取得し、note 下書きへ `editorView.pasteHTML()` で反映して公開した。公開 key `nb5a972d0a92c`。
- 公開後、ユーザーから「文字が並んでいるだけで目が滑る」との指摘を受け、原稿を読みやすく再構成した。
  - 比較表を5行の要約リストへ変更。
  - 各製品セクションの長い段落を「価格行＋仕様の箇条書き＋太字ラベル」へ分割。
  - 「買う前に確認したいこと」を製品ごとの短い箇条書きへ分割。
  - 情報源にメーカー公式URLとデータシートURLを追加。
- 再構成版の note 本文は `draft/popfilter_note_final.html` に生成済み（`figure=5` / `img=10` / `assets=10` / 生Markdown0 / `（PR）=16`）。
- CDP での再投入・再公開は、エディタの `net::ERR_TIMED_OUT` と CDP 端点の不安定さにより未完了。公開ページは旧レイアウトのまま。
- 次回、CDP が安定した時点で `draft/popfilter_note_final.html` を `editorView.pasteHTML()` で再投入し、「一時保存」→「公開に進む」→「更新する」で反映する。

## 読みやすさ改善の反映完了（2026-11-29）

- `draft/popfilter_note_final.html` を `POST /api/v1/text_notes/draft_save?id=194051472&is_temp_saved=true` へ送信し、201 / `result:true`（`updated_at` 22:39:14 JST）。
- CDP の公開設定ページから「更新する」を実行。
- 公開ページを再取得し、新レイアウト（`価格：5,022円（…・税込）`）が2件、旧レイアウト0件、公式URLあり、`figure=11` を確認。
- ChatGPT レビューは `review/review_chatgpt_popfilter.md`、トリアージは `review/popfilter_triage.md` に保存。採用項目は出典URL追加のみ。まとめリンク誤りの指摘は `pc=` 照合で誤検知と判断。
