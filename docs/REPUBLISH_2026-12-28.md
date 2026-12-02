# 2026-12-28 高単価4本の再公開シート

作成: 2026-12-01（読み取りのみ。本文・台帳は変更していない）

読んだ正本: `docs/STRATEGY.md` §7、`docs/ADR/0003-measurement-ids.md`、`data/articles.md`、
`data/measurement_ids.md`、`data/affiliate_links.md`（`tools/article_report.py` の生成物）、
`data/products.md`、`data/products_mic.md`、`data/products_webcam.md`、`data/tripod_link_report.md`、
`data/mic_status.md`、`data/drafts/2026-11-30/APPLY.md`、`data/funnel.md`、`data/bodies/*.html`。

このシートは手順だけを持つ。商品の価格・仕様の正本は各 `data/products_*.md`、記事とURLの正本は
`data/articles.md`、計測IDの割り当ての正本は `data/measurement_ids.md`。

## 0. 前提: 計測IDを作って1本通す（人の作業・15分）

`tools/rakuten_link.sh` に `--sc2id <計測ID>` を足した。計測IDは楽天のリンク作成画面で選ぶもので、
取得したURLに後付けして作らない（形式が未検証のため）。スクリプトは画面で選んだあと、生成物に
そのIDが入ったことを確認し、入っていなければ **exit 1 で止まる**（IDなしのリンクを黙って返さない）。

この節は「IDがゼロの状態から、1商品ぶん取得が通るまで」の15分だけを持つ。
IDの文字列の正本は `data/measurement_ids.md`（食い違ったら台帳が勝つ）。取得コマンドは §4。
ブラウザの無い環境では実行できない（ADR 0003 の「未実施」はここ）。

### 0-1. IDを作る（8分）

作る場所: <https://affiliate.rakuten.co.jp/user/sites>（半角英数字、上限20個）。
**名前は台帳の2列目をそのまま入力する**（表記を変えない。`data/measurement_ids.md`）。

| 順 | 系統 | ID | 何のため |
|---:|---|---|---|
| 1 | マイク・ポップフィルター | `mic` | ポップフィルター記事（12/28 以降は残り2本ぶん） |
| 2 | モニターヘッドホン | `moni` | ヘッドホン記事 |
| 3 | Webカメラ | `cam` | Webカメラ記事（キャプチャーは 12/28 に記事IDへ移す） |
| 4 | 三脚・マイクアーム | `support` | 2本 |
| 5 | LEDライト | `light` | 1本 |
| 6 | 外付けSSD | `storage` | 1本 |
| 7 | 買い方・予算（横断） | `howto` | 2本 |
| 8 | モバイルモニター5選 | `n68dfb8b64bd7` | 記事ID（12/28 から） |
| 9 | Switch2 キャプチャーボード5選 | `naa7760fa42f8` | 記事ID（12/28 から） |
| 10 | USBマイク5選 | `n848f9365bfc8` | 記事ID（12/28 から） |
| 11 | USBオーディオインターフェース5選 | `n9cf3aecd1bd3` | 記事ID（12/28 から） |

- **`disp` は作らない。** 12/28 にモニター記事が記事IDへ移ると空になり、使う場面が無い。
- 11個で残り9枠。上限が20でないと分かったら `data/measurement_ids.md` の末尾を直す。

### 0-2. 1本通す（5分）

me_id と item_id の両方が確認済みなのは Yeti だけなので、これで通す（§4 の該当行）。

```bash
bash tools/rakuten_link.sh --kind text --scope miclink --name YETI \
  --me 1386625 --item 10000174 --sc2id n848f9365bfc8 \
  --expected https://item.rakuten.co.jp/logicool/bm400bk/
jq -r .url data/miclink_text_YETI.json   # sc2id=n848f9365bfc8 が入っていること
```

- 合格: exit 0、ログ（`tools/_miclink/` の `miclink_YETI.log`）に `RESULT OK`、`jq` のURLに `sc2id=n848f9365bfc8`。
- `SC2ID OK` の行は**画像リンクのときだけ**出る（テキストはURLで見る）。

### 0-3. 記録（2分）

下の表に追記する。作成日と結果はここにだけ書く（台帳は割り当てのまま）。

| 日付 | 作ったID | 実機1本 | 結果・メモ |
|---|---|---|---|
| （未実施） | 0 | — | — |

### 0-4. 止まったとき

- **名前が文字数で弾かれる** → IDを短く作り直さない（ADR 0003「noteキーをそのまま」が崩れる）。
  上限の文字数をここに書いて、台帳をどうするかを決めてから進む。
- **計測IDの選択肢が無い / `RESULT SC2ID_FAIL`** → 画面の作りが違う。スクリーンショットとログの
  `RESULT` 行をこの節に貼る（IDなしのリンクを受け取らない側で止まる）。
- **`RESULT OPEN_FAIL` や `LINK_FAIL` が続く** → 楽天のログイン切れ。ID以前の問題。

## 1. 順序と日付

`docs/STRATEGY.md` §7.3 のとおり固定。**12/28 より前倒ししない**（11/30 から4週間は基準値を取る期間）。

| 順 | 記事 | note キー | 系統（現行ID） | 現行アンカー数 |
|---:|---|---|---|---:|
| 1 | モバイルモニター5選 | `n68dfb8b64bd7` | `disp` | 5 |
| 2 | Switch2 キャプチャーボード5選 | `naa7760fa42f8` | `cam` | 5 |
| 3 | USBマイク5選 | `n848f9365bfc8` | `mic` | 20 |
| 4 | USBオーディオインターフェース5選 | `n9cf3aecd1bd3` | `mic` | 20 |

アンカー数は `data/affiliate_links.md` の実測（記事ごとにリンク数が違うのは画像リンクの有無）。
再公開のときも**この本数を変えない**（増減すると比較条件が変わる）。20本の2記事は
「商品テキスト1＋画像2＋まとめ1」×5 で作られている。

## 2. 記事ごとの商品URL・me_id・item_id

`me_id` は店舗ID（`tools/rakuten_link.sh` の `--me`）、`item_id` は商品ID（`--item`）。
**どちらも推測で埋めない**（`AGENTS.md`）。空欄は商品ページの「お気に入りに追加」リンクの `iid`、
または楽天アフィリエイトのリンク作成画面で商品URLから開いた商品の表示で確認してから埋める。

### 2-1. モバイルモニター5選 `n68dfb8b64bd7`

| # | 商品 | 商品URL（`data/products.md`） | me_id | item_id |
|---:|---|---|---|---|
| 1 | ASUS ProArt PA169CDV | https://item.rakuten.co.jp/biccamera/4711081710585/ | 1269553（確認済） | |
| 2 | LG gram +view 16MR70 | https://item.rakuten.co.jp/biccamera/4989027024670/ | 1269553（確認済） | |
| 3 | ASUS ZenScreen GO MB16AWP | https://item.rakuten.co.jp/asus-store/a940tre/ | | |
| 4 | Lenovo ThinkVision M14d | https://item.rakuten.co.jp/nanos-sr/4571591755687/ | | |
| 5 | JAPANNEXT JN-MD-IPS156U | https://item.rakuten.co.jp/japannext/4589511169797/ | | |

### 2-2. Switch2 キャプチャーボード5選 `naa7760fa42f8`

| # | 商品 | 商品URL | me_id | item_id |
|---:|---|---|---|---|
| 1 | AVerMedia StreamLine MINI+ GC311G2 | https://item.rakuten.co.jp/biccamera/4711289505761/ | 1269553（確認済） | |
| 2 | Elgato Game Capture Neo | https://item.rakuten.co.jp/book/18883543/ | | |
| 3 | AVerMedia LIVE GAMER EXTREME 3 GC551G2 | https://item.rakuten.co.jp/ksdenki/4711289500124/ | | |
| 4 | Elgato Game Capture 4K S | https://item.rakuten.co.jp/biccamera/0840440406815/ | 1269553（確認済） | |
| 5 | AVerMedia Live Gamer ULTRA S GC553Pro | https://item.rakuten.co.jp/biccamera/4711289505129/ | 1269553（確認済） | |

### 2-3. USBマイク5選 `n848f9365bfc8`

| # | 商品 | 商品URL（`data/products_mic.md`） | me_id | item_id |
|---:|---|---|---|---|
| 1 | audio-technica AT2020USB-XP | https://item.rakuten.co.jp/audio-technica/140316451/ | 1410120（換算） | 10000194 |
| 2 | Shure MV7+ | https://item.rakuten.co.jp/shure-store/r042406791816/ | 1396221（換算） | 10000312 |
| 3 | RODE NT-USB Mini | https://item.rakuten.co.jp/sunmuse/rode-nt-usbm/ | 1220240（換算） | 10009037 |
| 4 | Logicool G Blue Yeti | https://item.rakuten.co.jp/logicool/bm400bk/ | 1386625（確認済） | 10000174 |
| 5 | Logicool G Blue Yeti Nano | https://item.rakuten.co.jp/logicool/bm300sg/ | 1386625（確認済） | |

`data/products_mic.md` の5番目は FIFINE K678 だが、公開本文が使っているのは Yeti Nano（`data/mic_status.md`）。
K678 の item_id は今回使わない。

### 2-4. USBオーディオインターフェース5選 `n9cf3aecd1bd3`

| # | 商品 | 商品URL | me_id | item_id |
|---:|---|---|---|---|
| 1 | Shure MVX2U | https://item.rakuten.co.jp/marks/shure-mvx2u-a/ | | |
| 2 | RODE AI-1 | https://item.rakuten.co.jp/vision-stores/nllhvnmsb47rygf3bzx4uyzime/ | | |
| 3 | Yamaha UR12MK3 B | https://item.rakuten.co.jp/marks/yamaha-ur12mk3b-a/ | | |
| 4 | Focusrite Scarlett Solo | https://item.rakuten.co.jp/key-shibuya/focusrite-scarlett-solo-gen4/ | | |
| 5 | audio-technica AT-UMX3 | https://item.rakuten.co.jp/audio-technica/380320390/ | 1410120（換算） | |

- 「確認済」= 取得記録に `me_id` が残っている（biccamera は `data/tripod_link_report.md` と画像リンクの `hgb`、
  logicool は `data/products_webcam.md`「リンク作成画面で確認」）。
- 「換算」= `data/products_mic.md` の換算値（shopId の先頭に 1）。**推測であって確認ではない**ので、
  使う前にリンク作成画面で店舗名と一致することを見る。
- 4記事20商品のうち、`item_id` が記録で確定しているのは4商品（AT2020USB-XP・MV7+・NT-USB Mini・Yeti）。
  残り16商品と、`me_id` が無い8店舗（asus-store / nanos-sr / japannext / book / ksdenki / marks /
  vision-stores / key-shibuya）は、リンク作成の前に確認して `data/products_*.md` に書く。
  キャプチャーとモニターには `data/products_<topic>.md` が無いので、必要なら新規に作る。

## 3. 新しい記事単位の計測ID（案）

ADR 0003 決定2「noteキーをそのままIDにする」に従う。12/28 の再公開時に
`data/measurement_ids.md` の**系統の行から外して「比較用の記事ID」節へ移す**（コピーしない。
同じキーが2行に出ると `python3 tools/check_map.py` が FAIL する）。

| 記事 | いま | 12/28 以降のID | 残る系統IDの担当 |
|---|---|---|---|
| モバイルモニター5選 | `disp` | `n68dfb8b64bd7` | `disp` は空になる |
| Switch2 キャプチャーボード5選 | `cam` | `naa7760fa42f8` | `cam` は Webカメラ `ned69433ec6c4` のみ |
| USBマイク5選 | `mic` | `n848f9365bfc8` | `mic` は ポップフィルター `nb5a972d0a92c` と オーディオIF `n9cf3aecd1bd3` |
| USBオーディオIF5選 | `mic` | `n9cf3aecd1bd3` | 〃 |

- 4本すべてを1日で切り替えると、`mic` の成果が残り2本に薄まる。**記事を1本公開するごとに1行だけ移す**。
- 移したら `data/funnel.md` §2 の計測ID別表にも行を足す（同ファイルの注記どおり）。
- noteキーは半角英数字なので `check_map.py` の書式は通る。楽天側の文字数制限は未確認（§0）。

## 4. `tools/rakuten_link.sh` の実行コマンド

前提: `bsk` とログイン済みブラウザが要る（クラウドシェルには無い）。note とは別セッションなので、
楽天アフィリエイトのログイン状態は実行前に画面で確認する。

```bash
# 形（1商品1回。--scope は記事ごとに分ける。記事の識別子ではない）
bash tools/rakuten_link.sh --kind text \
  --scope disp --name PA169CDV \
  --me 1269553 --item <ITEM_ID> --sc2id <計測ID> \
  --expected https://item.rakuten.co.jp/biccamera/4711081710585/
# → 出力 data/disp_text_PA169CDV.json
# --sc2id を付けたときの合格は「exit 0」かつURLに sc2id=（画像はログの `SC2ID OK` も）。
# 計測IDが生成物に入らなければ exit 1（SC2ID_FAIL）で、出力ファイルは残らない。
```

`--kind image` も同じ引数で実行すると `data/disp_image_PA169CDV.html`（HTML断片）が出る。
20本の2記事（マイク・オーディオIF）は本文に画像リンクがあるので text と image の両方が要る。
5本の2記事（モニター・キャプチャー）は text だけで足りる。

実行順（モニターの例。他も同じ):

```bash
bash tools/rakuten_link.sh --kind text --scope disp --name PA169CDV   --me 1269553 --item <ITEM_ID> --sc2id n68dfb8b64bd7 --expected https://item.rakuten.co.jp/biccamera/4711081710585/
bash tools/rakuten_link.sh --kind text --scope disp --name 16MR70     --me 1269553 --item <ITEM_ID> --sc2id n68dfb8b64bd7 --expected https://item.rakuten.co.jp/biccamera/4989027024670/
bash tools/rakuten_link.sh --kind text --scope disp --name MB16AWP    --me <ME_ID> --item <ITEM_ID> --sc2id n68dfb8b64bd7 --expected https://item.rakuten.co.jp/asus-store/a940tre/
bash tools/rakuten_link.sh --kind text --scope disp --name M14D       --me <ME_ID> --item <ITEM_ID> --sc2id n68dfb8b64bd7 --expected https://item.rakuten.co.jp/nanos-sr/4571591755687/
bash tools/rakuten_link.sh --kind text --scope disp --name IPS156U    --me <ME_ID> --item <ITEM_ID> --sc2id n68dfb8b64bd7 --expected https://item.rakuten.co.jp/japannext/4589511169797/
```

```bash
# キャプチャー（scope cam。ただし cam は Webカメラ記事と衝突するので cap などに変える）
bash tools/rakuten_link.sh --kind text --scope cap --name GC311G2   --me 1269553 --item <ITEM_ID> --sc2id naa7760fa42f8 --expected https://item.rakuten.co.jp/biccamera/4711289505761/
bash tools/rakuten_link.sh --kind text --scope cap --name GCNEO     --me <ME_ID> --item <ITEM_ID> --sc2id naa7760fa42f8 --expected https://item.rakuten.co.jp/book/18883543/
bash tools/rakuten_link.sh --kind text --scope cap --name GC551G2   --me <ME_ID> --item <ITEM_ID> --sc2id naa7760fa42f8 --expected https://item.rakuten.co.jp/ksdenki/4711289500124/
bash tools/rakuten_link.sh --kind text --scope cap --name GC4KS     --me 1269553 --item <ITEM_ID> --sc2id naa7760fa42f8 --expected https://item.rakuten.co.jp/biccamera/0840440406815/
bash tools/rakuten_link.sh --kind text --scope cap --name GC553PRO  --me 1269553 --item <ITEM_ID> --sc2id naa7760fa42f8 --expected https://item.rakuten.co.jp/biccamera/4711289505129/
```

```bash
# USBマイク（scope miclink。text と image の2回ずつ）
bash tools/rakuten_link.sh --kind text  --scope miclink --name AT2020XP --me 1410120 --item 10000194 --sc2id n848f9365bfc8 --expected https://item.rakuten.co.jp/audio-technica/140316451/
bash tools/rakuten_link.sh --kind image --scope miclink --name AT2020XP --me 1410120 --item 10000194 --sc2id n848f9365bfc8 --expected https://item.rakuten.co.jp/audio-technica/140316451/
bash tools/rakuten_link.sh --kind text  --scope miclink --name MV7PLUS   --me 1396221 --item 10000312 --sc2id n848f9365bfc8 --expected https://item.rakuten.co.jp/shure-store/r042406791816/
bash tools/rakuten_link.sh --kind image --scope miclink --name MV7PLUS   --me 1396221 --item 10000312 --sc2id n848f9365bfc8 --expected https://item.rakuten.co.jp/shure-store/r042406791816/
bash tools/rakuten_link.sh --kind text  --scope miclink --name NTUSBMINI --me 1220240 --item 10009037 --sc2id n848f9365bfc8 --expected https://item.rakuten.co.jp/sunmuse/rode-nt-usbm/
bash tools/rakuten_link.sh --kind image --scope miclink --name NTUSBMINI --me 1220240 --item 10009037 --sc2id n848f9365bfc8 --expected https://item.rakuten.co.jp/sunmuse/rode-nt-usbm/
bash tools/rakuten_link.sh --kind text  --scope miclink --name YETI      --me 1386625 --item 10000174 --sc2id n848f9365bfc8 --expected https://item.rakuten.co.jp/logicool/bm400bk/
bash tools/rakuten_link.sh --kind image --scope miclink --name YETI      --me 1386625 --item 10000174 --sc2id n848f9365bfc8 --expected https://item.rakuten.co.jp/logicool/bm400bk/
bash tools/rakuten_link.sh --kind text  --scope miclink --name YETINANO  --me 1386625 --item <ITEM_ID> --sc2id n848f9365bfc8 --expected https://item.rakuten.co.jp/logicool/bm300sg/
bash tools/rakuten_link.sh --kind image --scope miclink --name YETINANO  --me 1386625 --item <ITEM_ID> --sc2id n848f9365bfc8 --expected https://item.rakuten.co.jp/logicool/bm300sg/
```

```bash
# オーディオIF（scope audioif。商品の item_id と marks などの me_id は未確認）
bash tools/rakuten_link.sh --kind text  --scope audioif --name MVX2U   --me <ME_ID> --item <ITEM_ID> --sc2id n9cf3aecd1bd3 --expected https://item.rakuten.co.jp/marks/shure-mvx2u-a/
bash tools/rakuten_link.sh --kind image --scope audioif --name MVX2U   --me <ME_ID> --item <ITEM_ID> --sc2id n9cf3aecd1bd3 --expected https://item.rakuten.co.jp/marks/shure-mvx2u-a/
bash tools/rakuten_link.sh --kind text  --scope audioif --name AI1     --me <ME_ID> --item <ITEM_ID> --sc2id n9cf3aecd1bd3 --expected https://item.rakuten.co.jp/vision-stores/nllhvnmsb47rygf3bzx4uyzime/
bash tools/rakuten_link.sh --kind image --scope audioif --name AI1     --me <ME_ID> --item <ITEM_ID> --sc2id n9cf3aecd1bd3 --expected https://item.rakuten.co.jp/vision-stores/nllhvnmsb47rygf3bzx4uyzime/
bash tools/rakuten_link.sh --kind text  --scope audioif --name UR12MK3 --me <ME_ID> --item <ITEM_ID> --sc2id n9cf3aecd1bd3 --expected https://item.rakuten.co.jp/marks/yamaha-ur12mk3b-a/
bash tools/rakuten_link.sh --kind image --scope audioif --name UR12MK3 --me <ME_ID> --item <ITEM_ID> --sc2id n9cf3aecd1bd3 --expected https://item.rakuten.co.jp/marks/yamaha-ur12mk3b-a/
bash tools/rakuten_link.sh --kind text  --scope audioif --name SOLO4   --me <ME_ID> --item <ITEM_ID> --sc2id n9cf3aecd1bd3 --expected https://item.rakuten.co.jp/key-shibuya/focusrite-scarlett-solo-gen4/
bash tools/rakuten_link.sh --kind image --scope audioif --name SOLO4   --me <ME_ID> --item <ITEM_ID> --sc2id n9cf3aecd1bd3 --expected https://item.rakuten.co.jp/key-shibuya/focusrite-scarlett-solo-gen4/
bash tools/rakuten_link.sh --kind text  --scope audioif --name ATUMX3  --me 1410120 --item <ITEM_ID> --sc2id n9cf3aecd1bd3 --expected https://item.rakuten.co.jp/audio-technica/380320390/
bash tools/rakuten_link.sh --kind image --scope audioif --name ATUMX3  --me 1410120 --item <ITEM_ID> --sc2id n9cf3aecd1bd3 --expected https://item.rakuten.co.jp/audio-technica/380320390/
```

守ること:

- **取得したURLをそのまま使う。既存リンクの `hb.afl.rakuten.co.jp/ichiba/<id>/` を流用して商品URLだけ差し替えない**
  （発行ごとにIDが変わる。`data/mic_status.md`「やってはいけないこと」）。
- 成功判定は `tools/rakuten_link.sh` のログ（`tools/_miclink/` 配下の `<scope>_<NAME>.log`）の `RESULT OK`。
  終了コード 0 / 1 / 2 で成功・取得失敗・引数エラー。
- **計測IDの有無はスクリプトが検査する。** `--sc2id` を付けたのに生成物にIDが入らなければ exit 1
  （出力ファイルは残らない）。ログはテキストが `LINK_FAIL`、画像が `SC2ID_FAIL`。
  画像リンクは断片内の全アフィリエイトリンクにIDが入っていることを要求する。
- 目視は最後の確認だけ: `jq -r .url data/disp_text_PA169CDV.json` に `sc2id=` が付いていること。

## 5. 公開後の確認順

1記事ぶんの順序。**1本終わるまで次の記事に進まない**（事故の切り分けができなくなる）。

| # | 何を | コマンド | 合格の見え方 |
|---:|---|---|---|
| 1 | 新本文の機械チェック | `python3 tools/validate_content.py --strict <新本文.html>` | 指摘0（alt・直リンク・（PR）・見出し） |
| 2 | 控えを先に更新 | `data/bodies/<キー>.html` を新本文で置き換え | — |
| 3 | note へ反映 | `POST /api/v1/text_notes/draft_save?id=<API ID>` → 公開画面で「更新する」 | 201 / `result:true`。`name` を必ず送る（省くとタイトルが空になる） |
| 4 | 公開ページと控えの一致 | `python3 tools/check_live_bodies.py` | 全記事「一致」 |
| 5 | 価格の鮮度 | `python3 tools/check_price_freshness.py --days 3` | 対象記事が FAIL しない |
| 6 | リンク切れ | `python3 tools/check_link_targets.py` | 死んだリンク0（403・429は「判定不能」） |
| 7 | 価格の食い違い | `python3 tools/check_price_consistency.py` | FAIL なし（共有商品6本の整合） |
| 8 | リンク構成の変化 | `python3 tools/link_graph.py` | 孤立記事が増えていない・共有商品が増えていない |
| 9 | 生成物の再生成 | `python3 tools/article_report.py` | `data/affiliate_links.md` と `data/article_type_report.md` が更新される（手で編集しない） |
| 10 | 全体チェック | `bash tools/check.sh` | `check: ALL PASS`（9を飛ばすと `article_report_fresh_test` が落ちる） |
| 11 | 計測IDの付け替え | `data/measurement_ids.md` の1行を「比較用」節へ移す ＋ `data/funnel.md` §2 に1行 | `python3 tools/check_map.py` が 0 errors |
| 12 | 作業記録 | その記事の `data/<topic>_status.md`（無ければ見出しは `STATUS_HEADINGS` に合わせて新規） | 「何を・いつ・どの計測IDで」が残る |
| 13 | 判断ログ | `data/funnel.md` §4 に1行（日付・対象・判断・根拠の数字） | 数字の無い判断を書かない |
| 14 | X スレッド1本（3の「更新する」の直後） | `docs/X_THREAD_SHEET.md` §3 の型（記入済み例あり） | 1/3・2/3・3/3 の3ポスト。配信の記録は `data/funnel.md` §1 のメモ欄に1行 |

補足:

- 手順3で**本文だけ**を更新しても、タイトル・アイキャッチ・ハッシュタグは変わらない
  （`data/drafts/2026-11-30/APPLY.md`）。タイトルを検索語に寄せるなら、その操作も同じ日に記録する。
- 記事を公開した日から4週間は、その記事をさらに書き換えない。記事別PVが週300に達するか成約3件に達するまで、
  また記事単位IDの1記事が10成約に達するまでは、優劣を断定しない（`data/funnel.md` §5）。
- `data/article_type_report.md` の「比較表が `<table>` になっていない 0/13」は、この再公開で
  4本だけ解消する見込み。残り9本へは4週間の数字を見てから（`docs/STRATEGY.md` 柱3）。

## 6. この環境でできないこと

- 楽天アフィリエイトのログイン・計測IDの作成・リンク取得（ブラウザ無し）。
- `item_id` / `me_id` の実地確認（16商品・8店舗）。
- note の更新とPV・スキの取得、`check_live_bodies.py` / `check_link_targets.py` の実行
  （いずれもネットワークとログインが要る）。
