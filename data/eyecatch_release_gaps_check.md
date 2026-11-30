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

4) 今も未公開で、gap がまだ残っているもの
- アーム記事（draft/arm_article.md / データは data/arm_status.md）
  - 公開・下書きともに未実施
  - 画像は 5 製品分ローカルにあり、テキストリンクは 5/5 まで完了。画像つきリンクは 5/5 まで完了。
  - gap: note 下書き作成 → AI レビュー → 公開 が残っている。公開時には eyecatch も別途必要（素材 images/ARM_cover.jpg は存在、2026-11-30 に eyecatch 用にクロップした images/ARM_cover_eyecatch.jpg も recorded）。

- Webカメラ記事（draft/webcam_article.md / データは data/webcam_status.md）
  - 公開・下書きともに未実施
  - テキストリンクは 5/5 完了、（PR）反映済み、me_id も recorded。メーカー公式ページ URL も data/products_webcam.md と原稿へ追記済み。
  - gap: note 下書き作成 → AI レビュー → 公開 が残っている。公開時には eyecatch も別途設定が必要。
  - note: この記事の eyecatch は最終的には「既に設定済み（images/342350402）」として扱われているが、それは公開後の話なので、公開前の作業状態としては「未設定」が前提。

5) 公開済みで、本文の更新が「保留」になっているもの（eyecatch とは別だが gap として残っているもの）
- 三脚記事（公開中 necdc63b9b2eb）の旧版比較表
  - data/tripod_status.md に「公開中の旧版 necdc63b9b2eb は依然として `・・` 区切りの崩れた比較表のまま（公開記事の更新は未承認のため保留）」と recorded。
  - 見出し画像は設定済みだが、本文側の崩れた比較表は未修正のまま残っている。更新用下書き ne173e23a55fd は保存済み・検証済み。

6) 見た方がいい残留メモ
- LED ライト側に「重複下書き」の記録がある（API ID 193833396、公開してない）。data/light_status.md に「削除指示があれば別途対応」とある。アイキャッチや公開とは別件だが、note 側のゴミとして残っている。
- LED ライトの note 下書き作成直後に 404 になった件（draft_save id 193833396 の話）と、公開できた方（193830051 / nb2f6a40b4642）の記録が混ざっている。これはすでに公開済みとして閉じているが、作業記録としては「下書き作成→保存→公開」の経路がほかの記事よりややこしい。

7) 結論：いま残っている eyecatch / 公開の gap
- 案件としては「アーム」「Webカメラ」の 2 件が、まだ下書きも作られていない未公開状態で、公開時に eyecatch を改めて設定する必要がある（素材や目視画像は既存）。リンク・原稿・画像の用意はほぼ済んでいる。
- 公開済み 5 記事（マイク・ライト・三脚・アーム・Webカメラ）とまとめ 2 記事は、eyecatch については 2026-11-30 時点で未設定が残っていない（未設定が見つかった分は設定済みで検証まで recorded）。
- 残る「本文側の」gap は、三脚の公開中旧版の崩れた比較表の更新だけ。これは eyecatch ではなく本文更新の保留。

確認に使ったファイル：
- data/light_status.md / data/mic_status.md / data/tripod_status.md / data/arm_status.md / data/webcam_status.md / data/summary_status.md
