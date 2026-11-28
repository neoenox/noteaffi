(function () {
  var res = { url: null, html: null, error: null };
  var tas = document.querySelectorAll('textarea');
  for (var i = 0; i < tas.length; i++) {
    var v = tas[i].value || '';
    if (v.indexOf('hb.afl.rakuten.co.jp') >= 0) {
      res.html = v;
      var m = v.match(/href="([^"]+)"/);
      if (m) res.url = m[1];
      return JSON.stringify(res);
    }
  }
  // fallback: look for a plain URL input
  var ins = document.querySelectorAll('input');
  for (var j = 0; j < ins.length; j++) {
    var iv = ins[j].value || '';
    if (iv.indexOf('hb.afl.rakuten.co.jp') >= 0) { res.url = iv; return JSON.stringify(res); }
  }
  res.error = 'no-link-found';
  return JSON.stringify(res);
})()
