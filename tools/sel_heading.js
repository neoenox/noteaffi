(function () {
  var h2 = window.__dshH2 || [];
  var h3 = window.__dshH3 || [];
  var ed = document.querySelector('[contenteditable=true]');
  if (!ed) return 'no-ed';
  var ps = ed.querySelectorAll('p');
  for (var i = 0; i < ps.length; i++) {
    var t = ps[i].textContent.trim();
    var want = null;
    for (var a = 0; a < h2.length; a++) if (h2[a] === t) { want = 'h2'; break; }
    if (!want) for (var b = 0; b < h3.length; b++) if (h3[b] === t) { want = 'h3'; break; }
    if (want) {
      var sel = getSelection();
      var rr = document.createRange();
      rr.selectNodeContents(ps[i]);
      sel.removeAllRanges();
      sel.addRange(rr);
      window.__dshWant = want;
      return 'sel:' + want + ':' + t.slice(0, 16);
    }
  }
  return 'done';
})()
