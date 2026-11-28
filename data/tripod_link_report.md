# 三脚記事 楽天アフィリエイトリンク取得履歴（2026-11-28）

取得日: 2026年11月28日（JST）
取得元: 楽天アフィリエイト公式 UI「商品リンクを作成」（`https://affiliate.rakuten.co.jp/link/pc/item?type=item&me_id=...&item_id=...`）
取得スクリプト: `tools/get_tripod_link_scoped.sh`（scope `triplink`）／`tools/get_tripod_imagelink_scoped.sh`（scope `tripimg`）。既存セッションは閉じていない。

| 製品 | me_id / item_id | テキストリンク | 画像とテキストリンク | 商品URL | 成否 |
|---|---|---|---|---|---|
| Ulanzi MT-44B（S056） | 1430315 / 10000017 | `data/tripod_link_MT44B.json` | `data/tripod_imagelink_MT44B.html` | https://item.rakuten.co.jp/ulanzidirect/2502-lt1/ | 成功 |
| Manfrotto PIXI EVO（MTPIXIEVO-BK） | 1269553 / 11077912 | `data/tripod_link_PIXIEVO.json` | `data/tripod_imagelink_PIXIEVO.html` | https://item.rakuten.co.jp/biccamera/8024221643640/ | 成功 |
| Velbon EX-230 II ＋スマートフォンホルダー（EX-230-2H） | 1235524 / 10029722 | `data/tripod_link_EX230II.json` | `data/tripod_imagelink_EX230II.html` | https://item.rakuten.co.jp/hkb-store/1150072/ | 成功 |
| SIRUI AM-223 + B-00K | 1434393 / 10000000 | `data/tripod_link_SIRUIAM223.json` | `data/tripod_imagelink_SIRUIAM223.html` | https://item.rakuten.co.jp/sirui/am223-b00k/ | 成功 |
| SmallRig CT-210 ビデオ三脚キット（4475） | 1387118 / 10000468 | `data/tripod_link_CT210.json` | `data/tripod_imagelink_CT210.html` | https://item.rakuten.co.jp/ydsproshop/6941590015194/ | 成功 |

## 検証結果

- 5製品・10ファイルすべて取得できた。失敗したものはない。
- テキストリンクは `.url` と `.html` 内の `href` の両方で `pc=` をデコードし、指定商品URLと完全一致することを確認した（`link_type=text`）。
- 画像とテキストリンクは各4件の `href` すべてで `pc=` をデコードした。3件が指定商品URLと完全一致し、1件（「楽天で購入」ボタン）は楽天側が付与する標準パラメータ `?scid=af_pc_bbtn` 付き。`link_type=picttext` を確認した。既存の mic／light 記事の画像スニペットも同一形式。
- 同一製品のテキスト・画像つきスニペットは同じ ichiba ID で、製品間では ichiba ID がすべて異なる。既存リンクの ID 流用、URL だけの差し替えは行っていない。
- me_id は `/link/pc/item` で弾かれず、5製品すべて正しい商品ページが表示されたため、「URLを入力してリンクを作成」経路への切り替えは不要だった。
