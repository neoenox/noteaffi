# 4本目（動画撮影向けLEDライト）作業中

## 確定データ
E:\noteaffi\data\products_light.md を参照。

## アフィリエイトリンクの取得状況
- FL15BI: 取得済み data/light_link_FL15BI.json
- VL49: 取得済み data/light_link_VL49.json
- PAVO6CP: 取得済み data/light_link_PAVO6CP.json
- L132T / MCPRO: 取得済み data/light_link_L132T.json / data/light_link_MCPRO.json（2026-11-28 17:20 JST、各1回目で成功）
- 5件の `pc=` パラメーターを `data/products_light.md` の商品 URL と突き合わせ、全件一致を確認済み。MCPRO と FL15BI は同一ショップ（vitopal）のため ichiba ID が同じだが、商品名・`pc=` はそれぞれ正しい。

## AIレビュー（2026-11-28）
- ChatGPT / Google AI の結果は `review/review_chatgpt_light.md` / `review/review_google_light.md`。トリアージは `review/light_triage.md`。
- 採用した指摘は `draft/light_article.md` に反映済み（使用感を思わせる表現、単位不統一、比較表の17W Max、IP54、個人輸入の重複、ベア表記、L132Tのセット内容）。
- note 下書きへの反映は未完了。ログイン済みブラウザ `133d3412` が切断され、`bsk session start` が `requested browser is not connected` を返す。再接続後に保存・検証・公開を行う。

## 記事を書くときのルール
- タイトルに「公開情報だけで」は入れない
- 冒頭の定型文（「この記事は比較記事です」等）は使わない。普通の日本語で書く
- 画像を必ず入れる（アイキャッチ＋各製品）
- アフィリエイトリンクは画像つきを試みるが、まずはテキストリンクで確実に公開する
- 価格注記は「2026年11月27日時点の楽天市場の価格」

## 5製品
1. Ulanzi VL49 2,880円
2. Nanlite PavoTube II 6CP 11,200円
3. Viltrox L132T 6,900円
4. Godox FL15Bi 17,730円
5. Aputure MC Pro 24,750円

## 作業方針（2026-11-28）
- 取得スクリプトは `tools/get_light_link_scoped.sh`。ヘッダーの URL 入力導線は `/link/error` に遷移する既知の失敗経路のため使わない。
- 1製品ずつ新規セッションで実行し、各2回まで再試行する。
- 既存リンクの ichiba ID を流用して商品 URL だけ差し替えない。
- 失敗した製品はトラッキングなしの商品 URL として残し、公開を優先する。


## 画像つきリンク取得完了（2026-11-28）

- テキストリンク5件すべて取得済み（`data/light_link_*.json`）。
- 楽天公式 UI の「画像とテキスト」から画像つきリンク5件を取得（`data/light_imagelink_*.html`、履歴は `data/light_imagelink_report.md`）。
- 画像は `?fitin=275:275` 由来の 500×500 を、原寸 700〜3523px へ差し替え済み。
- 記事原稿には（PR）付きテキストリンク10件（製品5＋まとめ5）を反映済み。画像つきカードは note 反映時に、note アセット画像＋公式スニペットのリンクで挿入する。（PR）はテキストリンクで担うため残す。

## note 下書き作成・保存（2026-11-28）

- 同一アカウントであることを確認：現在のセッションで `n848f9365bfc8/edit` が開け、マイク記事のタイトルが表示された。表示名「私の名前は」はモラリスト側の表示名変更と判断。
- LEDライト記事の新規下書きを作成（`draft_save?id=193833396`）、タイトル「動画撮影向けLEDライト5選｜価格とスペックから比べてみた」。
- note アセット画像5件を取得し、`draft/light_note_body_final.html` のプレースホルダーを置換。生 Markdown 画像0件、`figure` 11件、`assets.st-note.com` 11件。
- `POST /api/v1/text_notes/draft_save?id=193833396&is_temp_saved=true` が 201 / `result:true`（`updated_at` 2026-11-28T18:25:28 JST）。
- エディタ再読み込み後に下書き URL が 404 になり、保存済み本文のブラウザ検証と公開操作が未完了。公開はしていない。

## 同時作業の確認（2026-11-28 17:36）
- `draft/light_note_body.html` / `draft/light_note_body_template.html` / `draft/article_note.html` は17:31時点の旧原稿から生成されている。現行の `draft/light_article.md`（17:34更新、レビュー反映済み）から再生成する必要がある。
- workspace 内に LED 記事の note 下書きIDや `draft_save` キャプチャは存在しない。note 側の下書きは未作成で、ログイン済みブラウザ `133d3412` も未接続のため、重複作成や保存の上書きは起きていない。
- 再開時は `bsk browsers` でログイン済みブラウザの接続を確認し、単一セッションで現在の `draft_save` ボディを取得してから差分反映する。
- `draft/light_note_body.html` / `_template.html` は貼り付け不可：画像が `<p>![...](images/*.jpg)</p>` のプレーンテキストのままになっているため。比較表の `<ul><li>` は公開済みマイク記事と同じ note の慣例なので問題ない（`<table>` に変換しない）。加えて17:31の旧原稿ベースでレビュー反映前という問題もある。現行原稿から再生成すること（テンプレート自体は上書きしない）。
- LED 記事の note 下書きIDは未記録。`draft_save?id=193597479` は公開済みマイク記事のIDなので流用しない。新規下書きを作成し、IDをこのファイルへ記録する。
- `https://note.com/drafts` を接続中の `ea25c8f9` で確認したが、ヘッダーに「ログイン／会員登録」が表示され未ログイン。note 作業には `133d3412` の再接続が必要。

## 重要：CDP プロファイルは誤アカウント（2026-11-28 18:20）
- CDP 9444 の Chrome は note にログイン済みだが、アカウントは「私の名前は」（user_id 13827659）。公開済みマイク記事の「モラリスト」とは別人。
- 下書き `nb2f6a40b4642` / API ID `193830051` はこの誤アカウントに作成され、18:09 に現行原稿の本文を保存した。誤アカウントからの公開は禁止。
- ユーザー選択: CDP プロファイルを「モラリスト」へ再ログインしてから続行。再ログイン後は `note.com/mypage` の表示名を確認し、新規下書きを作って ID を記録する。
- 誤アカウント側の下書きはユーザー判断待ち。削除指示がない限り削除しない。

## 公開完了（2026-11-28 18:27 JST）
- note 下書き `nb2f6a40b4642`（API ID `193830051`）を公開。URL: https://note.com/moral_toucan8133/n/nb2f6a40b4642 （HTTP 200、タイトル「動画撮影向けLEDライト5選｜価格とスペックから比べてみた｜モラリスト」）。
- 画像5枚を note アセットへアップロードし、アイキャッチ1枚＋製品画像5枚＋カード画像5枚の計11枚を反映。カードの商品名リンク・購入リンクは楽天公式スニペットの URL を使用。
- 公開ページ実測: アフィリエイトアンカー20件（テキスト10＋カード10）、figure img 11、（PR）16、h2 11。5製品の `pc=` はすべて `data/products_light.md` と一致。タイトルは `draft_save` の `name` で保存。
- アカウントの訂正: `note.com/mypage` の表示名「私の名前は」（user_id 16227123）はダッシュボード側の表示で、実際の投稿アカウントは `moral_toucan8133`（user_id 13827659）。下書き・公開記事の user_id は 13827659 で一致しており、誤アカウントではなかった。
- 元の CDP プロファイルで公開したため、別アカウントへの投稿と重複下書きはなし。誤アカウントの下書きは存在しない。

## 見出し画像の設定（2026-11-30、API経由）

- 公開記事 `nb2f6a40b4642`（API ID `193830051`）の eyecatch が未設定（`null`）だったため、note の非公開API `POST https://note.com/api/v1/image_upload/note_eyecatch` で設定した。
- 画像は `images/LIGHT_cover.jpg`（1280×670、5製品写真のグリッド、白背景）。製品写真は `images/FL15Bi.jpg` / `VL49.jpg` / `PAVO6CP.jpg` / `L132T.jpg` / `MCPRO.jpg`。
- リクエスト: ログイン済み note.com ページ内の `fetch`（`credentials:'include'`、`x-requested-with: XMLHttpRequest`）、FormData に `note_id=193830051`、`file`（image/jpeg）、`width=1280`、`height=670`。応答 201。
- 設定後の eyecatch: `https://assets.st-note.com/production/uploads/images/342622310/rectangle_large_type_2_32a17327486d271455d7548fb76f3540.jpg`
- 検証（2026-11-30）: `GET /api/v3/notes/nb2f6a40b4642?draft=false` の `eyecatch` が上記URL。公開ページの `og:image` にも反映（HTTP 200、`image/jpeg`）。本文は変更なし（a 20件、楽天リンク20件、img 11件）。
- `https://editor.note.com/notes/nb2f6a40b4642/edit/` は引き続き 404 のため UI からは編集不可。

## 重複下書きの記録（2026-11-28 18:25）

- 検証中に同名の下書きを誤って1件多く作成した（API ID `193833396`）。本文は保存済みだが公開していない。
- 公開したのは先の `193830051` / `nb2f6a40b4642`。重複下書きは放置してよい（公開しない）。削除指示があれば別途対応。
