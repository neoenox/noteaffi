(function () {
  var app = document.getElementById('app');
  if (!app) return JSON.stringify({ error: 'no app' });
  var h = app.innerHTML;
  var out = {};

  // Vue component tag still unresolved => props carry the data
  var urls = h.match(/https:\/\/[^"'<>\\ ]*afl\.rakuten\.co\.jp[^"'<>\\ ]*/g) || [];
  out.aflUrls = urls.slice(0, 5);

  // any element with a value attribute containing rakuten affiliate domain
  var inputs = Array.prototype.slice.call(document.querySelectorAll('input, textarea'));
  out.inputs = inputs.map(function (el) {
    return { name: el.name, id: el.id, value: (el.value || '').slice(0, 300) };
  }).slice(0, 10);

  out.tag = h.slice(0, 120);

  // look for the affiliate url inside the JSON data attribute
  var dv = app.querySelector('[data]');
  if (dv) {
    var d = dv.getAttribute('data') || '';
    var idx = d.indexOf('afl.rakuten.co.jp');
    out.dataHint = idx >= 0 ? d.slice(Math.max(0, idx - 200), idx + 200) : 'none';
  }
  return JSON.stringify(out);
})()
