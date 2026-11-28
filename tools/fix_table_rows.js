(function () {
  var ed = document.querySelector('[contenteditable=true]');
  if (!ed) return 'no-ed';

  var rows = [
    ['製品名', '価格（2026年11月26日時点）', '主要スペック', '向いている人'],
    ['ASUS ProArt Display PA169CDV', '194,800円', '15.6型／3840×2160／IPS／10bit／sRGB100%・AdobeRGB92%・DCI-P3 88%／HDR10', '色の確認を最優先する人'],
    ['LG gram +view 16MR70', '44,789円', '16型／2560×1600／IPS／DCI-P3 99%／0.67kg／HDMI非搭載', '画面の広さと軽さを両立したい人'],
    ['ASUS ZenScreen GO MB16AWP', '71,820円', '15.6型／1920×1080／IPS／sRGB100%／バッテリー内蔵／ワイヤレス', '電源のない場所でも使いたい人'],
    ['Lenovo ThinkVision M14d', '48,400円', '14型／2240×1400／IPS／sRGB100%／0.60kg／スピーカーなし', '持ち運びを最優先する人'],
    ['JAPANNEXT JN-MD-IPS156U', '39,980円', '15.6型／3840×2160／IPS(FFS)／sRGB99%・DCI-P3 90%／HDR400相当', '4Kを手頃な価格で揃えたい人']
  ];

  // locate the block list that starts with 製品名
  var ps = ed.querySelectorAll('p');
  var startIdx = -1;
  for (var i = 0; i < ps.length; i++) {
    var t = (ps[i].textContent || '').trim();
    if (t.indexOf('製品名') === 0 && t.length < 80) { startIdx = i; break; }
  }
  if (startIdx < 0) return 'no-start';

  // rewrite each of the 6 rows as a labelled bullet, keeping the author's text
  for (var r = 0; r < rows.length && (startIdx + r) < ps.length; r++) {
    var row = rows[r];
    var label = '**' + row[0] + '**｜' + row[1] + '｜' + row[2] + '｜' + row[3];
    var el = ps[startIdx + r];
    el.setAttribute('data-dsh-row', String(r));
    el.textContent = row[0] === '製品名'
      ? '【' + row[0] + '｜' + row[1] + '｜' + row[2] + '｜' + row[3] + '】'
      : '・' + row[0] + '｜' + row[1] + '｜' + row[2] + '｜' + row[3];
  }
  return 'rewritten';
})()
