# noteaffi

楽天アフィリエイト向けの note 記事を制作するプロジェクト。

## 実装の正本

何をするときにどのツールを使うかは [docs/IMPLEMENTATION_MAP.md](docs/IMPLEMENTATION_MAP.md) にまとめてある。
エージェント・人の作業入口は [AGENTS.md](AGENTS.md)。機械チェックは `bash tools/check.sh` で一括実行する。

## AI レビュー

`review/prompt.md` の校閲プロンプトで、記事を ChatGPT と Google AI に送る。既定では両方に並列送信する。

```powershell
python tools/ai_review_common.py draft/article.md --slug article
python tools/ai_review_common.py draft/article.md --slug article --target chatgpt
python tools/ai_review_common.py draft/article.md --slug article --dry-run
```

記事とプロンプトを差し替える場合は `--prompt` で指定する。返答は `review/review_<target>_<slug>.md` に保存される。レビュー完了後、ChatGPT と Google AI のタブは閉じる。

共通部品は `E:\yt-shorts-kit` の `ytkit.review` にある。レビュー用 Chrome で両サイトにログイン済みであること。接続先は `REVIEW_CDP_PORT` で明示指定できます。未指定時は OS が空きポートを選択します。

既存の `tools/ai_review.ps1`（bsk 経由）も残してある。

## Ask Studio

YouTube Studio の Ask Studio に質問して、返答を `review/ask_studio_<slug>.md` に保存する。

```powershell
python tools/ask_studio_common.py "チャンネルの調子を教えて" --slug growth
```
