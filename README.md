# noteaffi

楽天アフィリエイト向けの note 記事を制作するプロジェクト。

## 共通レビュー環境の準備

記事レビューと Ask Studio の共通部品は [yt-shorts-kit](https://github.com/neoenox/yt-shorts-kit) の `ytkit.review` を使用する。このリポジトリにはラッパーを同梱せず、共通CLIを直接呼び出す。

Windows の開発環境では、共通部品を利用する環境に次のいずれかでインストールする。

```powershell
python -m pip install -e E:\yt-shorts-kit
# または
uv pip install "yt-shorts-kit @ git+https://github.com/neoenox/yt-shorts-kit@master"
```

レビュー用 Chrome で ChatGPT と Google AI にログイン済みであること。接続先は `REVIEW_CDP_PORT`（未指定時は OS が空きポートを選択）、`REVIEW_PROFILE`、`CHROME_PATH` で設定する。

## AI レビュー

`review/prompt.md` は記事レビュー用テンプレート。本文ファイルの `{{ARTICLE}}` を置換して ChatGPT と Google AI に送る。既定の `--target both` は2つに並列送信する。

```powershell
python -m ytkit.review custom draft/article.md --prompt-file review/prompt.md --slug article --out-dir review
python -m ytkit.review custom draft/article.md --prompt-file review/prompt.md --slug article --target chatgpt --out-dir review
python -m ytkit.review custom draft/article.md --prompt-file review/prompt.md --slug article --dry-run
```

返答は `review/review_<target>_<slug>.md` に保存される。レビュー完了後、共通部品がレビュー用 Chrome の ChatGPT と Google AI のタブを閉じる。

## Ask Studio

YouTube Studio の Ask Studio に質問して返答を保存する。

```powershell
python -m ytkit.review studio "チャンネルの調子を教えて" --slug growth --out-dir review
python -m ytkit.review studio --question-file question.md --slug growth --out-dir review
python -m ytkit.review studio "チャンネルの調子を教えて" --slug growth --dry-run
```

返答は `review/ask_studio_<slug>.md` に保存される。接続先は `STUDIO_CDP_PORT`（未指定時は OS が空きポートを選択）、`STUDIO_PROFILE`、`STUDIO_PROFILE_DIR` で設定する。

> `tools/ai_review_common.py`、`tools/ask_studio_common.py`、`tools/ai_review.ps1` はこのリポジトリには存在しないため、以前のラッパー呼び出しは使用しない。上記の共通CLIを使う。
