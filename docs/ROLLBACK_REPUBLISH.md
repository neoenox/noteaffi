# 再公開を元に戻す手順（1枚）

対象: 12/28 に本文を差し替える4本。他の記事でも同じ手順で戻せる。

- モバイルモニター5選 `n68dfb8b64bd7`（API ID 193435831）
- Switch2 キャプチャーボード5選 `naa7760fa42f8`（API ID 193325642）
- USBマイク5選 `n848f9365bfc8`（API ID 193597479）
- USBオーディオインターフェース5選 `n9cf3aecd1bd3`（API ID 194129638）

API ID は `data/articles.md` が正本（**キーと数値IDは別物**。取り違えると別記事を上書きする）。

上書きは3か所で起きる。**どれか1つでも戻し忘れると壊れた状態が残る。**

1. `data/bodies/<キー>.html`（公開本文の控え）
2. note の記事本文（`draft_save`）
3. note の公開ページ（「更新する」）

## 0. 事前に用意する（12/28 の朝・5分）

戻す先を先に固定しておく。3つとも**同じ内容**であることを確認済み（2026-12-01 時点）。

| 復元元 | 取り方 | 4本のハッシュ（先頭12桁） |
|---|---|---|
| A. 直前のコミットの控え | `git log -1 --format=%h -- data/bodies/<キー>.html` でハッシュを引き、`git show <そのハッシュ>:data/bodies/<キー>.html > tmp/rollback/<キー>.html` | 下記と同じ |
| B. 11/30 の反映記録 | `data/drafts/2026-11-30/<キー>.html` をそのまま使う | モニター `659bf712f7d3` / キャプチャー `ec941a36ca23` / マイク `5ca4282476fa` / IF `1ea763348f49` |
| C. note の下書き・履歴 | note の編集画面（**UI の正確な経路は未確認**。§5） | — |

`tmp/` は `.gitignore` 済みなので、退避ファイルは履歴を汚さない。

```bash
mkdir -p tmp/rollback
for k in n68dfb8b64bd7 naa7760fa42f8 n848f9365bfc8 n9cf3aecd1bd3; do
  h=$(git log -1 --format=%h -- "data/bodies/$k.html")
  git show "$h:data/bodies/$k.html" > "tmp/rollback/$k.html"
  sha256sum "tmp/rollback/$k.html" "data/bodies/$k.html" | cut -c1-12
done
```

A と B が食い違ったら、**A（コミット）を正**とする。B は同日の記録であって、その後の修正を含まない可能性がある。

## 1. 戻す判断

次のどれかが出たら、その記事だけ戻す（4本まとめて戻さない）。

- 公開ページの本文が欠けた・段落が崩れた・比較表が消えた
- 楽天リンクが全滅した（`python3 tools/check_link_targets.py` で死んだリンク）
- 価格・時点表記が抜けた（`python3 tools/check_price_freshness.py` が FAIL）
- 控えと公開が一致しない（`python3 tools/check_live_bodies.py --only <キー>`）

## 2. 戻す手順（この順番で）

```bash
# 1) 戻す本文が壊れていないか（alt・直リンク・（PR）・見出し）
python3 tools/validate_content.py tmp/rollback/<キー>.html

# 2) 控えを差し戻す
cp tmp/rollback/<キー>.html data/bodies/<キー>.html
```

3) note に保存する。`POST /api/v1/text_notes/draft_save?id=<API ID>` に
   `{"body": <本文>, "name": <既存タイトル>}` を送る。ヘッダは `Content-Type: application/json` と
   **`X-Requested-With: XMLHttpRequest`**（無いと 422）。Cookie は note.com のログインセッション。
   **`name` を省くとタイトルが空で上書きされ、公開時に「タイトルを入力してください」で 422 になる。**

4) `https://editor.note.com/notes/<キー>/publish/` を開き「更新する」を押す（内部で
   `PUT /api/v1/text_notes/<API ID>` が走る）。

```bash
# 5) 公開ページと控えの一致
python3 tools/check_live_bodies.py --only <キー>

# 6) 控えが本当に元に戻ったか（差分が空なら OK）
git diff --stat data/bodies/<キー>.html
```

7) `data/funnel.md` §4（判断ログ）に1行: 日付・対象キー・「戻した」・理由の数字。

## 3. 失敗したときの見え方

| 症状 | 原因 | 対処 |
|---|---|---|
| 422「処理を完遂できません」 | `X-Requested-With` が無い／`name` が無い | ヘッダと `name` を付けて送り直す |
| 保存は 201 なのに公開が変わらない | 公開画面で「更新する」を押していない | 手順4をやり直す |
| `check_live_bodies` が「不一致」 | 控えと公開のどちらかが古い | **どちらが正しいか決めてから**再実行（闇雲に両方直さない） |
| `git diff` に差分が残る | 控えの差し戻しが効いていない | 手順2をやり直す |

## 4. 戻すと何が起きるか（副作用）

- アフィリエイトリンクが**旧URL（計測IDなし）に戻る**。その記事の記事単位計測は振り出しに戻る。
- したがって「戻して終わり」にしない。**同じ日のうちに直して再公開する**か、記事単位IDの切替を翌週へ送る。
  どちらにしたかを §4 の判断ログに残す（翌週の数字を読むときに効く）。
- 本文を戻しても**タイトル・アイキャッチ・ハッシュタグは変わらない**（`data/drafts/2026-11-30/APPLY.md` で確認済み）。

## 5. 未確認（12/28 までに1回だけ実機で見る）

- note の**下書き・履歴から戻す UI**（復元元C）。あれば本文APIを叩かずに戻せる。無くても A/B で戻せる。
- 公開日時・「更新」の履歴が残るか（読者向け表示に影響するか）。
- `draft_save` のレスポンスに更新後の本文が含まれるか（含まれれば手順5を待たずに確認できる）。

## 6. やってはいけない

- **控えだけ戻して公開しない**（`check_live_bodies` が落ち、以後の機械チェックが見当違いの文章を検査し続ける）。
- 公開だけ戻して控えを放置する（同上、逆方向）。
- `git checkout -- data/bodies` で**他の記事の未コミット変更まで巻き戻す**（戻すのは1ファイルだけ）。
- 4本まとめて戻す（どれが原因か分からなくなる。1本ずつ）。
