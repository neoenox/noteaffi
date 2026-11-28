# LEDライト記事 画像つきリンク取得履歴（2026-11-28）

楽天アフィリエイトの公式 UI（「画像とテキスト」）から取得した HTML スニペット。各ファイルは1行の `<table>` カードで、商品画像・商品名リンク・「楽天で購入」リンクを含む。

| 製品 | ファイル | バイト | 商品URL |
|---|---|---|---|
| Ulanzi VL49 | `data/light_imagelink_VL49.html` | 3,241 | https://item.rakuten.co.jp/ulanzi/vl49-white/ |
| Nanlite PavoTube II 6CP | `data/light_imagelink_PAVO6CP.html` | 3,382 | https://item.rakuten.co.jp/vanlinks-shop/pavotube-ii-6cp/ |
| Viltrox L132T | `data/light_imagelink_L132T.html` | 3,315 | https://item.rakuten.co.jp/emuland-store/h4nwdwvdfzrkdq34oss22dumbu/ |
| Godox FL15Bi | `data/light_imagelink_FL15BI.html` | 3,402 | https://item.rakuten.co.jp/vitopal/gdx-fl15bi/ |
| Aputure MC Pro | `data/light_imagelink_MCPRO.html` | 3,366 | https://item.rakuten.co.jp/vitopal/apu-mcpro/ |

取得スクリプト: `tools/get_light_imagelink_scoped.sh`（scope `lightimg`）。既存の ichiba ID は流用していない。

## note への反映方針

- note は `<table>` と外部画像（`hbb.afl.rakuten.co.jp` / `tshop.r10s.jp`）を保存時に除去する。
- そのため、カード画像はローカルの高解像度画像（`images/*.jpg`）を note アセットへアップロードし、その URL を使う。
- カード内の商品名リンクと「楽天で購入」リンクは公式スニペットの URL を維持する。
- （PR）表記は直前に残すテキストリンク（`link_type=text`）で担う。テキストリンクを消さないこと。
