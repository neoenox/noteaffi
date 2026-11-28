param([string]$Path='E:\noteaffi\draft\mic_article.md')
$ErrorActionPreference='Stop'
$t=[System.IO.File]::ReadAllText($Path,[System.Text.Encoding]::UTF8)

$t=$t.Replace(
 '発売日は全製品で公式ページに明記がないため、記事には書きません。',
 '発売日は、今回確認した製品ページと仕様表に明記がなかったため、記事には書きません。')

$t=$t.Replace(
 '価格を抑えつつ24bitに対応したいなら：Logicool G Blue Yeti Nano。24bit／48kHzに対応します。',
 '価格を抑えつつ24bitに対応したいなら：Logicool G Blue Yeti Nano。24bit／48kHzに対応します。比較は掲載した5製品の範囲です。')

$t=$t.Replace(
 '価格は26,620円（オーディオテクニカ公式楽天市場店）。バックエレクトレット・コンデンサー型で、指向性は単一指向性（心型）です。16bit/24bitに対応し、サンプリングレートは44.1/48/88.2/96/192kHzが記載されています。接続はUSB Type-Cで、XLRはありません。3.5mmヘッドホン出力を備え、電源はUSB電源（DC5V）です。外形はφ52mm×142mm、重量は約375gです。',
 '価格は26,620円（オーディオテクニカ公式楽天市場店）。バックエレクトレット・コンデンサー型で、指向性は単一指向性（心型）です。16bit/24bitに対応し、サンプリングレートは44.1/48/88.2/96/192kHzが記載されています。接続はUSB Type-Cで、XLRはありません。3.5mmヘッドホン出力を備え、電源はUSB電源（DC5V）です。外形はφ52mm×142mm、重量は約375gです。ノイズリダクションは44.1/48kHzのみ、オートゲインコントロールは44.1/48/88.2/96kHzで利用可能です。24bit/192kHzでの再生には対応していません。')

$t=$t.Replace('価格は22,500円（ロジクール公式ストア・国内正規品2年保証）。','価格は22,500円（ロジクール公式ストア）。')
$t=$t.Replace('価格は21,500円（ロジクール公式ストア・国内正規品2年保証）。','価格は21,500円（ロジクール公式ストア）。')

$t=$t.Replace(
 '向いている人：24bit記録に対応するマイクを、この中で最も低い価格で探している人。',
 '向いている人：24bit記録に対応するマイクを、掲載した5製品の中では最も低い価格（2026年11月27日時点）で探している人。')

$t=$t.Replace(
 '1人がマイクの正面で話すなら単一指向性やカーディオイドが基本です。複数人が同じマイクに向かって話すなら双指向や無指向という選択肢が入ります。無指向は周囲の音も拾うため、静かな環境向きです。',
 '1人がマイクの正面で話すなら単一指向性（カーディオイド）が基本です。複数人が同じマイクに向かって話すなら双指向や無指向という選択肢が入ります。無指向は周囲の音も拾うため、設置場所と周囲音に注意が必要です。')

$t=$t.Replace(
 'USB給電の製品が多く、MV7+のXLR接続はパッシブでファンタム電源保護に対応します。',
 '今回紹介した5製品はすべてUSBバスパワー駆動に対応しています。MV7+のXLR接続はパッシブで、ファンタム電源保護に対応します。')

$sources=@'

## 情報源（確認日：2026年11月27日）

- audio-technica AT2020USB-XP：メーカー公式仕様ページ https://www.audio-technica.co.jp/document/AT2020USB-XP/ja/Content/Vocal/AT2020USB-XP/specifications/specifications.html ／ 楽天市場の商品ページ https://item.rakuten.co.jp/audio-technica/140316451/
- Shure MV7+：メーカー公式ページ https://www.shure.com/en-US/products/microphones/mv7 ／ 日本語ユーザーガイド https://pubs.shure.com/view/guide/MV7Plus/ja-JP.pdf ／ 楽天市場の商品ページ https://item.rakuten.co.jp/shure-store/r042406791816/
- RODE NT-USB Mini：メーカー公式ページ https://rode.com/en-be/products/nt-usb-mini ／ 楽天市場の商品ページ https://item.rakuten.co.jp/sunmuse/rode-nt-usbm/
- Logicool G Blue Yeti：メーカー公式仕様 https://support.logi.com/hc/en-nz/articles/14149787192087-Specifications-Yeti ／ 楽天市場の商品ページ https://item.rakuten.co.jp/logicool/bm400bk/
- Logicool G Blue Yeti Nano：メーカー公式仕様 https://support.logi.com/hc/en-nz/articles/14162305169687-Specifications-Yeti-Nano ／ 楽天市場の商品ページ https://item.rakuten.co.jp/logicool/bm300sg/
'@
$t=$t.TrimEnd()+[Environment]::NewLine+$sources

[System.IO.File]::WriteAllText($Path,$t,[System.Text.UTF8Encoding]::new($false))
"updated len=$($t.Length)"