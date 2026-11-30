# まとめ記事（7つのこと／予算別）作業台帳

対象の公開記事2本。どちらも「公開中のnote記事すべての見出し画像チェック（2026-11-30）」で eyecatch が未設定と判明し、同日 API で設定した。本文は変更していない。

| 記事 | note キー | API ID | 公開日時 |
|---|---|---|---|
| 動画撮影の機材を買う前に確認する7つのこと｜マイク・ライト・三脚・アームの失敗回避 | `nc18d4864cb0b` | 194097266 | ― |
| 動画撮影の機材を予算別に選ぶ｜1万円以下・1〜2万円・2万円以上の実売例 | `n98a234cad1f3` | 194083982 | ― |

## 見出し画像の設定（2026-11-30、API経由）

使用した非公開APIは LED 記事・アーム記事と同じ `POST https://note.com/api/v1/image_upload/note_eyecatch`。実行主体はログイン済み note.com ページ内の `fetch`（`credentials:'include'`、`x-requested-with: XMLHttpRequest`）。

### 1. 動画撮影の機材を買う前に確認する7つのこと（`nc18d4864cb0b`）

- 使用画像: `images/LIGHT_SEVEN_cover.jpg`（1280×670、JPEG、93,361 bytes）
  - 白背景＋紺帯（上下に紺／オレンジのアクセントライン）。見出し「動画撮影の機材を買う前に／確認する7つのこと」、サブ「マイク・ライト・三脚・アームの失敗回避」、下部に1〜7の番号チップ（紺・オレンジ交互）。
  - 生成方法: Pillow で描画。日本語フォントは `tmp/fonts/NotoSansJP.ttf`（Noto Sans JP 可変フォント、Google Fonts から取得、リポジトリ外の一時領域）。
- アップロード: `note_id=194097266`、`file`（image/jpeg, eyecatch.jpg）、`width=1280`、`height=670` → **応答 201**
- 設定後の eyecatch:
  `https://assets.st-note.com/production/uploads/images/342625872/rectangle_large_type_2_f4560f33dd89870a994f1b4ca249248f.jpg?fit=bounds&quality=85&width=1280`
- 検証: `GET /api/v3/notes/nc18d4864cb0b?draft=false` の `eyecatch` が上記URL（設定前 `null`）。公開ページ `https://note.com/moral_toucan8133/n/nc18d4864cb0b` の `og:image` も同一URL。画像アセットは HTTP 200 / `image/jpg`（71,235 bytes）。本文は 4,972文字でアップロード前後一致（`bodySame: true`）。

### 2. 動画撮影の機材を予算別に選ぶ（`n98a234cad1f3`）

- 使用画像: `images/LIGHT_BUDGET_cover.jpg`（1280×670、JPEG、87,014 bytes）
  - 白背景＋紺／オレンジのアクセントライン。見出し「動画撮影の機材を／予算別に選ぶ」、サブ「1万円以下・1〜2万円・2万円以上の実売例」、下部に3区分の角丸バッジ（1万円以下＝オレンジ、1〜2万円＝青、2万円以上＝紺）。
- アップロード: `note_id=194083982`、`file`（image/jpeg）、`width=1280`、`height=670` → **応答 201**
- 設定後の eyecatch:
  `https://assets.st-note.com/production/uploads/images/342625878/rectangle_large_type_2_86c60a244dbff05cc8c0085772b293bc.jpg?fit=bounds&quality=85&width=1280`
- 検証: `GET /api/v3/notes/n98a234cad1f3?draft=false` の `eyecatch` が上記URL（設定前 `null`）。公開ページ `https://note.com/moral_toucan8133/n/n98a234cad1f3` の `og:image` も同一URL。画像アセットは HTTP 200 / `image/jpg`（66,160 bytes）。本文は 9,995文字でアップロード前後一致（`bodySame: true`）。

## 全記事チェックの記録（2026-11-30）

- `GET /api/v2/creators/moral_toucan8133/contents?kind=note` で公開記事12件を列挙し、各記事を `GET /api/v3/notes/{key}?draft=false` の `eyecatch` で確認。
- 未設定は上記2件のみ。他の10件は設定済み（`nbe494b25fd44` / `n9cf3aecd1bd3` / `nb5a972d0a92c` / `ned69433ec6c4` / `naa6b0cd87405` / `necdc63b9b2eb` / `nb2f6a40b4642` / `n848f9365bfc8` / `n68dfb8b64bd7` / `naa7760fa42f8`）。
- 一覧APIは未設定記事にも共通フォールバック画像 `https://assets.st-note.com/img/1795856803-VYhb7ex8zZ5mnRlkBWJAENrw.jpg` を返すため、設定有無の判定には `api/v3` の `eyecatch` を使う。
- この2記事の編集画面（`https://editor.note.com/notes/{key}/edit/`）は 404 で、UI からの編集は不可。
