# ADR 0001: 楽天アフィリエイトリンク取得を1実装に統合する

- 日付: 2026-11-30
- 状態: 採用（2026-11-30 に旧7本を削除して完了）

## 文脈

記事ごとにスコープを分けたリンク取得スクリプトが7本あった。

- `get_{light,arm,tripod}_link_scoped.sh`（テキストリンク、3本・削除済み）
- `get_{light,arm,tripod}_imagelink_scoped.sh` と `get_imagelink_scoped.sh`（画像リンク、4本・削除済み）

同じ処理のコピーだが、育ち方が違った。

| 差分 | 内容 |
|---|---|
| open の再試行 | arm 系だけ3回再試行＋`bsk cooperate sync --settle`。他は1回で諦める |
| 描画判定 | arm 系だけ「生成結果に対象商品URLが含まれるか」まで確認。他はラベル数と textarea 長だけ |
| ポーリング回数 | mic の画像版が30回、他は45回 |
| セッション環境変数 | `LIGHT_SESSION` / `ARMLINK_SESSION` / `TRIPIMG_SESSION` / `TRIPLINK_SESSION` / `ARMIMG_SESSION` とバラバラ |
| 出力先 | `data/mic_imagelink_X.html` なのにスコープは `rakuten`。ログも `scoped_X.log` |
| ルート | `E:/noteaffi` 固定（3本）と `ROOT` 未定義（1本） |

結果として「arm では取れるが light では取れない」という再現しにくい失敗が起きていた。

## 決定

`tools/rakuten_link.sh` を唯一の実装とする。分岐は **kind（text / image）だけ**を引数にし、
スコープ・セッション・出力先・ブラウザは引数で受ける。挙動は7本の和集合（＝arm 系の堅い方）を採る。

- open は3回再試行し、毎回 `cooperate sync --settle` で待つ
- 描画判定は URL 一致・ラベル有り・textarea 500字超・**対象商品URLの一致**の4条件
- ポーリングは45回（`RAKUTEN_MAX_ATTEMPTS` で変更可）
- ルートは `NOTEAFFI_ROOT` か、スクリプト位置から解決（`E:/noteaffi` 固定をやめる）
- 出力既定は `data/<scope>_<kind>_<NAME>.(json|html)`、ログは `tools/_miclink/` 配下に `<scope>_<NAME>.log`

既存の7本は一度は互換ラッパーとして残したが、呼び出し元は `data/*_status.md` の文章だけで、
コードからの参照は無かった。ラッパーは 20 行×7 の重複を生むだけなので削除した。
古いコマンドの読み替え表は `docs/IMPLEMENTATION_MAP.md` にある。

## 代替案

- 引数だけ増やして7本を残す → コピペが残り、次の修正がまた7箇所になる。却下。
- スコープを記事名に統一して出力名も変える → 既存 `data/*.json` を参照する記述が切れる。今回はやらない。

## 影響

- 目に見える変化: 失敗時のログに `OPEN_RETRY` が出る（light/tripod でも再試行する）。出力ファイル名は既定のみ新方式で、ラッパー経由は従来どおり。
- 削除: 7本のラッパーは削除済み（`tools/` のシェルは `check.sh` と `rakuten_link.sh` だけ）。
- 検証: `bash tools/tests/rakuten_link_test.sh`（bsk スタブ）で、テキスト／画像の取得経路、ラッパーの scope・session、失敗時の終了コード1を固定。実機の楽天UIでの確認は別途必要（このリポジトリのCIでは不可）。
