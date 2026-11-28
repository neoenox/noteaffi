# AI レビューフロー（note記事の公開前チェック）

note 記事を公開したあと、ChatGPT と Google AI に厳しいレビューを依頼する手順。
2026-11-26 に確立。所要 5〜10分。

---

## 前提

- Web 操作は **bsk**（ブラウザ拡張は使わない）
- ブラウザインスタンス `133d3412` の Chrome に、note / ChatGPT / Google AI すべてログイン済み
- bsk デーモンは 10 分アイドルで自動終了する。切れたらターミナルで `bsk daemon start --foreground` を実行し続ける
- **1セッションだけ**を使い回す。`bsk open` を何度も呼ぶとウィンドウが増える

---

## 手順

### 1. 記事本文を取得する

公開ページの `article` 要素から innerText を取る。

```
bsk open "https://note.com/moral_toucan8133/n/<記事ID>" --browser 133d3412 --scope main --focus
```

同期して observation_id を取り、次の JS を evaluate で実行して `--json` の `value` を保存する。

```js
document.querySelector("article").innerText
```

※ `article` には「あなただけに表示されています」「見出し画像を設定してみませんか?」が混ざる。
　 レビューには実害が無いが、気になるなら先頭 6 行を削ってから渡す。

保存先の例: `draft/published_text.txt`

### 2. プロンプトを組み立てる

`review/prompt.md` の `{{ARTICLE}}` を本文で置換する。
プロンプトには次を必ず含める（観点を増やすと指摘が具体的になる）。

- 前提条件の検証（未使用なのに使用したように書いていないか／出典のない数字／PR表記／価格の日付注記／楽天のみ）
- 事実誤認・数値の不整合
- 景表法・ステマ規制の観点
- 中身の薄い記述、論理の飛躍、日本語の誤り、構成の弱点
- 出力形式の固定（総合判定／重大／中程度／軽微／数字の検証リスト／良かった点）
- 「忖度しない」「指摘の数で水増ししない」

### 3. ChatGPT に送る

```
bsk open "https://chatgpt.com/" --browser 133d3412 --scope main --focus
```

- プロンプトは **base64 にして window 変数へ流し込み**、input に paste イベントで入れる
  （直接長文を引数で渡すとシェルが壊す）
- 入力欄: `#prompt-textarea`（contenteditable）または `textarea`
- 送信: スナップショットに出る `button "送信"` を ref クリック
- 生成中は `button "停止"` が出る。消えたら完了

応答の取得:

```js
(function(){var ms=document.querySelectorAll("[data-message-author-role=assistant]");
if(!ms.length)return "none";return ms[ms.length-1].innerText;})()
```

### 4. Google AI に送る

```
bsk open "https://www.google.com/ai" --browser 133d3412 --scope main --focus
```

- 同じプロンプトを同じ方法（base64 → paste）で入れる
- 送信後、応答が安定するまで待つ（ChatGPT より遅い。目安 60〜120 秒）
- 応答は `main` の innerText 末尾から取る

### 5. 2つのレビューを突き合わせる

`review/compare.md` の手順で、両方の指摘を次の3分類に振り分ける。

| 分類 | 扱い |
|---|---|
| 両方が指摘 | 直す（信頼度が高い） |
| 片方だけ指摘 | 本文と出典を見て自分で判断。直すなら根拠を確認してから |
| どちらも指摘しない | 触らない |

**AI の指摘をそのまま信じない。** 特にスペックの数字は、公式ページを見直して確認してから直す。
AI は「もっともらしいが根拠のない訂正」を混ぜてくる。

---

## つまずいた点と対処（実測）

| 症状 | 原因 | 対処 |
|---|---|---|
| `error: the user has control of this tab` | 同じタブを人間が触った、または自分の直前の入力が activity として記録された | `bsk cooperate sync` を取り直してから実行。専用タブを `bsk tab create` で作るのが確実 |
| `this action needs an explicit current observation` | observation_id が古い／未取得 | `bsk sync --scope <scope> --json` の**トップレベル** `observation_id` を渡す |
| JS が `X is not defined` になる | PowerShell が `$r` `$c` などを変数展開した／引数が空白で分割された | JS を**ファイルに書いて**渡す。変数名は `$` を含まないものにする |
| `unexpected argument 'ProArt'` など | JS 文字列に空白があり引数分割された | `-- <js>` で終端する、またはファイル渡し |
| セッションが急に消える | ユーザーが Agent Window を閉じた | `bsk open` で作り直す。閉じられても困らないよう、成果物は都度ファイルに保存する |
| デーモンが落ちる | 10分アイドルで自動終了 | 永続ターミナルで `bsk daemon start --foreground` |

---

## 出力の置き場所

```
review/
  prompt.md           レビュー依頼テンプレート（{{ARTICLE}} を置換）
  chatgpt_review.md   ChatGPT の回答
  google_review.md    Google AI の回答
  compare.md          突き合わせ結果と修正方針
```

---

## 所要時間の目安

| 工程 | 時間 |
|---|---|
| 本文取得 | 1分 |
| ChatGPT 送信〜回答 | 2〜3分 |
| Google AI 送信〜回答 | 3〜5分 |
| 突き合わせ | 3分 |
