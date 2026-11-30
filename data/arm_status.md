# マイクアーム／ブームアーム記事 作業中メモ

- 原稿は `draft/arm_article.md`（新規作成）。note への反映、画像、アフィリエイトリンクは未実施。未公開。
- 価格・ID・仕様の確定元は `data/products_arm.md`（2026年11月28日確認）。原稿はこのファイルに記載された数値のみを使用。
- 既存記事・既存データファイルは変更していない。

## 確定済みの価格・商品（2026年11月28日時点の楽天市場）

| 製品 | 価格（税込） | ショップ | shopId | itemId | me_id |
|---|---|---|---|---|---|
| RODE PSA1+（PSA1+ ブラック） | 19,080円 | 楽天ビック | 269553 | 13657725 | 未確認 |
| audio-technica AT8700J | 9,460円 | オーディオテクニカ公式楽天市場店 | 410120 | 10000171 | 未確認 |
| Logicool G COMPASS ブロードキャスト ブームアーム（G-BA-CMP） | 16,000円 | ロジクール 公式ストア | 386625 | 10000604 | 未確認 |
| サンワサプライ 100-MCST001 | 6,280円 | サンワダイレクト楽天市場店 | 195715 | 10105323 | 未確認 |
| Elgato Wave Mic Arm Pro（10AAT9901 / ブラック） | 26,380円 | 楽天ビック | 269553 | 15581551 | 未確認 |

## 出典

- RODE PSA1+：メーカー公式製品ページ https://rode.com/en-us/products/psa1-plus ／ 公式データシート PDF https://edge.rode.com/pdf/page/357/modules/1258/RODE_PSA1PLUS_DATASHEET2.pdf ／ 楽天商品ページ https://item.rakuten.co.jp/biccamera/0698813006991/ （価格はページ内 JSON の `price: 19080` と「19,080円(税込)」表示）
- audio-technica AT8700J：メーカー公式ページ https://www.audio-technica.co.jp/product/AT8700J ／ 楽天商品ページ https://item.rakuten.co.jp/audio-technica/140500600/ （`itemprop="price" content="9460"`）
- Logicool G COMPASS：メーカー公式製品ページ https://gaming.logicool.co.jp/ja-jp/shop/p/compass-premium-broadcast-boom-arm ／ 公式仕様ページ https://support.logi.com/hc/ja/articles/14162308452247-%E4%BB%95%E6%A7%98-Compass ／ 楽天商品ページ https://item.rakuten.co.jp/logicool/g-ba-cmp/ （`itemprop="price" content="16000"`）
- サンワサプライ 100-MCST001：メーカー公式ページ https://direct.sanwa.co.jp/ItemPage/100-MCST001 ／ 楽天商品ページ https://item.rakuten.co.jp/sanwadirect/100-mcst001/ （`itemprop="price" content="6280"`）
- Elgato Wave Mic Arm Pro：メーカー公式製品ページ https://www.elgato.com/ww/en/p/wave-mic-arm-pro-black ／ 公式技術仕様 https://help.elgato.com/hc/en-us/articles/30688035037837-Elgato-Wave-Mic-Arm-Pro-Technical-Specifications ／ 楽天商品ページ https://item.rakuten.co.jp/biccamera/0840006690764/ （ページ内 JSON の `price: 26380` と「(税込)」表示）

楽天の商品ページのキャッチコピーは仕様として転用していない。COMPASS の最大水平リーチ32インチと最大保持重量2.4lbsは公式がインチ・ポンド表記のため換算せず記載。

## 記事に含めない未確認項目

- 発売日：AT8700Jのみ公式明記あり（ブラック2021年07月09日／ホワイト2023年06月16日）が、既存ルールにより記事には書かない。ほか4製品は公式明記なし。
- AT8700Jの素材：公式ページに明記なし。
- COMPASSのクランプ可能天板厚：公式ページ・公式仕様ページに数値明記なし。比較表・買う前に確認したいこと・FAQのいずれにも書かない。
- サンワのグロメット可能厚：公式ページ内で「商品特長」は10〜45mm、「FAQ」は10〜40mmと記載が分かれるため確定値を扱わない。クランプ可能厚10〜55mmのみ記載。
- me_id：5製品すべて未確認。shopIdからの推測はしない。
- 体験談・使用感・主観評価、楽天アフィリエイトURLは原稿に含まない。画像は5製品分を掲載（下記「画像の取得と目視確認」を参照）。

## リンク・画像の未反映

- アフィリエイトリンク（me_id / item_id 付きURL）は未取得。各製品セクション末尾にはリンク挿入用の空行を1行残しており、URL・プレースホルダー文字列は書いていない。
- 商品URL、shopId、itemIdは `data/products_arm.md` に記録済み。リンク取得後に突き合わせて挿入する。既存リンクの ID プレフィックスを流用して商品URLだけ差し替えたリンクは作らない。
- 画像は5製品分を取得・目視確認し、各製品見出し直後に `![...](images/ARM_*.jpg)` を挿入済み。まとめにもCTAリンクは書いていない。

## 原稿の構成

タイトル＋導入（仕様と価格の比較であることを明記）＋想定読者＋比較表＋5製品セクション（価格・主要スペック・向いている人・注意点）＋買う前に確認したいこと＋よくある質問＋まとめ＋情報源。
「実際に使った感想ですか」のような防御的なQ&Aは入れていない。

## 楽天リンク取得失敗（2026-11-28 21:11 JST）

- `tools/get_arm_link_scoped.sh` / `tools/get_arm_imagelink_scoped.sh` を作成し、PSA1+ のテキストリンク取得を試行。
- 楽天アフィリエイトのリンク作成画面で Vue アプリがマウントせず、`label.btn=0` / `textarea=0` のまま45回（約4分30秒）ポーリングして `RENDER_FAIL`。
- ArmLinker も JS の `ERR_CONNECTION_RESET`（`app.530457f1.js` / `index.d8eca948.js`）を報告しており、公式 UI からのリンク発行が現在不能。
- リンクを推測・捏造しないため、アフィリエイトリンクなしのまま note 下書き作成は行わない。記事は未公開。

## リンク未取得（画像は取得済み／2026-11-28 21:11 JST）

- アフィリエイトリンク：楽天公式 UI の JS が `ERR_CONNECTION_RESET` でマウントせず、取得不可。`data/arm_link_*.json` / `data/arm_imagelink_*.html` は0件。
- 画像：`images/ARM_*.jpg` 5枚を取得・目視確認し、原稿の各製品見出し直後に挿入済み（下記セクション参照）。
- 原稿：`draft/arm_article.md` は画像5枚を反映済み。リンク未取得のため note 下書きは作成していない。
- 判定：**公開不可**。リンクと画像が揃うまで公開しない。

## 画像の取得と目視確認（2026-11-28 21:32 JST）

楽天商品ページの `image.rakuten.co.jp/<shop>/cabinet/...jpg` をクエリなし（`?fitin=` 等を外す）で取得。各1枚を開いて製品本体を確認し、ロゴ／バナー／別商品の候補は差し替えた。

| ファイル | 取得元 | 目視確認 |
|---|---|---|
| images/ARM_PSA1.jpg | https://image.rakuten.co.jp/biccamera/cabinet/product/6784/00000009743050_a01.jpg | RODE PSA1+ のアーム本体。変更なし |
| images/ARM_AT8700J.jpg | https://image.rakuten.co.jp/audio-technica/cabinet/09095523/09543918/imgrc0095629192.jpg | 当初の imgrc0096469422.jpg は横長のバリエーション写真だったため差し替え。AT8700J のアーム本体を確認 |
| images/ARM_COMPASS.jpg | https://image.rakuten.co.jp/logicool/cabinet/white/g-ba-cmp.jpg | 当初の g-ba-cmp_1.jpg は人物写真、`expl/` 配下はショップロゴ入りだったため差し替え。COMPASS のアーム本体を確認 |
| images/ARM_MCST001.jpg | https://image.rakuten.co.jp/sanwadirect/cabinet/1/wf/100-mcst001_wf.jpg | 当初の rank2026 画像はランキングバナー、番号付き画像は説明スライドだったため差し替え。100-MCST001 のアーム本体を確認 |
| images/ARM_WAVEPRO.jpg | https://image.rakuten.co.jp/biccamera/cabinet/product/10843/00000013381045_a01.jpg | Wave Mic Arm Pro のアーム本体（マイクは淡色のイラスト）。変更なし |

- 原稿の数値・文章は変更していない。加えたのは各製品見出し直後の画像行5行のみ。
- 接続できなかった画像はなし。5枚すべて取得できたため、未取得理由の記録は不要。
- 画像はローカル `images/` に保存。note へのアップロード・添付は未実施。

## リンク取得の再開と中断（2026-11-28 21:43 JST）

- PSA1+ と AT8700J のテキストリンクを取得成功（`data/arm_link_PSA1PLUS.json` / `data/arm_link_AT8700J.json`、いずれも `pc=` が商品URLと一致）。
- COMPASS は `RENDER_FAIL`（45回ポーリング）の後、単独再試行でも `operation_settling` が解消せず `OPEN_FAIL`。`bsk cooperate sync --settle` をオープン前に入れても改善しなかった。
- 未取得：COMPASS / MCST001 / WAVEPRO のテキストリンク3件と、画像つきリンク5件。
- 現状：**テキストリンク2/10、画像5枚反映済み、未公開**。推測リンクは作らない。
- ブラウザ／拡張を再接続後に残り8件を取得し、原稿へ挿入してから note 下書き→AIレビュー→公開へ再開する。

## リンク取得の進捗（2026-11-28 21:58 JST）

- 再開後に COMPASS / WAVEPRO のテキストリンクを取得し、`pc=` 一致を確認。テキストリンクは4/5件（PSA1+ / AT8700J / COMPASS / WAVEPRO）。
- MCST001 は `RENDER_FAIL attempts=45` で未取得。画像つきリンク5件は取得中。
- 画像5枚は原稿へ反映済み。note 下書きは未作成、記事は未公開。

## 画像つきリンク取得の中断（2026-11-28 22:22 JST）

- テキストリンクは5/5件すべて取得済み（`data/arm_link_*.json`、`pc=` 一致確認済み）。
- 画像つきリンクは2/5件（PSA1PLUS / AT8700J）。未取得は COMPASS / MCST001 / WAVEPRO。
- `133d3412` の接続が切れ、残りを取得できない。現在接続中の `ea25c8f9` は楽天アフィリエイトに未ログインで SSO 画面にリダイレクトされる。
- 推測リンクは作らず、**未公開**。133d3412 の再接続後に残り3件を取得してから note 下書き→AIレビュー→公開へ再開する。

## 停止（bsk CLI消失）

- `~/.local/bin/bsk.exe` が見つからず、`find C:/Users/neoen -maxdepth 4` でも bsk バイナリなし。ブラウザ操作・楽天リンク取得・note 反映・公開が不能。
- ループを停止。現状（テキスト5/5、画像つき2/5、画像5枚反映済み、未公開）で保留。
- bsk を再インストール／復元してから残り3件の画像つきリンクを取得し、note 下書き→AIレビュー→公開へ再開する。

## 公開完了（2026-11-29 17:02 JST）
- note key `naa6b0cd87405`（API ID `194026932`）を公開。URL: https://note.com/moral_toucan8133/n/naa6b0cd87405 （タイトル「動画撮影向けのマイクアーム／ブームアーム5選｜価格と仕様で比べてみた｜モラリスト」）。
- AIレビューは `review/review_chatgpt_arm.md`、トリアージは `review/arm_triage.md`。採用指摘（比較基準の混在、重量条件の定義差、向いている人の飛躍、冒頭の効果表現、AT8700Jの生産完了）を原稿へ反映済み。
- 画像つきリンク3件（COMPASS / MCST001 / WAVEPRO）は取得できなかったため、**テキストリンクのみ**で公開。画像は note アセットへ5枚アップロードし、アイキャッチ＋各製品に配置（カード画像なし）。
- 公開ページ実測: アフィリエイトアンカー10件（各製品2件ずつ: セクション＋まとめ）、figure img 5枚、（PR）11回、h2 11件。5製品の `pc=` はすべて `data/products_arm.md` の商品URLと一致。
- `draft/arm_article.md` に10件のテキストリンクを反映し、`draft/arm_note_body.html` を生成して `draft_save` に POST（201 / `result:true`）。タイトルも `name` で保存。
- 次記事候補の Webカメラ記事は、アフィリエイトリンク・画像が未取得で保留。note 作業は CDP 9224 で継続可能だが、楽天アフィリエイトへのログインが必要。

## 公開後の修正（2026-11-29 17:07 JST）
- 比較表の見出しを「重量条件・メーカー表記」から「主要スペック」へ戻した。重量条件の定義差は表の後ろの文章で説明しており、列見出しが重量だけを表すわけではないため。
- 冒頭に標準のアフィリエイト開示文（「この記事には楽天アフィリエイトのリンクが入っています…読者の方の購入価格や手続きが変わることはありません…」）を追加。
- `draft/arm_article.md` → `draft/arm_note_body.html` を再生成し、`draft_save`（201）→ 公開設定画面の「更新する」で公開済み記事へ反映。
- 再検証: 旧見出し0／新見出しあり／開示文あり、アンカー10・画像5・（PR）11 は維持。
