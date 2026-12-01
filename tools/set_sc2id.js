// tools/set_sc2id.js — 楽天アフィリエイトのリンク作成画面で計測IDを選ぶ（rakuten_link.sh が内部で使う）。
//
// `__SC2ID__` は rakuten_link.sh が計測IDへ置換してから evaluate する。直接実行しない。
// 画面の作りは変わるので決め打ちセレクタにせず、「計測ID欄の select」→「value かラベルが一致する要素」の順に試す。
// 選べたかどうかは生成物で判定する（rakuten_link.sh の sc2id_ok）。
(function () {
  var id = '__SC2ID__';

  function fire(el) {
    el.dispatchEvent(new Event('input', { bubbles: true }));
    el.dispatchEvent(new Event('change', { bubbles: true }));
  }

  function nearLabel(el) {
    var f = el.closest('label, tr, .form-group, .field');
    return ((el.getAttribute('aria-label') || '') + (el.name || '') + ' ' +
            (f ? f.textContent || '' : '')).slice(0, 300);
  }

  function done(how) { return JSON.stringify({ ok: true, how: how }); }

  var sels = document.querySelectorAll('select');
  for (var i = 0; i < sels.length; i++) {
    if (nearLabel(sels[i]).indexOf('計測') < 0) continue;
    for (var j = 0; j < sels[i].options.length; j++) {
      var o = sels[i].options[j];
      if (o.value === id || (o.textContent || '').trim() === id) {
        sels[i].value = o.value;
        fire(sels[i]);
        return done('select');
      }
    }
  }

  var cand = document.querySelectorAll('input[type=radio], input[type=checkbox], li, button, label');
  for (var k = 0; k < cand.length; k++) {
    var e = cand[k];
    if ((e.value || '') !== id && (e.textContent || '').trim() !== id) continue;
    if (e.tagName !== 'INPUT' && nearLabel(e).indexOf('計測') < 0) continue;
    if (typeof e.click === 'function') e.click(); else fire(e);
    if (e.tagName === 'INPUT') fire(e);
    return done(e.tagName.toLowerCase());
  }

  return JSON.stringify({ ok: false, reason: '計測IDの選択肢が見つからない（楽天側で作成したか確認）' });
})()
