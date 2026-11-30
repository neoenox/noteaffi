# 楽天リンクと記事の対応表

> 生成物。`python3 tools/article_report.py` が `data/bodies/*.html` から作る。**手で編集しない**。
> 目的は、楽天の成果（注文明細の商品名）から「どの記事のリンクか」を逆引きすること。

## 1. 集計

- 記事 13 本 / リンク 160 箇所 / ユニークな商品URL 80 本
- リンクID（URL の `/ichiba/` に続く4区切り）は 33 種。そのうち **10 種が複数記事で共用**されていて、リンクIDから記事は決まらない。
- 同じ商品URLを2記事以上で使っているもの: 6 本（記事別の成果を分けられない）

## 2. 記事別のリンク数

| # | 記事 | リンク数 | ユニーク | 他記事と共用 |
|---|---|---:|---:|---:|
| 1 | スマホ動画の保存・転送・バックアップで差が出る外付け… | 5 | 5 | 0 |
| 2 | 動画収録・配信向けモニターヘッドホン5選｜価格と仕様… | 20 | 10 | 0 |
| 3 | 動画収録・配信向けUSBオーディオインターフェース5… | 20 | 10 | 0 |
| 4 | マイク用ポップフィルター／ウィンドスクリーン5選｜価… | 20 | 10 | 0 |
| 5 | 配信・Web会議向けのWebカメラ5選｜価格と仕様で… | 10 | 5 | 0 |
| 6 | おすすめ5選｜動画制作向けUSBマイク | 20 | 10 | 0 |
| 7 | 動画撮影向けのマイクアーム／ブームアーム5選｜価格と… | 10 | 5 | 2 |
| 8 | 動画撮影向けの三脚・スタンド5選｜価格と仕様で比べて… | 10 | 5 | 0 |
| 9 | 動画撮影向けLEDライト5選｜価格とスペックから比べ… | 20 | 10 | 4 |
| 10 | おすすめ5選｜動画編集向けモバイルモニターをスペック… | 5 | 5 | 0 |
| 11 | Switch2 キャプチャーボード おすすめ5選｜4… | 5 | 5 | 0 |
| 12 | 動画撮影の機材を買う前に確認する7つのこと｜マイク・… | 3 | 3 | 3 |
| 13 | 動画撮影の機材を予算別に選ぶ｜1万円以下・1〜2万円… | 12 | 6 | 6 |

## 3. 対応表（記事別）

### 1. スマホ動画の保存・転送・バックアップで差が出る外付けSSD5選

`n516ac2ee59e8` / https://note.com/moral_toucan8133/n/n516ac2ee59e8

| # | 商品（アンカー表記） | ショップ | 商品URL | リンクID | 記事内の見出し |
|---|---|---|---|---|---|
| 1 | Samsung T7 Shield 1TB | r-kojima | https://item.rakuten.co.jp/r-kojima/4560441098029/ | `56f113aa.5b6cf53b.56f113ab.04bde605` | 候補5件のあらすじ |
| 2 | SanDisk Extreme Portable SSD 1TB | spd-shop | https://item.rakuten.co.jp/spd-shop/sassd1tb-e61/ | `5a25a469.b8c77907.5a25a46a.d9724bff` | 候補5件のあらすじ |
| 3 | Samsung T9 1TB | biccamera | https://item.rakuten.co.jp/biccamera/4560441098548/ | `56f0289d.f9b018d4.56f0289e.4ee25694` | 候補5件のあらすじ |
| 4 | KIOXIA EXCERIA PLUS G2 1TB | kazamidori | https://item.rakuten.co.jp/kazamidori/4582563859623/ | `5a259b4c.2e9b26f4.5a259b4d.8463a2eb` | 候補5件のあらすじ |
| 5 | BUFFALO SSD-PUT1.0U3BC/D 1TB | e-zoa | https://item.rakuten.co.jp/e-zoa/itm0015811890/ | `5a259d34.07c46efa.5a259d35.fe73623c` | 候補5件のあらすじ |

### 2. 動画収録・配信向けモニターヘッドホン5選｜価格と仕様で比べる

`nbe494b25fd44` / https://note.com/moral_toucan8133/n/nbe494b25fd44

| # | 商品（アンカー表記） | ショップ | 商品URL | リンクID | 記事内の見出し |
|---|---|---|---|---|---|
| 1 | audio-technica ATH-M50x を楽天市場で見る | marks | https://item.rakuten.co.jp/marks/at-athm50x-a/ | `5a213c7b.4983d5d5.5a213c7c.f82704cf` | audio-technica ATH… |
| 2 | （PR） | marks | https://item.rakuten.co.jp/marks/at-athm50x-a/ | `5a213c7b.4983d5d5.5a213c7c.f82704cf` | audio-technica ATH… |
| 3 | 楽天で購入 | marks | https://item.rakuten.co.jp/marks/at-athm50x-a/?scid=af_pc_bbtn | `5a213c7b.4983d5d5.5a213c7c.f82704cf` | audio-technica ATH… |
| 4 | Sony MDR-7506 を楽天市場で見る | jism | https://item.rakuten.co.jp/jism/4901780788729-35-37494-n/ | `57ed5f71.fb653054.57ed5f72.1781caa3` | Sony MDR-7506 |
| 5 | （PR） | jism | https://item.rakuten.co.jp/jism/4901780788729-35-37494-n/ | `57ed5f71.fb653054.57ed5f72.1781caa3` | Sony MDR-7506 |
| 6 | 楽天で購入 | jism | https://item.rakuten.co.jp/jism/4901780788729-35-37494-n/?scid=af_pc_bbtn | `57ed5f71.fb653054.57ed5f72.1781caa3` | Sony MDR-7506 |
| 7 | Shure SRH440A を楽天市場で見る | shure-store | https://item.rakuten.co.jp/shure-store/r42406552134/ | `5a073a33.d329b513.5a073a34.50bb3d9b` | Shure SRH440A |
| 8 | （PR） | shure-store | https://item.rakuten.co.jp/shure-store/r42406552134/ | `5a073a33.d329b513.5a073a34.50bb3d9b` | Shure SRH440A |
| 9 | 楽天で購入 | shure-store | https://item.rakuten.co.jp/shure-store/r42406552134/?scid=af_pc_bbtn | `5a073a33.d329b513.5a073a34.50bb3d9b` | Shure SRH440A |
| 10 | Sennheiser HD 280 PRO を楽天市場で見る | sennheiser-proaudio | https://item.rakuten.co.jp/sennheiser-proaudio/506845/ | `5a227cb7.25ee3da1.5a227cb8.eebe420d` | Sennheiser HD 280 … |
| 11 | （PR） | sennheiser-proaudio | https://item.rakuten.co.jp/sennheiser-proaudio/506845/ | `5a227cb7.25ee3da1.5a227cb8.eebe420d` | Sennheiser HD 280 … |
| 12 | 楽天で購入 | sennheiser-proaudio | https://item.rakuten.co.jp/sennheiser-proaudio/506845/?scid=af_pc_bbtn | `5a227cb7.25ee3da1.5a227cb8.eebe420d` | Sennheiser HD 280 … |
| 13 | beyerdynamic DT 770 PRO（80Ω） を楽天市場で見る | guitarplanet | https://item.rakuten.co.jp/guitarplanet/beyer-dt-770-pro-80/ | `5a228078.a9248249.5a228079.a688065d` | beyerdynamic DT 77… |
| 14 | （PR） | guitarplanet | https://item.rakuten.co.jp/guitarplanet/beyer-dt-770-pro-80/ | `5a228078.a9248249.5a228079.a688065d` | beyerdynamic DT 77… |
| 15 | 楽天で購入 | guitarplanet | https://item.rakuten.co.jp/guitarplanet/beyer-dt-770-pro-80/?scid=af_pc_bbtn | `5a228078.a9248249.5a228079.a688065d` | beyerdynamic DT 77… |
| 16 | ATH-M50x | marks | https://item.rakuten.co.jp/marks/at-athm50x-a/ | `5a213c7b.4983d5d5.5a213c7c.f82704cf` | まとめ |
| 17 | MDR-7506 | jism | https://item.rakuten.co.jp/jism/4901780788729-35-37494-n/ | `57ed5f71.fb653054.57ed5f72.1781caa3` | まとめ |
| 18 | SRH440A | shure-store | https://item.rakuten.co.jp/shure-store/r42406552134/ | `5a073a33.d329b513.5a073a34.50bb3d9b` | まとめ |
| 19 | HD 280 PRO | sennheiser-proaudio | https://item.rakuten.co.jp/sennheiser-proaudio/506845/ | `5a227cb7.25ee3da1.5a227cb8.eebe420d` | まとめ |
| 20 | DT 770 PRO | guitarplanet | https://item.rakuten.co.jp/guitarplanet/beyer-dt-770-pro-80/ | `5a228078.a9248249.5a228079.a688065d` | まとめ |

### 3. 動画収録・配信向けUSBオーディオインターフェース5選｜価格と仕様で比べる

`n9cf3aecd1bd3` / https://note.com/moral_toucan8133/n/n9cf3aecd1bd3

| # | 商品（アンカー表記） | ショップ | 商品URL | リンクID | 記事内の見出し |
|---|---|---|---|---|---|
| 1 | Shure MVX2U を楽天市場で見る | marks | https://item.rakuten.co.jp/marks/shure-mvx2u-a/ | `5a213c7b.4983d5d5.5a213c7c.f82704cf` | Shure MVX2U |
| 2 | （PR） | marks | https://item.rakuten.co.jp/marks/shure-mvx2u-a/ | `5a213c7b.4983d5d5.5a213c7c.f82704cf` | Shure MVX2U |
| 3 | 楽天で購入 | marks | https://item.rakuten.co.jp/marks/shure-mvx2u-a/?scid=af_pc_bbtn | `5a213c7b.4983d5d5.5a213c7c.f82704cf` | Shure MVX2U |
| 4 | RODE AI-1 を楽天市場で見る | vision-stores | https://item.rakuten.co.jp/vision-stores/nllhvnmsb47rygf3bzx4uyzime/ | `5a216f27.0036b3a5.5a216f28.2de5c9ac` | RODE AI-1 |
| 5 | （PR） | vision-stores | https://item.rakuten.co.jp/vision-stores/nllhvnmsb47rygf3bzx4uyzime/ | `5a216f27.0036b3a5.5a216f28.2de5c9ac` | RODE AI-1 |
| 6 | 楽天で購入 | vision-stores | https://item.rakuten.co.jp/vision-stores/nllhvnmsb47rygf3bzx4uyzime/?scid=af_pc_bbtn | `5a216f27.0036b3a5.5a216f28.2de5c9ac` | RODE AI-1 |
| 7 | Yamaha UR12MK3 B を楽天市場で見る | marks | https://item.rakuten.co.jp/marks/yamaha-ur12mk3b-a/ | `5a213c7b.4983d5d5.5a213c7c.f82704cf` | Yamaha UR12MK3 B |
| 8 | （PR） | marks | https://item.rakuten.co.jp/marks/yamaha-ur12mk3b-a/ | `5a213c7b.4983d5d5.5a213c7c.f82704cf` | Yamaha UR12MK3 B |
| 9 | 楽天で購入 | marks | https://item.rakuten.co.jp/marks/yamaha-ur12mk3b-a/?scid=af_pc_bbtn | `5a213c7b.4983d5d5.5a213c7c.f82704cf` | Yamaha UR12MK3 B |
| 10 | Focusrite Scarlett Solo を楽天市場で見る | key-shibuya | https://item.rakuten.co.jp/key-shibuya/focusrite-scarlett-solo-gen4/ | `5a21a3ef.60ed9006.5a21a3f0.a91445e6` | Focusrite Scarlett… |
| 11 | （PR） | key-shibuya | https://item.rakuten.co.jp/key-shibuya/focusrite-scarlett-solo-gen4/ | `5a21a3ef.60ed9006.5a21a3f0.a91445e6` | Focusrite Scarlett… |
| 12 | 楽天で購入 | key-shibuya | https://item.rakuten.co.jp/key-shibuya/focusrite-scarlett-solo-gen4/?scid=af_pc_bbtn | `5a21a3ef.60ed9006.5a21a3f0.a91445e6` | Focusrite Scarlett… |
| 13 | audio-technica AT-UMX3 を楽天市場で見る | audio-technica | https://item.rakuten.co.jp/audio-technica/380320390/ | `5a073533.32a73bf3.5a073534.17094939` | audio-technica AT-… |
| 14 | （PR） | audio-technica | https://item.rakuten.co.jp/audio-technica/380320390/ | `5a073533.32a73bf3.5a073534.17094939` | audio-technica AT-… |
| 15 | 楽天で購入 | audio-technica | https://item.rakuten.co.jp/audio-technica/380320390/?scid=af_pc_bbtn | `5a073533.32a73bf3.5a073534.17094939` | audio-technica AT-… |
| 16 | Shure MVX2U | marks | https://item.rakuten.co.jp/marks/shure-mvx2u-a/ | `5a213c7b.4983d5d5.5a213c7c.f82704cf` | まとめ |
| 17 | RODE AI-1 | vision-stores | https://item.rakuten.co.jp/vision-stores/nllhvnmsb47rygf3bzx4uyzime/ | `5a216f27.0036b3a5.5a216f28.2de5c9ac` | まとめ |
| 18 | Yamaha UR12MK3 B | marks | https://item.rakuten.co.jp/marks/yamaha-ur12mk3b-a/ | `5a213c7b.4983d5d5.5a213c7c.f82704cf` | まとめ |
| 19 | Focusrite Scarlett Solo | key-shibuya | https://item.rakuten.co.jp/key-shibuya/focusrite-scarlett-solo-gen4/ | `5a21a3ef.60ed9006.5a21a3f0.a91445e6` | まとめ |
| 20 | audio-technica AT-UMX3 | audio-technica | https://item.rakuten.co.jp/audio-technica/380320390/ | `5a073533.32a73bf3.5a073534.17094939` | まとめ |

### 4. マイク用ポップフィルター／ウィンドスクリーン5選｜価格と仕様で比べる

`nb5a972d0a92c` / https://note.com/moral_toucan8133/n/nb5a972d0a92c

| # | 商品（アンカー表記） | ショップ | 商品URL | リンクID | 記事内の見出し |
|---|---|---|---|---|---|
| 1 | SHURE A7WS を楽天市場で見る | chuya-online | https://item.rakuten.co.jp/chuya-online/206055/ | `5a1de7be.e689d60c.5a1de7bf.3b5ac83e` | SHURE A7WS ウインドスクリ… |
| 2 | （PR） | chuya-online | https://item.rakuten.co.jp/chuya-online/206055/ | `5a1de7be.e689d60c.5a1de7bf.3b5ac83e` | SHURE A7WS ウインドスクリ… |
| 3 | 楽天で購入 | chuya-online | https://item.rakuten.co.jp/chuya-online/206055/?scid=af_pc_bbtn | `5a1de7be.e689d60c.5a1de7bf.3b5ac83e` | SHURE A7WS ウインドスクリ… |
| 4 | RODE WS2 を楽天市場で見る | ikebe | https://item.rakuten.co.jp/ikebe/696949/ | `5a1de7e4.80bdb2e4.5a1de7e5.4e9d2ed1` | RODE WS2 ウィンドシールド |
| 5 | （PR） | ikebe | https://item.rakuten.co.jp/ikebe/696949/ | `5a1de7e4.80bdb2e4.5a1de7e5.4e9d2ed1` | RODE WS2 ウィンドシールド |
| 6 | 楽天で購入 | ikebe | https://item.rakuten.co.jp/ikebe/696949/?scid=af_pc_bbtn | `5a1de7e4.80bdb2e4.5a1de7e5.4e9d2ed1` | RODE WS2 ウィンドシールド |
| 7 | audio-technica AT8175 を楽天市場で見る | audio-technica | https://item.rakuten.co.jp/audio-technica/140316810/ | `5a073533.32a73bf3.5a073534.17094939` | audio-technica AT8… |
| 8 | （PR） | audio-technica | https://item.rakuten.co.jp/audio-technica/140316810/ | `5a073533.32a73bf3.5a073534.17094939` | audio-technica AT8… |
| 9 | 楽天で購入 | audio-technica | https://item.rakuten.co.jp/audio-technica/140316810/?scid=af_pc_bbtn | `5a073533.32a73bf3.5a073534.17094939` | audio-technica AT8… |
| 10 | RODE WS7 を楽天市場で見る | shasinyasan | https://item.rakuten.co.jp/shasinyasan/0698813001293/ | `5a1de62d.3fa61d7e.5a1de62e.3987098b` | RODE WS7 ウインドジャマー |
| 11 | （PR） | shasinyasan | https://item.rakuten.co.jp/shasinyasan/0698813001293/ | `5a1de62d.3fa61d7e.5a1de62e.3987098b` | RODE WS7 ウインドジャマー |
| 12 | 楽天で購入 | shasinyasan | https://item.rakuten.co.jp/shasinyasan/0698813001293/?scid=af_pc_bbtn | `5a1de62d.3fa61d7e.5a1de62e.3987098b` | RODE WS7 ウインドジャマー |
| 13 | SHURE A58WS-BLK を楽天市場で見る | chuya-online | https://item.rakuten.co.jp/chuya-online/205923/ | `5a1de7be.e689d60c.5a1de7bf.3b5ac83e` | SHURE A58WS-BLK ハン… |
| 14 | （PR） | chuya-online | https://item.rakuten.co.jp/chuya-online/205923/ | `5a1de7be.e689d60c.5a1de7bf.3b5ac83e` | SHURE A58WS-BLK ハン… |
| 15 | 楽天で購入 | chuya-online | https://item.rakuten.co.jp/chuya-online/205923/?scid=af_pc_bbtn | `5a1de7be.e689d60c.5a1de7bf.3b5ac83e` | SHURE A58WS-BLK ハン… |
| 16 | A7WS | chuya-online | https://item.rakuten.co.jp/chuya-online/206055/ | `5a1de7be.e689d60c.5a1de7bf.3b5ac83e` | まとめ |
| 17 | WS2 | ikebe | https://item.rakuten.co.jp/ikebe/696949/ | `5a1de7e4.80bdb2e4.5a1de7e5.4e9d2ed1` | まとめ |
| 18 | AT8175 | audio-technica | https://item.rakuten.co.jp/audio-technica/140316810/ | `5a073533.32a73bf3.5a073534.17094939` | まとめ |
| 19 | WS7 | shasinyasan | https://item.rakuten.co.jp/shasinyasan/0698813001293/ | `5a1de62d.3fa61d7e.5a1de62e.3987098b` | まとめ |
| 20 | A58WS-BLK | chuya-online | https://item.rakuten.co.jp/chuya-online/205923/ | `5a1de7be.e689d60c.5a1de7bf.3b5ac83e` | まとめ |

### 5. 配信・Web会議向けのWebカメラ5選｜価格と仕様で比べてみた

`ned69433ec6c4` / https://note.com/moral_toucan8133/n/ned69433ec6c4

| # | 商品（アンカー表記） | ショップ | 商品URL | リンクID | 記事内の見出し |
|---|---|---|---|---|---|
| 1 | Logicool C920n を楽天市場で見る | logicool | https://item.rakuten.co.jp/logicool/c920n/ | `56ec17c0.0a9efc51.56ec17c1.98a500d4` | Logicool C920n（8,3… |
| 2 | Anker PowerConf C200 を楽天市場で見る | anker | https://item.rakuten.co.jp/anker/a3369/ | `57a4962c.d331655a.57a4962d.2b976f04` | Anker PowerConf C2… |
| 3 | Logicool Brio 500 を楽天市場で見る | logicool | https://item.rakuten.co.jp/logicool/c940gr/ | `56ec17c0.0a9efc51.56ec17c1.98a500d4` | Logicool Brio 500（… |
| 4 | Elgato Facecam MK.2 を楽天市場で見る | r-kojima | https://item.rakuten.co.jp/r-kojima/0840006669227/ | `56f113aa.5b6cf53b.56f113ab.04bde605` | Elgato Facecam MK.… |
| 5 | サンワサプライ CMS-V52S を楽天市場で見る | r-kojima | https://item.rakuten.co.jp/r-kojima/4969887781388/ | `56f113aa.5b6cf53b.56f113ab.04bde605` | サンワサプライ CMS-V52S（2… |
| 6 | C920n | logicool | https://item.rakuten.co.jp/logicool/c920n/ | `56ec17c0.0a9efc51.56ec17c1.98a500d4` | まとめ |
| 7 | PowerConf C200 | anker | https://item.rakuten.co.jp/anker/a3369/ | `57a4962c.d331655a.57a4962d.2b976f04` | まとめ |
| 8 | Brio 500 | logicool | https://item.rakuten.co.jp/logicool/c940gr/ | `56ec17c0.0a9efc51.56ec17c1.98a500d4` | まとめ |
| 9 | Facecam MK.2 | r-kojima | https://item.rakuten.co.jp/r-kojima/0840006669227/ | `56f113aa.5b6cf53b.56f113ab.04bde605` | まとめ |
| 10 | CMS-V52S | r-kojima | https://item.rakuten.co.jp/r-kojima/4969887781388/ | `56f113aa.5b6cf53b.56f113ab.04bde605` | まとめ |

### 6. おすすめ5選｜動画制作向けUSBマイク

`n848f9365bfc8` / https://note.com/moral_toucan8133/n/n848f9365bfc8

| # | 商品（アンカー表記） | ショップ | 商品URL | リンクID | 記事内の見出し |
|---|---|---|---|---|---|
| 1 | 楽天で価格を見る（PR） | audio-technica | https://item.rakuten.co.jp/audio-technica/140316451/ | `5a073533.32a73bf3.5a073534.17094939` | audio-technica AT2… |
| 2 | オーディオテクニカ AT2020USB-XP USB コンデンサーマイク ノイズ… | audio-technica | https://item.rakuten.co.jp/audio-technica/140316451/ | `5a073533.32a73bf3.5a073534.17094939` | audio-technica AT2… |
| 3 | 楽天で購入 | audio-technica | https://item.rakuten.co.jp/audio-technica/140316451/?scid=af_pc_bbtn | `5a073533.32a73bf3.5a073534.17094939` | audio-technica AT2… |
| 4 | 楽天で価格を見る（PR） | shure-store | https://item.rakuten.co.jp/shure-store/r042406791816/ | `5a073a33.d329b513.5a073a34.50bb3d9b` | Shure MV7+（MV7+-K-… |
| 5 | SHURE公式ストア新モデル SHURE ポッドキャストダイナミックマイク MV… | shure-store | https://item.rakuten.co.jp/shure-store/r042406791816/ | `5a073a33.d329b513.5a073a34.50bb3d9b` | Shure MV7+（MV7+-K-… |
| 6 | 楽天で購入 | shure-store | https://item.rakuten.co.jp/shure-store/r042406791816/?scid=af_pc_bbtn | `5a073a33.d329b513.5a073a34.50bb3d9b` | Shure MV7+（MV7+-K-… |
| 7 | 楽天で価格を見る（PR） | sunmuse | https://item.rakuten.co.jp/sunmuse/rode-nt-usbm/ | `5a0764b4.024474b6.5a0764b5.f60806be` | RODE NT-USB Mini |
| 8 | RODE MICROPHONES NT-USB MINI NT-USB ミニ 安… | sunmuse | https://item.rakuten.co.jp/sunmuse/rode-nt-usbm/ | `5a0764b4.024474b6.5a0764b5.f60806be` | RODE NT-USB Mini |
| 9 | 楽天で購入 | sunmuse | https://item.rakuten.co.jp/sunmuse/rode-nt-usbm/?scid=af_pc_bbtn | `5a0764b4.024474b6.5a0764b5.f60806be` | RODE NT-USB Mini |
| 10 | 楽天で価格を見る（PR） | logicool | https://item.rakuten.co.jp/logicool/bm400bk/ | `56ec17c0.0a9efc51.56ec17c1.98a500d4` | Logicool G Blue Ye… |
| 11 | Logicool G Blue Yeti 高品質 USB コンデンサー マイク … | logicool | https://item.rakuten.co.jp/logicool/bm400bk/ | `56ec17c0.0a9efc51.56ec17c1.98a500d4` | Logicool G Blue Ye… |
| 12 | 楽天で購入 | logicool | https://item.rakuten.co.jp/logicool/bm400bk/?scid=af_pc_bbtn | `56ec17c0.0a9efc51.56ec17c1.98a500d4` | Logicool G Blue Ye… |
| 13 | 楽天で価格を見る（PR） | logicool | https://item.rakuten.co.jp/logicool/bm300sg/ | `56ec17c0.0a9efc51.56ec17c1.98a500d4` | Logicool G Blue Ye… |
| 14 | Logicool G Blue Yeti Nano 高品質 USB コンデンサー… | logicool | https://item.rakuten.co.jp/logicool/bm300sg/ | `56ec17c0.0a9efc51.56ec17c1.98a500d4` | Logicool G Blue Ye… |
| 15 | 楽天で購入 | logicool | https://item.rakuten.co.jp/logicool/bm300sg/?scid=af_pc_bbtn | `56ec17c0.0a9efc51.56ec17c1.98a500d4` | Logicool G Blue Ye… |
| 16 | audio-technica AT2020USB-XP（PR） | audio-technica | https://item.rakuten.co.jp/audio-technica/140316451/ | `5a073533.32a73bf3.5a073534.17094939` | まとめ |
| 17 | Shure MV7+（PR） | shure-store | https://item.rakuten.co.jp/shure-store/r042406791816/ | `5a073a33.d329b513.5a073a34.50bb3d9b` | まとめ |
| 18 | RODE NT-USB Mini（PR） | sunmuse | https://item.rakuten.co.jp/sunmuse/rode-nt-usbm/ | `5a0764b4.024474b6.5a0764b5.f60806be` | まとめ |
| 19 | Logicool G Blue Yeti（PR） | logicool | https://item.rakuten.co.jp/logicool/bm400bk/ | `56ec17c0.0a9efc51.56ec17c1.98a500d4` | まとめ |
| 20 | Logicool G Blue Yeti Nano（PR） | logicool | https://item.rakuten.co.jp/logicool/bm300sg/ | `56ec17c0.0a9efc51.56ec17c1.98a500d4` | まとめ |

### 7. 動画撮影向けのマイクアーム／ブームアーム5選｜価格と仕様で比べてみた

`naa6b0cd87405` / https://note.com/moral_toucan8133/n/naa6b0cd87405

| # | 商品（アンカー表記） | ショップ | 商品URL | リンクID | 記事内の見出し |
|---|---|---|---|---|---|
| 1 | RODE PSA1+ を楽天市場で見る | biccamera | https://item.rakuten.co.jp/biccamera/0698813006991/ | `56f0289d.f9b018d4.56f0289e.4ee25694` | RODE PSA1+（PSA1+ ブ… |
| 2 | audio-technica AT8700J を楽天市場で見る | audio-technica | https://item.rakuten.co.jp/audio-technica/140500600/ | `5a073533.32a73bf3.5a073534.17094939` | audio-technica AT8… |
| 3 | Logicool G COMPASS を楽天市場で見る | logicool | https://item.rakuten.co.jp/logicool/g-ba-cmp/ | `56ec17c0.0a9efc51.56ec17c1.98a500d4` | Logicool G COMPASS… |
| 4 | サンワサプライ 100-MCST001 を楽天市場で見る | sanwadirect | https://item.rakuten.co.jp/sanwadirect/100-mcst001/ | `59b85384.a4bc37ea.59b85385.fcc78faf` | サンワサプライ 100-MCST00… |
| 5 | Elgato Wave Mic Arm Pro を楽天市場で見る | biccamera | https://item.rakuten.co.jp/biccamera/0840006690764/ | `56f0289d.f9b018d4.56f0289e.4ee25694` | Elgato Wave Mic Ar… |
| 6 | RODE PSA1+ を楽天市場で見る | biccamera | https://item.rakuten.co.jp/biccamera/0698813006991/ | `56f0289d.f9b018d4.56f0289e.4ee25694` | まとめ |
| 7 | audio-technica AT8700J を楽天市場で見る | audio-technica | https://item.rakuten.co.jp/audio-technica/140500600/ | `5a073533.32a73bf3.5a073534.17094939` | まとめ |
| 8 | Logicool G COMPASS を楽天市場で見る | logicool | https://item.rakuten.co.jp/logicool/g-ba-cmp/ | `56ec17c0.0a9efc51.56ec17c1.98a500d4` | まとめ |
| 9 | サンワサプライ 100-MCST001 を楽天市場で見る | sanwadirect | https://item.rakuten.co.jp/sanwadirect/100-mcst001/ | `59b85384.a4bc37ea.59b85385.fcc78faf` | まとめ |
| 10 | Elgato Wave Mic Arm Pro を楽天市場で見る | biccamera | https://item.rakuten.co.jp/biccamera/0840006690764/ | `56f0289d.f9b018d4.56f0289e.4ee25694` | まとめ |

### 8. 動画撮影向けの三脚・スタンド5選｜価格と仕様で比べてみた

`necdc63b9b2eb` / https://note.com/moral_toucan8133/n/necdc63b9b2eb

| # | 商品（アンカー表記） | ショップ | 商品URL | リンクID | 記事内の見出し |
|---|---|---|---|---|---|
| 1 | Ulanzi MT-44B を楽天市場で見る | ulanzidirect | https://item.rakuten.co.jp/ulanzidirect/2502-lt1/ | `5a13a762.db927dc2.5a13a766.ab6a8bde` | Ulanzi MT-44B 2-in… |
| 2 | Manfrotto PIXI EVO を楽天市場で見る | biccamera | https://item.rakuten.co.jp/biccamera/8024221643640/ | `56f0289d.f9b018d4.56f0289e.4ee25694` | Manfrotto PIXI EVO… |
| 3 | Velbon EX-230 II セット を楽天市場で見る | hkb-store | https://item.rakuten.co.jp/hkb-store/1150072/ | `5a13a9c3.219a0342.5a13a9c4.424691ca` | Velbon EX-230 II ＋… |
| 4 | SIRUI AM-223 + B-00K を楽天市場で見る | sirui | https://item.rakuten.co.jp/sirui/am223-b00k/ | `5a13a9fb.47e3c389.5a13a9fc.c581f278` | SIRUI AM-223 + B-0… |
| 5 | SmallRig CT-210 を楽天市場で見る | ydsproshop | https://item.rakuten.co.jp/ydsproshop/6941590015194/ | `5a13aa2f.4997b4bf.5a13aa30.b3357872` | SmallRig CT-210 ビデ… |
| 6 | Ulanzi MT-44B | ulanzidirect | https://item.rakuten.co.jp/ulanzidirect/2502-lt1/ | `5a13a762.db927dc2.5a13a766.ab6a8bde` | まとめ |
| 7 | Manfrotto PIXI EVO | biccamera | https://item.rakuten.co.jp/biccamera/8024221643640/ | `56f0289d.f9b018d4.56f0289e.4ee25694` | まとめ |
| 8 | Velbon EX-230 II セット | hkb-store | https://item.rakuten.co.jp/hkb-store/1150072/ | `5a13a9c3.219a0342.5a13a9c4.424691ca` | まとめ |
| 9 | SIRUI AM-223 + B-00K | sirui | https://item.rakuten.co.jp/sirui/am223-b00k/ | `5a13a9fb.47e3c389.5a13a9fc.c581f278` | まとめ |
| 10 | SmallRig CT-210 | ydsproshop | https://item.rakuten.co.jp/ydsproshop/6941590015194/ | `5a13aa2f.4997b4bf.5a13aa30.b3357872` | まとめ |

### 9. 動画撮影向けLEDライト5選｜価格とスペックから比べてみた

`nb2f6a40b4642` / https://note.com/moral_toucan8133/n/nb2f6a40b4642

| # | 商品（アンカー表記） | ショップ | 商品URL | リンクID | 記事内の見出し |
|---|---|---|---|---|---|
| 1 | Ulanzi VL49 を楽天市場で見る | ulanzi | https://item.rakuten.co.jp/ulanzi/vl49-white/ | `5a0a1e15.5d5ffaed.5a0a1e16.c82e05a2` | Ulanzi VL49 |
| 2 | （PR） | ulanzi | https://item.rakuten.co.jp/ulanzi/vl49-white/ | `5a0a1e15.5d5ffaed.5a0a1e16.c82e05a2` | Ulanzi VL49 |
| 3 | 楽天で購入 | ulanzi | https://item.rakuten.co.jp/ulanzi/vl49-white/?scid=af_pc_bbtn | `5a0a1e15.5d5ffaed.5a0a1e16.c82e05a2` | Ulanzi VL49 |
| 4 | Nanlite PavoTube II 6CP を楽天市場で見る | vanlinks-shop | https://item.rakuten.co.jp/vanlinks-shop/pavotube-ii-6cp/ | `5a0a262f.943c1638.5a0a2630.3071fccc` | Nanlite PavoTube I… |
| 5 | （PR） | vanlinks-shop | https://item.rakuten.co.jp/vanlinks-shop/pavotube-ii-6cp/ | `5a0a262f.943c1638.5a0a2630.3071fccc` | Nanlite PavoTube I… |
| 6 | 楽天で購入 | vanlinks-shop | https://item.rakuten.co.jp/vanlinks-shop/pavotube-ii-6cp/?scid=af_pc_bbtn | `5a0a262f.943c1638.5a0a2630.3071fccc` | Nanlite PavoTube I… |
| 7 | Viltrox L132T を楽天市場で見る | emuland-store | https://item.rakuten.co.jp/emuland-store/h4nwdwvdfzrkdq34oss22dumbu/ | `5a0a2842.c9af4b88.5a0a2843.4edd180a` | Viltrox L132T |
| 8 | （PR） | emuland-store | https://item.rakuten.co.jp/emuland-store/h4nwdwvdfzrkdq34oss22dumbu/ | `5a0a2842.c9af4b88.5a0a2843.4edd180a` | Viltrox L132T |
| 9 | 楽天で購入 | emuland-store | https://item.rakuten.co.jp/emuland-store/h4nwdwvdfzrkdq34oss22dumbu/?scid=af_pc_bbtn | `5a0a2842.c9af4b88.5a0a2843.4edd180a` | Viltrox L132T |
| 10 | Godox FL15Bi を楽天市場で見る | vitopal | https://item.rakuten.co.jp/vitopal/gdx-fl15bi/ | `5a0a2cac.4ed8043e.5a0a2cad.9b377c9d` | Godox FL15Bi |
| 11 | （PR） | vitopal | https://item.rakuten.co.jp/vitopal/gdx-fl15bi/ | `5a0a2cac.4ed8043e.5a0a2cad.9b377c9d` | Godox FL15Bi |
| 12 | 楽天で購入 | vitopal | https://item.rakuten.co.jp/vitopal/gdx-fl15bi/?scid=af_pc_bbtn | `5a0a2cac.4ed8043e.5a0a2cad.9b377c9d` | Godox FL15Bi |
| 13 | Aputure MC Pro を楽天市場で見る | vitopal | https://item.rakuten.co.jp/vitopal/apu-mcpro/ | `5a0a2cac.4ed8043e.5a0a2cad.9b377c9d` | Aputure MC Pro |
| 14 | （PR） | vitopal | https://item.rakuten.co.jp/vitopal/apu-mcpro/ | `5a0a2cac.4ed8043e.5a0a2cad.9b377c9d` | Aputure MC Pro |
| 15 | 楽天で購入 | vitopal | https://item.rakuten.co.jp/vitopal/apu-mcpro/?scid=af_pc_bbtn | `5a0a2cac.4ed8043e.5a0a2cad.9b377c9d` | Aputure MC Pro |
| 16 | Ulanzi VL49 を楽天市場で見る | ulanzi | https://item.rakuten.co.jp/ulanzi/vl49-white/ | `5a0a1e15.5d5ffaed.5a0a1e16.c82e05a2` | まとめ |
| 17 | Nanlite PavoTube II 6CP を楽天市場で見る | vanlinks-shop | https://item.rakuten.co.jp/vanlinks-shop/pavotube-ii-6cp/ | `5a0a262f.943c1638.5a0a2630.3071fccc` | まとめ |
| 18 | Viltrox L132T を楽天市場で見る | emuland-store | https://item.rakuten.co.jp/emuland-store/h4nwdwvdfzrkdq34oss22dumbu/ | `5a0a2842.c9af4b88.5a0a2843.4edd180a` | まとめ |
| 19 | Godox FL15Bi を楽天市場で見る | vitopal | https://item.rakuten.co.jp/vitopal/gdx-fl15bi/ | `5a0a2cac.4ed8043e.5a0a2cad.9b377c9d` | まとめ |
| 20 | Aputure MC Pro を楽天市場で見る | vitopal | https://item.rakuten.co.jp/vitopal/apu-mcpro/ | `5a0a2cac.4ed8043e.5a0a2cad.9b377c9d` | まとめ |

### 10. おすすめ5選｜動画編集向けモバイルモニターをスペックで比較

`n68dfb8b64bd7` / https://note.com/moral_toucan8133/n/n68dfb8b64bd7

| # | 商品（アンカー表記） | ショップ | 商品URL | リンクID | 記事内の見出し |
|---|---|---|---|---|---|
| 1 | 楽天で価格を見る（PR） | biccamera | https://item.rakuten.co.jp/biccamera/4711081710585/ | `56f0289d.f9b018d4.56f0289e.4ee25694` | ASUS ProArt Displa… |
| 2 | 楽天で価格を見る（PR） | biccamera | https://item.rakuten.co.jp/biccamera/4989027024670/ | `56f0289d.f9b018d4.56f0289e.4ee25694` | LG gram +view 16MR… |
| 3 | 楽天で価格を見る（PR） | asus-store | https://item.rakuten.co.jp/asus-store/a940tre/ | `5a0066e3.a6a4581f.5a0066e4.a0d5879e` | ASUS ZenScreen GO … |
| 4 | 楽天で価格を見る（PR） | nanos-sr | https://item.rakuten.co.jp/nanos-sr/4571591755687/ | `5a0067a6.b4688640.5a0067a7.c0051985` | Lenovo ThinkVision… |
| 5 | 楽天で価格を見る（PR） | japannext | https://item.rakuten.co.jp/japannext/4589511169797/ | `59ff5648.714a2d52.59ff5649.68ed7036` | JAPANNEXT JN-MD-IP… |

### 11. Switch2 キャプチャーボード おすすめ5選｜4K60で録るならどれ？

`naa7760fa42f8` / https://note.com/moral_toucan8133/n/naa7760fa42f8

| # | 商品（アンカー表記） | ショップ | 商品URL | リンクID | 記事内の見出し |
|---|---|---|---|---|---|
| 1 | 楽天で価格を見る（PR） | biccamera | https://item.rakuten.co.jp/biccamera/4711289505761/ | `56f0289d.f9b018d4.56f0289e.4ee25694` | 1. AVerMedia Strea… |
| 2 | 楽天で価格を見る（PR） | book | https://item.rakuten.co.jp/book/18883543/ | `57fd415b.b966fb8c.57fd415e.2a4a71fa` | 2. Elgato Game Cap… |
| 3 | 楽天で価格を見る（PR） | ksdenki | https://item.rakuten.co.jp/ksdenki/4711289500124/ | `56f11025.74f68efc.56f11026.2c30f66b` | 3. AVerMedia LIVE … |
| 4 | 楽天で価格を見る（PR） | biccamera | https://item.rakuten.co.jp/biccamera/0840440406815/ | `56f0289d.f9b018d4.56f0289e.4ee25694` | 4. Elgato Game Cap… |
| 5 | 楽天で価格を見る（PR） | biccamera | https://item.rakuten.co.jp/biccamera/4711289505129/ | `56f0289d.f9b018d4.56f0289e.4ee25694` | 5. AVerMedia Live … |

### 12. 動画撮影の機材を買う前に確認する7つのこと｜マイク・ライト・三脚・アームの失敗回避

`nc18d4864cb0b` / https://note.com/moral_toucan8133/n/nc18d4864cb0b

| # | 商品（アンカー表記） | ショップ | 商品URL | リンクID | 記事内の見出し |
|---|---|---|---|---|---|
| 1 | Ulanzi VL49 を楽天市場で見る | ulanzi | https://item.rakuten.co.jp/ulanzi/vl49-white/ | `5a0a1e15.5d5ffaed.5a0a1e16.c82e05a2` | 3. 色温度は固定か可変か |
| 2 | サンワサプライ 100-MCST001 を楽天市場で見る | sanwadirect | https://item.rakuten.co.jp/sanwadirect/100-mcst001/ | `59b85384.a4bc37ea.59b85385.fcc78faf` | 6. 到達距離と重量条件は公式表記の… |
| 3 | audio-technica AT8700J を楽天市場で見る | audio-technica | https://item.rakuten.co.jp/audio-technica/140500600/ | `5a073533.32a73bf3.5a073534.17094939` | 7. 価格の日付と在庫 |

### 13. 動画撮影の機材を予算別に選ぶ｜1万円以下・1〜2万円・2万円以上の実売例

`n98a234cad1f3` / https://note.com/moral_toucan8133/n/n98a234cad1f3

| # | 商品（アンカー表記） | ショップ | 商品URL | リンクID | 記事内の見出し |
|---|---|---|---|---|---|
| 1 | Ulanzi VL49 を楽天市場で見る | ulanzi | https://item.rakuten.co.jp/ulanzi/vl49-white/ | `5a0a1e15.5d5ffaed.5a0a1e16.c82e05a2` | 1万円以下の候補 |
| 2 | サンワサプライ 100-MCST001 を楽天市場で見る | sanwadirect | https://item.rakuten.co.jp/sanwadirect/100-mcst001/ | `59b85384.a4bc37ea.59b85385.fcc78faf` | 1万円以下の候補 |
| 3 | audio-technica AT8700J を楽天市場で見る | audio-technica | https://item.rakuten.co.jp/audio-technica/140500600/ | `5a073533.32a73bf3.5a073534.17094939` | 1万円以下の候補 |
| 4 | Nanlite PavoTube II 6CP を楽天市場で見る | vanlinks-shop | https://item.rakuten.co.jp/vanlinks-shop/pavotube-ii-6cp/ | `5a0a262f.943c1638.5a0a2630.3071fccc` | 1〜2万円の候補 |
| 5 | Godox FL15Bi を楽天市場で見る | vitopal | https://item.rakuten.co.jp/vitopal/gdx-fl15bi/ | `5a0a2cac.4ed8043e.5a0a2cad.9b377c9d` | 1〜2万円の候補 |
| 6 | Aputure MC Pro を楽天市場で見る | vitopal | https://item.rakuten.co.jp/vitopal/apu-mcpro/ | `5a0a2cac.4ed8043e.5a0a2cad.9b377c9d` | 2万円以上の候補 |
| 7 | Ulanzi VL49 を楽天市場で見る | ulanzi | https://item.rakuten.co.jp/ulanzi/vl49-white/ | `5a0a1e15.5d5ffaed.5a0a1e16.c82e05a2` | まとめ |
| 8 | サンワサプライ 100-MCST001 を楽天市場で見る | sanwadirect | https://item.rakuten.co.jp/sanwadirect/100-mcst001/ | `59b85384.a4bc37ea.59b85385.fcc78faf` | まとめ |
| 9 | audio-technica AT8700J を楽天市場で見る | audio-technica | https://item.rakuten.co.jp/audio-technica/140500600/ | `5a073533.32a73bf3.5a073534.17094939` | まとめ |
| 10 | Nanlite PavoTube II 6CP を楽天市場で見る | vanlinks-shop | https://item.rakuten.co.jp/vanlinks-shop/pavotube-ii-6cp/ | `5a0a262f.943c1638.5a0a2630.3071fccc` | まとめ |
| 11 | Godox FL15Bi を楽天市場で見る | vitopal | https://item.rakuten.co.jp/vitopal/gdx-fl15bi/ | `5a0a2cac.4ed8043e.5a0a2cad.9b377c9d` | まとめ |
| 12 | Aputure MC Pro を楽天市場で見る | vitopal | https://item.rakuten.co.jp/vitopal/apu-mcpro/ | `5a0a2cac.4ed8043e.5a0a2cad.9b377c9d` | まとめ |

## 4. 記事別に成果を見るために

楽天アフィリエイトのレポートは「期間別・ショップ別・注文明細（＋成果報酬）」の4種類で、**記事やリンク単位の成果は出ない**。記事別に切るには、リンク作成時に **計測ID** を付けておき、注文明細を計測IDで絞り込む（[レポートの説明](https://affiliate.rakuten.co.jp/guides/report)、[計測IDの使い方](https://note.com/rakutenaffiliate/n/n3cf77e5d3fee)）。

- このリポジトリの既存リンクには計測IDが付いていない（URLのパラメータは `pc` / `link_type` / `ut` だけ）。そのため今できるのは「注文明細の商品名 → この対応表 → 記事」の逆引きだけ。
- 同じ商品を複数記事で紹介している 6 本は、注文明細からはどちらの記事か分からない（按分できない）。
- 計測IDは**系統ごと**に付ける（8個）。系統の中で2本を比べたいときだけ、その記事に記事IDを1個足す。割り当ては `data/measurement_ids.md`、理由は `docs/ADR/0003-measurement-ids.md`。
- 計測IDで分かるのは**注文（売上）だけ**で、クリック数は計測ID別に出ない（期間別・ショップ別の粒度）。注文明細は6ヶ月まで。
- 計測IDを付けるには、その記事のリンクを作り直して再公開する必要がある。既存13本は価格チェックで再公開する記事から順に差し替える。
- 上限は20個とされている（公式ページに明記が見つからないので実機で確認する）。系統8個なので、比較用に12個を残せる。

## 5. 参考

- アフィリエイトレポートの種類: https://affiliate.rakuten.co.jp/guides/report
- 計測ID（記事別の成果を分ける仕組み）: https://note.com/rakutenaffiliate/n/n3cf77e5d3fee
- リンクタイプ別の見方（商品リンク／ショップリンク等）: https://affiliate.faq.rakuten.net/detail/000009972

