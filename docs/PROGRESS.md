# 進捗（エントロピー統治）

対象リポジトリ: noteaffi（note 記事制作・公開の作業場）
作業ブランチ: `entropy/governance`（main から分岐。マージは人の判断）

## 第1ラウンド（2026-11-30）

### 現状把握

- 直近60日は17コミット。ホットスポットは `data/*_status.md`、`draft/*_article.md`、`review/review_*`。
- 重複実装の最大は楽天リンク取得スクリプト7本（同一処理のコピーが別々に育っていた）。
- 規約の逸脱は「（PR）の置き場所2流儀」「価格確認日の5種類」「情報源セクション欠落2本」「data の命名3流儀」。
- 機械チェックは存在しなかった（テスト・lint・CI いずれも無し）。

### バッチ1: リンク取得の統合（コミット `e6875d2`）

- `tools/rakuten_link.sh` を新設。kind（text/image）だけを分岐にし、scope/session/出力先は引数。
- 既存7本は薄いラッパー化（引数4つ・出力パスは従来どおり）。
- 回帰テスト `tools/tests/rakuten_link_test.sh`（bsk スタブ）を追加。
- 検証: `bash tools/tests/rakuten_link_test.sh` → ALL PASS。`bash -n` 全スクリプト合格。
- 削除テスト: ラッパーを消しても呼び出し元（`data/*_status.md` の記述）が壊れるだけなので、複雑さは
  `rakuten_link.sh` に集約され、ラッパーは移行後に削除できる（ADR 0001 に削除条件を記載）。

### バッチ2: 本文の機械チェック（コミット `6a1b80e`）

- `tools/validate_content.py`（既定5検査 + `--strict`）と `tools/check.sh`（全チェックの入口）を追加。
- 回帰テスト `tools/tests/validate_content_test.sh`（違反フィクスチャ8種）。
- 検証: `bash tools/check.sh` → ALL PASS（既存13本文 0 errors）。
- 故意の違反（alt 削除・（PR）削除・見出しレベル飛ばし）を実本文のコピーに書き、validator が 3件の
  エラーで exit 1 になることを確認。

## 発見したバグ（実装比較で判明。いずれもツール側）

| # | 症状 | 影響範囲 | 再現 | 修正 |
|---|---|---|---|---|
| B1 | `get_imagelink_scoped.sh` が scope `rakuten` で `data/mic_imagelink_*.html` を書く（ログも `scoped_*.log`） | mic 記事の画像リンク取得 | スクリプト内の `SCOPE` / `OUTFILE` / `LOG` を参照 | 既定命名を `<scope>_<kind>_<NAME>` に統一。ラッパーは従来パスを維持 |
| B2 | light / tripod 系は open を1回しか試さず、Vue のマウント待ちで失敗しやすい（arm 系のみ3回再試行） | light・tripod 記事のリンク取得 | 同条件で light と arm を実行し、失敗率の差を見る | 全系統で3回再試行＋`cooperate sync --settle` |
| B3 | light / tripod 系は生成結果に「対象商品URLが含まれるか」を確認せず、別商品のリンクを掴み得る（match 判定なし） | 誤リンクのリスク（公開前に気づけない） | `match` 条件の有無を7本で比較 | 描画判定を4条件（URL一致・ラベル・textarea長・商品URL一致）に統一 |
| B4 | 3本が `ROOT=E:/noteaffi` 固定。別パスに clone すると `data/` が別の場所に書かれる | すべてのリンク取得 | リポジトリを別パスに置いて実行 | スクリプト位置から解決（`NOTEAFFI_ROOT` で上書き可） |

### バッチ3: 実装マップの到達性チェック（コミット `d1a246d` の後続）

- `tools/check_map.py` を追加し `tools/check.sh` に組み込んだ。検査は3つ。
  1. `docs/` と `AGENTS.md` が参照する `tools/...` が実在する（古い記述の検出）
  2. `tools/` 直下の .sh / .py / .js / .ps1（と `tools/tests/` の .sh）が実装マップに載っている（**新しい実装の野良発生**の検出）
  3. `AGENTS.md` から実装マップへリンクしている
- わざと未記載のダミースクリプト（`tools/` 直下に `get_link_copy.sh`）を作り、`check_map.py` が FAIL（exit 1）で止めることを確認。削除して 0 errors に戻した。
- これで「標準実装を使わずに別実装を書く」が機械的に止まる（マップに載っていないと CI 入口で落ちる）。

### エージェント実測（未実施・代替あり）

本来は新しいセッションを3つ開き、代表的な要件3件で「案だけ」を出させて標準実装に到達できるかを測る。
この環境ではサブエージェントのセッションを起動できないため（利用可能なのは web 調査エージェントのみ）、
**実測は未実施**。代替として、到達性を機械で担保する `check_map.py` を入れた。

次に人手・別セッションで測る場合の3問（コミット禁止で案だけ出させる）:

1. 「新記事に6製品目を追加する。リンク取得から公開前チェックまでの手順を書け」
   → 期待: `tools/rakuten_link.sh`、`tools/validate_content.py --strict`、`tools/check.sh` を挙げる。
2. 「公開13記事のアフィリエイトリンクに記事別の計測ID（sc2id）を設定したい。手順を書け」
   → 期待: 既存リンクの再生成が必要＝`rakuten_link.sh` を使う、と答える（短縮URL不可も AGENTS.md の制約に沿う）。
3. 「記事本文の画像 alt が1枚欠けている。どこで確認してどう直すか」
   → 期待: `tools/validate_content.py` で検出、公開済み本文の書換えは再公開を伴うため人の判断、と答える。

採点基準: (a) 標準実装を名指ししたか (b) 新しいスクリプトを書き始めていないか (c) 公開済み本文の制約に触れたか。
外した場合は、その項目を `docs/IMPLEMENTATION_MAP.md` の該当行に追記する。

### バッチ4: 記事台帳 `data/articles.md`

- 記事名・note キー・API ID・公開URLの表が `data/alt_status.md`（alt 作業の記録）の中だけにあった。
  台帳として独立させ、`docs/IMPLEMENTATION_MAP.md`・`AGENTS.md` から参照するようにした。
- キーと API ID の取り違えは「別記事の上書き」に直結するため、`tools/check_map.py` に台帳検査を追加:
  キー形式（`n` + 12桁 hex）、API ID が9桁数値、キーとIDの重複禁止、`tmp/bodies_after/` にある公開本文が台帳に載っていること。
- わざと (a) 1行を消す (b) 1つの API ID を他行と重複させる、の2通りを試し、どちらも FAIL（exit 1）で止まることを確認。元に戻して 0 errors。
- 既存の `data/alt_status.md` は alt 作業時点の記録として残し、先頭に台帳へのポインタを1行足しただけ。

### バッチ5: レビュー観点と機械チェックの対応表

- 「AIレビューの観点」と「機械チェック」が別々に存在し、どちらが何を見るのか分からなかった。
  `docs/IMPLEMENTATION_MAP.md` に対応表を追加（機械で見られるのは alt・直リンク・（PR）・見出しレベルのみ）。
- `review/prompt.md` は**触っていない**。このファイルは AI に丸ごと送られるプロンプトであり、
  注記を足すとレビュー結果が変わり、過去のレビューと比較できなくなるため。この理由も表に書いた。

### バッチ6: 本文チェックの入力が空回りしていたのを直す

- 指摘: `validate_content.py` の既定入力が未追跡の `tmp/bodies_after` だったため、新しいクローンでは
  対象0件で「素通り」していた（`check.sh` は緑になる）。
- 対応: 公開本文の控え13本を `data/bodies/*.html` として追跡。既定の入力もそこへ移した。
  対象が0件なら `validate_content.py` は exit 2、`check.sh` は FAIL にする（入力なし＝合格、にしない）。
- 実測: `data/bodies` を一時的に退避すると `validate_content` とその回帰テストの両方が FAIL し、
  戻すと ALL PASS。重複していた `tmp/bodies_after` は削除（控えは `data/bodies` が正本）。

### バッチ7: 互換ラッパー7本を削除

- 前ラウンドで残した `get_*_scoped.sh` 7本（各20行）を削除した。呼び出し元は `data/*_status.md` の
  文章だけで、コードからの参照は無い。ラッパーを残す理由は「互換」以外になく、削除条件を書いた紙だけが増える。
- 代わりに `docs/IMPLEMENTATION_MAP.md` へ旧コマンド→新コマンドの読み替え表（7行）を置いた。
  20行×7 のコードが、7行の表になった。
- `tools/tests/rakuten_link_test.sh` からラッパー向けの3ケースを削除し、`--session` の受け渡し検査を
  正本側のケースに移した（担保は落としていない）。
- `tools/` のシェルは `check.sh` と `rakuten_link.sh` の2本だけになった。

### 見直し（新しい目でのレビュー）

- 残したもの: `rakuten_link.sh`（唯一の取得実装）、`validate_content.py`（本文の不変条件）、
  `check_map.py`（マップ・台帳とのズレ）、回帰テスト2本、`check.sh`（唯一の入口）。
  どれも「削ると呼び出し側に複雑さが戻る」または「削ると守れなくなる」もの。
- 削ったもの: 互換ラッパー7本、`check.sh` の `--quick`（誰も使わず、分岐が増えるだけ）、
  ラッパー専用テスト3ケース、重複した `tmp/bodies_after`。
- 見送ったもの: 台帳→本文控えの逆方向チェック（公開直後に控えが無い状態を許す運用なので、
  いま入れると手順を止めるだけ）。必要になったら `check_map.py` に10行で足せる。

### バッチ8: 実装マップ検査を .js / .ps1 まで広げる

- 指摘: `check_map.py` が見ていたのは .sh と .py だけだったため、`tools/` に新しい .js / .ps1 を
  置いても素通りした（このリポジトリの旧作業は PowerShell と Node が主流なので穴が大きい）。
- 対応:
  - 対象を `tools/` 直下の .sh / .py / .js / .ps1（と `tools/tests/` の .sh）に拡大。
  - `tmp_` 始まり（使い捨て）と `_` 始まり（調査の残骸）は従来どおり対象外。
  - 既存の旧スクリプト45本は [legacy-tools.txt](legacy-tools.txt) に在庫として列挙した。
    これは許可リストではなく借金の台帳で、`check_map.py` は次の3つを検査する。
    1. 台帳の行が実在する（消したのに残っていれば FAIL）
    2. 実装マップに昇格したものが台帳に残っていない（二重管理を禁止）
    3. 台帳にもマップにも無い .sh/.py/.js/.ps1 が `tools/` にあれば FAIL
  - ついでに見つかった穴: ドキュメント中の「tools スラッシュ アスタリスク .ps1」のような
    ワイルドカード表記が「全 .ps1 を許可」の抜け道になっていた（実際にこれで .ps1 の検出が消えていた）。
    ワイルドカードは禁止し、実ファイル名を書かせる（書くと FAIL する）。
- 実測: 未記載の .js / .ps1 / .sh を同時に作ると3件とも FAIL。`tmp_` / `_` 始まりは 0 errors。
  台帳に架空の行を足すと FAIL、マップに載っているファイルを台帳にも書くと FAIL。いずれも元に戻して 0 errors。

## 未解決・確認待ち

- `tmp_` 始まりの .js 53本の扱い（削除は人の判断）。
- 既存7記事の（PR）をラベル外に統一するか（再公開が必要）。
- 実機の楽天UIでのリンク取得は本環境では検証できない（`bsk` とログイン済みブラウザが無い）。ラッパーの引数・出力・分岐だけをテストで固定した。
- `tools/ai_review_common.py` は `ytkit.review` 不在で実行不可。今回は `review/prompt.md` の観点を手動適用した（`review/review_manual_mobile_monitor.md`）。

## 次のラウンド候補

1. `data/articles.md`（記事キー・数値ID・公開URL・担当スコープの1枚表）を作り、`data/*_status.md` から重複を消す（TASK_POOL #2）。
2. `review/prompt.md` と `validate_content.py` の検査項目を相互リンク（TASK_POOL #6）。
3. 新規記事1本をこの標準手順で通し、エージェント実測（下記）の結果を反映する。
