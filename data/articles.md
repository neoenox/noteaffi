# 記事の台帳（正本）

公開済み記事の「記事名・note キー・API ID・公開URL」を1箇所にまとめた表。
`data/*_status.md`（記事ごとの作業履歴）や `docs/IMPLEMENTATION_MAP.md` からここを参照する。
新しい記事を公開したら、この表に1行足す（`tools/check_map.py` が抜けを検出する）。

- キー（`nXXXX`）は note の記事キー。編集画面は `https://editor.note.com/notes/<キー>/edit/`。
- API ID は `text_notes/draft_save?id=<ID>` に使う数値ID。**キーとIDは別物**（取り違えると別記事を上書きする）。
- 編集画面が404になる記事がある（キー指定のAPIでは読める）。その場合もこの表のIDは有効。

| 記事 | note キー | API ID | 公開URL |
|---|---|---|---|
| スマホ動画の保存・転送・バックアップで差が出る外付けSSD5選 | `n516ac2ee59e8` | 194197758 | https://note.com/moral_toucan8133/n/n516ac2ee59e8 |
| 動画収録・配信向けモニターヘッドホン5選｜価格と仕様で比べる | `nbe494b25fd44` | 194135939 | https://note.com/moral_toucan8133/n/nbe494b25fd44 |
| 動画収録・配信向けUSBオーディオインターフェース5選｜価格と仕様で比べる | `n9cf3aecd1bd3` | 194129638 | https://note.com/moral_toucan8133/n/n9cf3aecd1bd3 |
| マイク用ポップフィルター／ウィンドスクリーン5選｜価格と仕様で比べる | `nb5a972d0a92c` | 194051472 | https://note.com/moral_toucan8133/n/nb5a972d0a92c |
| 配信・Web会議向けのWebカメラ5選｜価格と仕様で比べてみた | `ned69433ec6c4` | 194040801 | https://note.com/moral_toucan8133/n/ned69433ec6c4 |
| おすすめ5選｜動画制作向けUSBマイク | `n848f9365bfc8` | 193597479 | https://note.com/moral_toucan8133/n/n848f9365bfc8 |
| 動画撮影向けのマイクアーム／ブームアーム5選｜価格と仕様で比べてみた | `naa6b0cd87405` | 194026932 | https://note.com/moral_toucan8133/n/naa6b0cd87405 |
| 動画撮影向けの三脚・スタンド5選｜価格と仕様で比べてみた | `necdc63b9b2eb` | 194023533 | https://note.com/moral_toucan8133/n/necdc63b9b2eb |
| 動画撮影向けLEDライト5選｜価格とスペックから比べてみた | `nb2f6a40b4642` | 193830051 | https://note.com/moral_toucan8133/n/nb2f6a40b4642 |
| おすすめ5選｜動画編集向けモバイルモニターをスペックで比較 | `n68dfb8b64bd7` | 193435831 | https://note.com/moral_toucan8133/n/n68dfb8b64bd7 |
| Switch2 キャプチャーボード おすすめ5選｜4K60で録るならどれ？ | `naa7760fa42f8` | 193325642 | https://note.com/moral_toucan8133/n/naa7760fa42f8 |
| 動画撮影の機材を買う前に確認する7つのこと｜マイク・ライト・三脚・アームの失敗回避 | `nc18d4864cb0b` | 194097266 | https://note.com/moral_toucan8133/n/nc18d4864cb0b |
| 動画撮影の機材を予算別に選ぶ｜1万円以下・1〜2万円・2万円以上の実売例 | `n98a234cad1f3` | 194083982 | https://note.com/moral_toucan8133/n/n98a234cad1f3 |

## 記事ごとの作業ファイル

| 種類 | 場所 | 例 |
|---|---|---|
| 作業台帳 | `data/<topic>_status.md` | `data/arm_status.md` |
| 製品の確定データ | `data/products_<topic>.md` | `data/products_arm.md` |
| 原稿 | `draft/<topic>_article.md` | `draft/arm_article.md` |
| AIレビュー結果 | `review/review_<topic>_*.md` | `review/review_mobile_monitor.md` |

命名は記事によって揺れている（`data/link_16MR70.json` など）。**既存ファイルはリネームしない**（参照が切れる）。
新規は上の形に揃える。
