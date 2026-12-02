# 実装マップ（正本）

このリポジトリは「note 記事を制作・公開するための作業場」であり、アプリケーションではない。
コードは `tools/` の補助スクリプト、成果物は `draft/`（原稿）・`data/`（確定データと作業台帳）・`review/`（AIレビュー結果）。

**新しい処理を書く前に、この表の該当行を使う。表に無いものだけ新規に書く。**
新規に書いたら、この表に1行足すこと（表に無いスクリプトは「誰も使わない実装」として扱う）。

## 何をするときにどれを使うか

| したいこと | 使うもの | 備考 |
|---|---|---|
| 楽天アフィリエイトの**テキストリンク**を公式UIから取得 | `bash tools/rakuten_link.sh --kind text --scope S --name N --me ME --item ITEM [--sc2id ID] --expected URL` | 出力は既定で `data/S_text_N.json`。`ut` は表示設定のみ。`--sc2id` は計測IDを公式UIで選び、生成物にIDが入らなければ exit 1（URLへの後付けはしない） |
| 同・**画像＋テキストリンク**（HTML断片） | `bash tools/rakuten_link.sh --kind image ...` | 出力は既定で `data/S_image_N.html` |
| 記事ごとのスコープを分けたい | `--scope` を記事ごとに変える（例 `light`, `armlink`, `tripimg`） | 並行実行時のセッション衝突を避けるためのもの。記事の識別子ではない |
| 公開前の**本文チェック** | `python3 tools/validate_content.py FILE...` | alt・直リンク・（PR）・見出しレベル。合格しない限り公開しない |
| 新規記事の本文チェック（厳しめ） | `python3 tools/validate_content.py --strict FILE` | （PR）をリンクの外に置く規約まで検査する |
| すべての機械チェック | `bash tools/check.sh` | 構文・リンク取得テスト・本文チェック・本文チェック自体のテスト |
| この表と実ファイルのズレ検出 | `tools/check_map.py`（`python3 tools/check_map.py`） | `check.sh` から実行される。未記載のツールを足すと FAIL する |
| AIレビュー（ChatGPT / Google AI） | `python tools/ai_review_common.py draft/X.md --slug X` | `ytkit.review` と CDP 接続の Chrome が必要。観点の正本は `review/prompt.md` |
| YouTube Studio の Ask Studio に質問 | `tools/ask_studio_common.py`（`python tools/ask_studio_common.py "質問" --slug S`） | 同上（ブラウザ必須）。返答は `review/ask_studio_S.md` |
| note への反映 | `tools/note_publish.sh`（`bash tools/note_publish.sh --key KEY --api-id ID --body FILE`） | validate_content → `POST /api/v1/text_notes/draft_save?id=<数値ID>`（ブラウザの `note.com` オリジンから `fetch(credentials:'include')`、`X-Requested-With: XMLHttpRequest` 付き、`name` を必ず送る）→ `editor.note.com/notes/<key>/publish/` の「更新する」→ check_live_bodies。タイトル未指定時は `data/articles.md` の1列目から引く。ブラウザ (bsk) 必須。**note はログイン済み**（モラリスト／2026-11-30 確認）なので、ログイン状態を人に聞かない（[AGENTS.md](../AGENTS.md) の「実行環境」） |
| 再公開した本文を**元に戻す**（ロールバック） | [docs/ROLLBACK_REPUBLISH.md](ROLLBACK_REPUBLISH.md) | 戻すのは控え・`draft_save`・公開の3か所。復元元は「直前のコミット」「`data/drafts/2026-11-30`」「note の履歴」の順に使う |
| リンク抽出のJS（`rakuten_link.sh` が内部で使う） | `tools/getlink.js` | 直接実行しない。抽出条件を変えるときだけ触る |
| 計測IDの選択のJS（`--sc2id` が内部で使う） | `tools/set_sc2id.js` | 直接実行しない。`__SC2ID__` をスクリプトが置換して評価する。選べなかったかは生成物で判定し、IDが入っていなければ exit 1 |
| 記事キー・API ID・公開URLを調べる | **`data/articles.md`**（13記事の台帳） | キーと数値IDは別物。取り違えると別記事を上書きする |
| 公開ページの本文が控え（`data/bodies`）と一致しているか確認 | `python3 tools/check_live_bodies.py` | 台帳のURLを取得し、本文テキストと楽天アフィリエイトURLの並びを控えと比較する。ネットワーク必須なので `tools/check.sh` には入れない（回帰テストだけを常時実行） |
| 価格の確認日が古くなっていないか検査 | `tools/check_price_freshness.py`（`python3 tools/check_price_freshness.py`） | `data/bodies` の「YYYY年M月D日時点」を拾い、既定14日より古い確認日を FAIL にする。閾値は `--days` で変える。楽天のイベント前後は `--days 3` で絞る |
| 同じ商品を複数記事で使っているときの価格の食い違いを検出 | `tools/check_price_consistency.py`（`python3 tools/check_price_consistency.py`） | `data/bodies` から、見出し単位または行単位で「商品URLと価格」が1対1に定まる箇所だけを拾う。2記事以上で価格が取れた商品が食い違えば FAIL。構造上あいまいな箇所は推測せず、比較できた数と未比較を必ず出す。**ネットワーク不要**なので `check.sh` から実行 |
| 記事間のリンクと商品の共用（カニバリ候補）を見る | `tools/link_graph.py`（`python3 tools/link_graph.py`） | 孤立記事・関連リンクの無い記事・同じ商品を2記事以上で使っている組を出す。`--json` で機械読み取り |
| リンク先の商品ページが生きているか確認 | `tools/check_link_targets.py`（`python3 tools/check_link_targets.py`） | アフィリエイトURLの `pc=` を取得して 404 等を検出する。**ネットワーク必須**なので `check.sh` には入れない。`--list` は取得せず対象だけ出す。取得失敗と 403・429（アクセス制限・レート制限）は「判定不能」に数え、死んだリンクが0件なら終了コード2。分類は `tools/tests/check_link_targets_test.sh` で固定する |
| 新規記事の作業ファイルを作る | `tools/new_article.py`（`python3 tools/new_article.py <topic> --system <系統>`） | `data/products_<topic>.md`・`draft/<topic>_article.md`・`data/<topic>_status.md` の雛形を作る。既存は上書きしない（`--force`）。作業記録の見出しは下の「作業台帳の見出し」で固定 |
| 台帳を読むコードを書きたい | `tools/article_registry.py`（`import article_registry`） | 台帳の書式を知っているのはこのファイルだけ。直接正規表現を書かない |
| 記事の型（結論・比較表・情報源など）と価格確認日を一覧したい | `python3 tools/article_report.py` | 台帳と `data/bodies` から `data/article_type_report.md` を生成する。**生成物は手で編集しない**。記事本文は書き換えない |
| 楽天リンクと記事の対応表がほしい | 同コマンドが `data/affiliate_links.md` を生成 | 記事別に成果を見るには計測IDが必要で、既存リンクには付いていない、という前提もここに書いてある |
| どの記事にどの計測IDを付けるか知りたい | `data/measurement_ids.md`（正本。手で管理） | 単位は系統ごと（ADR 0003）。記事を台帳に足したら必ず1行載せる。`tools/check_map.py` が「台帳の全記事がちょうど1回」とIDの重複・書式を検査する |
| その回帰テスト（集計・対応表・pc= なしの検出） | `bash tools/tests/article_report_test.sh` | フィクスチャだけで動く（ネットワーク不要）。`check.sh` から実行される |
| 生成物が本文とずれていないか（古くなったら気づく） | `bash tools/tests/article_report_fresh_test.sh` | 本文・台帳から再生成し、`data/` の2ファイルと diff する。差分があれば FAIL。`check.sh` から実行される |
| 記事の状態・決定の記録 | `data/<topic>_status.md`（作業台帳） | 見出しの正本は `tools/new_article.py` の `STATUS_HEADINGS`（確定データと出典／除外した未確認項目／リンク・画像の状況／公開と検証／更新履歴）。既存10本は作成時の様式のままで、書き換えない。キーとIDは `data/articles.md` を見る |
| 商品の確定データ（価格・shopId・itemId） | `data/products_<topic>.md` | 価格には必ず確認日を書く |
| 作業の進捗・決定・残件 | `docs/PROGRESS.md` / `docs/ADR/` / `docs/TASK_POOL.md` | この3つが運用の正本 |
| 媒体として何を優先するか（方針） | `docs/STRATEGY.md` | 数値は持たない。方針を変えたら更新日も直す |
| 週次記録が止まっていないか確認 | `tools/check_funnel_staleness.py`（`python3 tools/check_funnel_staleness.py`） | 「3. 週次サマリ」の最新行が既定14日以上前なら FAIL（終了コード1）。週次サマリが空なら 2。日本時間の日付で判定し、`--days`・`--today` で変えられる。人の記録が前提なので `check.sh` には入れず、`.github/workflows/price-freshness.yml` が毎週月曜に実行する |
| 週次のPV・クリック・成約の記録 | `data/funnel.md` | 毎週月曜に追記する。取れない値は「—」（0と区別する）。記事を台帳に足したら記事別表にも1行足す（`tools/check_map.py` が漏れを検査する） |
| 週次記録を**どの画面から**取るか（月曜の手順） | [docs/FUNNEL_WEEKLY_SHEET.md](FUNNEL_WEEKLY_SHEET.md) | 欄ごとの取得元の画面・記入順・所見を書く前の判断規則・12/28 までの4回。計測ID別のクリックは出ない（ADR 0003） |
| 公開・更新のたびに出す **X のスレッド**の文面 | [docs/X_THREAD_SHEET.md](X_THREAD_SHEET.md) | 3ポストの型と系統別の固定タグ。記事URLは `data/articles.md` から、本文は触らない。配信したら `data/funnel.md` §1 のメモに1行 |

## 旧コマンドからの移行（`get_*_scoped.sh` は削除済み）

2026-11-30 に7本の旧スクリプトを削除した。古い手順書（`data/*_status.md`）に残っているコマンドは、
次のように読み替える。動作は同じで、出力先だけが既定で `<scope>_<kind>_<NAME>` になる。

| 旧コマンド | 新しいコマンド |
|---|---|
| `get_light_link_scoped.sh NAME ME ITEM URL` | `rakuten_link.sh --kind text --scope light --name NAME --me ME --item ITEM --expected URL` |
| `get_arm_link_scoped.sh ...` | 同 `--kind text --scope armlink --session ARMLINK_SESSION` |
| `get_tripod_link_scoped.sh ...` | 同 `--kind text --scope triplink` |
| `get_light_imagelink_scoped.sh ...` | 同 `--kind image --scope lightimg` |
| `get_arm_imagelink_scoped.sh ...` | 同 `--kind image --scope armimg --session ARMIMG_SESSION` |
| `get_tripod_imagelink_scoped.sh ...` | 同 `--kind image --scope tripimg` |
| `get_imagelink_scoped.sh ...`（mic） | 同 `--kind image --scope rakuten --session jnfl` |

## 標準の形（新規記事1本ぶんの流れ）

1. `python3 tools/new_article.py <topic> --system <系統>` で雛形を作る（products・draft・status の3つ）。
   `data/products_<topic>.md` に確定データを書く（価格＋確認日、shopId、itemId、me_id。**推測で埋めない**）。
2. `data/measurement_ids.md` で記事の系統を確認し、計測IDを1つ決める。新しい系統なら `data/measurement_ids.md` に系統行を足してから進む。リンク作成時にそのIDを必ず選ぶ（短縮URLでは選べない）。
3. 商品ごとに `tools/rakuten_link.sh` でテキストリンク（必要なら画像リンクも）を取得する。記事単位IDで分けたいときは `--sc2id <計測ID>` を付け、取得したURLにその計測IDが入っているか（＝スクリプトが exit 0 で終わったか）を確認する。
4. `draft/<topic>_article.md` を書き、`{{LINK_XXX}}` を取得したURLに置換する。
5. `python3 tools/validate_content.py --strict <本文HTML>` を通す。
6. `python tools/ai_review_common.py` でレビューし、指摘を反映する。
7. note に反映し、`python3 tools/check_live_bodies.py` で控えと一致することを確認する（控えを更新する）。
8. `data/<topic>_status.md` に「何を・いつ・どの計測IDで」記録する。

## 反映したあとの突き合わせ

`data/bodies/*.html` は「公開本文の控え」。`tools/check.sh` はこの控えだけを見るので、控えが実物と
ずれると、以降の機械チェックは存在しない文章を検査し続ける（今回直した「情報源の欠落」「価格の日付ずれ」は
この経路で再発する）。

note へ反映したら `python3 tools/check_live_bodies.py` を実行し、全記事「一致」を確認してから作業を終える。
ずれていたら、公開側を直すか控えを更新する。どちらも人が判断する（勝手に再公開しない）。

## 検査の回帰テスト（`tools/tests/`）

`tools/check.sh` が次の順に実行する。どれもフィクスチャだけで動く（ネットワーク不要）。

- `tools/tests/check_price_freshness_test.sh` — 古い確認日・確認日なしで FAIL する
- `tools/tests/check_link_targets_test.sh` — 403・429 を「判定不能」、404・410 を「リンク切れ」に分類する（HTTP は差し替え）
- `tools/tests/check_price_consistency_test.sh` — 同じ価格なら通り、記事間で食い違えば FAIL する。あいまいな箇所は比較しない
- `tools/tests/check_map_measure_test.sh` — 計測ID表の書式・重複・台帳との対応漏れで FAIL する
- `tools/tests/new_article_test.sh` — 雛形の3ファイルを作り、既存を上書きしない
- `tools/tests/check_funnel_staleness_test.sh` — 日付を固定し、14日前なら FAIL、判断ログの日付は数えない、週次サマリが空なら終了コード2
- `tools/tests/check_map_tmp_test.sh` — `tools/` 直下に `tmp_` 接頭辞のファイルを置くと `check_map` が FAIL する
- `tools/tests/check_map_underscore_test.sh` — `_` 始まりやサブディレクトリに隠したコードも台帳外なら FAIL し、`_*.txt` の調査メモは残せる
- `tools/tests/note_publish_test.sh` — `note_publish.sh` のスタブ回帰テスト（bsk スタブ、引数・スキップ・失敗経路、ネットワーク不要）

## 価格を再確認する時期

`python3 tools/check_price_freshness.py` は、本文の「YYYY年M月D日時点」が既定14日より古ければ FAIL にする。
ただし**`check.sh` には入れていない**。価格の更新は再公開を伴う人の判断なので、他人の無関係な作業まで赤くしないため。
公開前に単体で流すほか、`.github/workflows/price-freshness.yml` が毎週月曜 09:00（日本時間）に自動で流す。
週1回の確認を忘れないための仕組みで、赤くなった記事の再公開は従来どおり人が判断する。

- 楽天の大型イベント（スーパーセール・お買い物マラソン等）の前後は `--days 3` で絞る。
  日程は年ごとに変わるので、この文書に日付を書かず、対象記事の系統（`data/measurement_ids.md`）ごとに確認する。
- 古いと出た記事は、`python3 tools/link_graph.py` の商品共用と合わせて「どの記事から直すか」を決める。

## 触ってはいけないもの

- **公開済み記事の本文**（`data/bodies/*.html` は公開本文の控え。チェックの入力なので消さない）。表記統一のためだけの再公開はしない。再公開が必要な変更は人が判断する。
- `review/prompt.md` のレビュー観点（AIレビューの外部契約。変更はレビュー結果の比較可能性を壊す）。
- `data/alt_map.json` のキー（記事キー→画像altの対応。作り直すと過去の対応が切れる）。
- `data/products_*.md` の確定値（価格・型番）。更新は「新しい確認日を足す」形で行い、上書きしない。

## レビュー観点と機械チェックの対応

`review/prompt.md` は AI に渡す観点の正本（観点A〜L）。そのうち**機械で判定できるものだけ**を
`tools/validate_content.py` が受け持つ。`review/prompt.md` 自体は AI に丸ごと送られるため、
機械チェックの話を書き足さない（プロンプトが変わり、過去のレビュー結果と比較できなくなる）。

| review/prompt.md の観点 | 機械チェック | 備考 |
|---|---|---|
| 画像の alt | `validate_content.py` の alt 検査 | 完全一致ではなく「空でないこと」だけ |
| アフィリエイト以外の購入導線 | 直リンク検査 | 楽天商品ページへの直リンクのみ検出 |
| （PR）表記 | セクション単位の存在＋二重表記＋`--strict` の配置 | ステマ規制の明示はここで担保 |
| 見出し構成 | 見出しレベルの飛び | 内容の妥当性（順序・重複）は人の判断 |
| 価格・出典・定型句・読みやすさ | **なし** | AIレビューと人が見る |

## 整理前の旧スクリプト

`tools/` には 2026-11-30 より前の一度きりの調査スクリプトが残っている（PowerShell の `.ps1` など）。
使うものの一覧は上の表だけ。それ以外の `.sh` / `.py` / `.js` / `.ps1` の在庫は
[legacy-tools.txt](legacy-tools.txt) にあり、**新しい作業では使わない**。

- 新規ファイルは `legacy-tools.txt` に足さない。使うなら上の表に1行足す（`tools/check_map.py` が未記載を止める）。
- 使い捨ての調査スクリプトは **`tmp/`** に置く（配下は `.gitignore` 済み）。`tools/` 直下の `tmp_` 接頭辞は廃止し、`tools/check_map.py` が FAIL にする（2026-12-01 に 53本を削除）。
- `_` 始まりのコードも同じ扱い。`tools/check_map.py` は `tools/` 配下をサブディレクトリまで再帰的に見て、台帳と突き合わせる（2026-12-01 に片道スクリプト10本を削除）。コードでない調査メモ・画像・ログ（`_*.txt` など）は対象外で、そのまま残してよい。
- 旧スクリプトを消したら `legacy-tools.txt` の行も消す（残っていると FAIL する）。

## 既知の未統一（記録のみ・触らない）

| 項目 | 現状 | 決定 |
|---|---|---|
| （PR）の置き場所 | 6本はリンク直前に独立テキスト、7本はリンクのラベル内 | 新規は「ラベル外・直前」を標準（`--strict`）。既存7本は再公開リスクを避けて現状維持 |
| 価格の確認日 | 11/27〜11/30 の4種類（1本は11/27と11/28が混在）。13本すべてに「時点」表記あり | 記事ごとに取得時点が違うため許容。新規は「YYYY年M月D日時点の楽天市場」で統一 |
| 「情報源」セクション | 13本すべてあり（2026-11-30 にモニター・キャプチャーへ追加して解消）。ただし「（確認日：…）」が付いているのは9本 | 新規は必須。書式は製品ごとに「製品名：メーカー公式 URL ／ 楽天の商品ページ URL」 |
| 作業台帳の見出し | 既存10本は同じ節を手で複製していて、節名も揺れている（「確定済みの価格・商品」「確定データ」「使用した出典」など） | 2026-12-01 に固定の見出しを決めた。新規のみ「確定データと出典／除外した未確認項目／リンク・画像の状況／公開と検証／更新履歴」に揃える（正本は `tools/new_article.py`、回帰テストは `tools/tests/new_article_test.sh`）。既存10本は書き換えない |
| データファイル名 | `light_link_X.json` / `webcam_link_X.json` / `link_16MR70.json` が混在 | `rakuten_link.sh` の既定は `<scope>_<kind>_<NAME>`。既存ファイルはリネームしない（参照が切れる） |
| 使い捨てスクリプト | コードは0本（`tmp_*.js` 53本と `_` 始まりの .js 10本を 2026-12-01 に削除）。`_*.txt` の調査メモ39本と画像・ログは `tools/` 配下に残置 | コードは `tmp/` に置く（`check_map.py` が `tools/` 配下の未記載コードを FAIL）。メモ・画像・ログは対象外で現状維持 |

## ホットスポット（直近60日・17コミット）

1. `data/*_status.md`（記事ごとの作業台帳。同じ見出し構造を10本が重複）
2. `draft/*_article.md`（原稿。記事ごとに1本なので重複ではない）
3. `review/review_*_*.md`（AIレビュー結果。生成物なので触らない）
4. `get_*_scoped.sh` 7本のコピペ（**ADR 0001 で統合し、削除済み**）

事故が起きた場所：リンク取得スクリプトの分岐差（arm だけ open 再試行・商品URL一致判定あり）と、
`get_imagelink_scoped.sh` が `rakuten` スコープで `mic_*` を書いていた命名の食い違い。
どちらも「7本が別々に育った」ことによる。
