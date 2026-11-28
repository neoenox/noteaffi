(function () {
  var ed = document.querySelector('[contenteditable=true]');
  if (!ed) return 'no-ed';
  var rows = [
    '【製品名｜価格（2026年11月27日時点）｜主要スペック｜向いている人】',
    '・audio-technica AT2020USB-XP｜26,620円｜バックエレクトレット・コンデンサー型／単一指向性（心型）、16bit/24bit、44.1/48/88.2/96/192kHz、USB Type-C、XLRなし、3.5mmヘッドホン出力、USB電源（DC5V）、φ52mm×142mm／約375g｜付属品をそろえて録音を始めたい人',
    '・Shure MV7+（MV7+-K-J）｜47,000円｜ダイナミック型（ムービングコイル）／単一指向性（カーディオイド）、16/24bit、44.1/48kHz、USB-C＋XLR、3.5mmヘッドホン出力、573.5g｜反響の大きい部屋で配信したい人',
    '・RODE NT-USB Mini｜22,000円｜コンデンサー（エレクトレット）／カーディオイド、24bit／48kHz、USB-C、3.5mmヘッドホン出力、幅89mm×高さ141mm｜デスクが狭い人',
    '・Logicool G Blue Yeti（BM400）｜22,500円｜コンデンサー（14mm×3）／4パターン、16bit／48kHz、USB（mini-B）、3.5mmヘッドホン出力、マイク0.55kg｜複数人や複数音源を録る人',
    '・Logicool G Blue Yeti Nano（BM300）｜21,500円｜コンデンサー（14mm×2）／2パターン、24bit／48kHz、USB、0.63kg｜コンパクトに収録したい人'
  ];
  var ps = ed.querySelectorAll('p');
  var start = -1;
  for (var i = 0; i < ps.length; i++) {
    var t = (ps[i].textContent || '').trim();
    if (t.indexOf('製品名') === 0 && t.length < 80) { start = i; break; }
  }
  if (start < 0) return 'no-start';
  for (var r = 0; r < rows.length && (start + r) < ps.length; r++) {
    ps[start + r].textContent = rows[r];
  }
  return 'rewritten';
})()
