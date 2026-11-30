eyecatch / 見出し画像と公開のギャップ（data/*_status.md 基準）

はじめに：この確認は「data/ に記録されている公開記事と、まだ公開されていない作業中記事」を eyecatch（見出し画像）と公開状況の観点で再点検したもの。review/ の削除はまず実行済みで、今回はデータ側のギャップだけを出す。

1) 削除した review/ ファイル（実行済み）
- review/review_chatgpt_mic.md
- review/review_google_mic.md
- review/review_chatgpt_mic2.md
- review/review_google_mic2.md
- review/chatgpt_raw.txt
- review/review_google_tripod.md
残した review/ の確認：
- 残した final 4 件（review_chatgpt_light.md, review_google_light.md, review_chatgpt_mic_final2.md, review_google_mic_final2.md）
- 残したトリアージ 2 件（light_triage.md, mic_final2_triage.md）
- 残した所有資産 3 件（HOWTO.md, prompt.md, prompt_mic_final.md）
- review/shots/ は全件そのまま（触っていない）

2) 公開済みで eyecatch 設定済み（問題なし）
- マイク記事：n848f9365bfc8（公開済、見出し画像あり / data/mic_status.md）
- LED ライト記事：nb2f6a40b4642（公開済、2026-11-30 に eyecatch 設定済み / data/light_status.md）
- 三脚記事：necdc63b9b2eb（公開済、2026-11-29 に見出し画像追加・更新済 / data/tripod_status.md）
- アーム記事：naa6b0cd87405（公開済、2026-11-30 に eyecatch 設定済み / data/arm_status.md）
- Webカメラ記事：ned69433ec6c4（公開済、見出し画像は既に設定済み / data/webcam_status.md）

3) 公開済みだが eyecatch 設定が「未設定→設定」の記録があるもの（今は設定済みの検証まで recorded）
- LED ライト（nb2f6a40b4642）：元々未設定で 2026-11-30 に API 設定。検証（eyecatch URL・og:image・本文未変更）も recorded。ギャップは既に閉じた形で残っている。
- まとめ 2 本：
  - 動画撮影の機材を買う前に確認する7つのこと（nc18d4864cb0b）
  - 動画撮影の機材を予算別に選ぶ（n98a234cad1f3）
  いずれも 2026-11-30 に未設定が発覚→API で eyecatch 設定済み。データ（summary_status.md）に設定前後と og:image 検証まで recorded。

4) 未公開記事の gap（2026-11-30 時点で解消済み）
- アーム記事（draft/arm_article.md / data/arm_status.md）
  - 実際にはすでに公開済み：note key naa6b0cd87405（API ID 194026932）、URL https://note.com/moral_toucan8133/n/naa6b0cd87405（公開日 2026-11-29 03:02）。
  - eyecatch 設定済み（og:image 200 / image/jpeg、assets.st-note.com/...342618593）、hb.afl 30、figure 6。テキストリンクのみで公開（画像つきリンクは未使用）。
  - 以前の gaps 記載「未公開」は誤り。status ファイル（remote 版）に公開完了・公開後の修正が記録されており、ローカル側に落ちていた節（原稿点検・画像つきリンク取得・eyecatch 設定）は 2026-11-30 に復元済み。

- Webカメラ記事（draft/webcam_article.md / data/webcam_status.md）
  - 実際にはすでに公開済み：note key ned69433ec6c4、URL https://note.com/moral_toucan8133/n/ned69433ec6c4（公開日 2026-11-29 04:21）。
  - eyecatch 設定済み（og:image 200）、hb.afl 30、figure 11。情報源セクション追加後も再公開済み。
  - 以前の gaps 記載「未公開」は誤り。status ファイル（remote 版）に公開完了・AIレビューが記録されており、ローカル側に落ちていた節（原稿点検・情報源追記・アフィリエイトリンク取得）は 2026-11-30 に復元済み。

5) 公開済みで、本文の更新が「保留」になっていたもの（2026-11-30 に解消）
- 三脚記事（公開中 necdc63b9b2eb）の旧版比較表
  - 更新用下書き ne173e23a55fd（body 20,769 文字）を公開記事 necdc63b9b2eb に反映して更新完了（2026-11-30）。
  - 公開ページ検証：`・・` 0件、楽天リンク 10件、画像 11枚（見出し画像＋本文10枚）。タイトル・日時はそのまま（2026-11-29 16:46）。

6) 見た方がいい残留メモ（2026-11-30 に整理）
- LED ライトの重複下書き（API ID 193833396）は `DELETE /api/v1/notes/193833396` で削除済み（200 / result:true）。
- LED ライトの note 下書き作成直後に 404 になった件（draft_save id 193833396 の話）と、公開できた方（193830051 / nb2f6a40b4642）の記録が混ざっている。これはすでに公開済みとして閉じているが、作業記録としては「下書き作成→保存→公開」の経路がほかの記事よりややこしい。

7) 結論：いま残っている eyecatch / 公開の gap（2026-11-30 時点）
- 未公開の記事は残っていない。アーム・Webカメラも含め、主要記事はすべて公開済みで eyecatch も設定済み（公開ページで 200 / og:image を確認）。
- 公開済み 7 記事（マイク・ライト・三脚・アーム・Webカメラ・SSD5・まとめ2本）は 2026-11-30 時点で未設定の eyecatch が残っていない。
- 本文側の gap（三脚の公開中旧版の崩れた比較表）は 2026-11-30 に解消済み。
- 今後の任意フォロー：アーム記事は画像つきリンク（5/5 取得済み）を未使用のまま公開しているため、それらを使う再公開や、価格の再読み取り・更新は任意。

確認に使ったファイル：
- data/light_status.md / data/mic_status.md / data/tripod_status.md / data/arm_status.md / data/webcam_status.md / data/summary_status.md
