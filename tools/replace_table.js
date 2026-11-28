(function () {
  var ed = document.querySelector('[contenteditable=true]');
  if (!ed) return 'no-ed';

  var b64 = window.__dshTableB64;
  if (!b64) return 'no-b64';
  var html = decodeURIComponent(escape(atob(b64)));

  // find the block that starts the comparison table by its first cell text
  var all = ed.querySelectorAll('p, li, ul, div');
  var anchor = null;
  for (var i = 0; i < all.length; i++) {
    var t = (all[i].textContent || '').trim();
    if (t.indexOf('製品名') === 0 && t.indexOf('向いている人') > 0 && t.length < 80) {
      anchor = all[i];
      break;
    }
  }
  if (!anchor) return 'no-anchor';

  // the container to replace: the UL if present, otherwise the block itself
  var container = anchor.closest('ul');
  if (!container) {
    // collect the table row paragraphs (6 of them) and replace them as a run
    var ps = [];
    var cur = anchor;
    for (var k = 0; k < 6 && cur; k++) {
      if (cur.tagName === 'P') ps.push(cur);
      cur = cur.nextElementSibling;
    }
    if (ps.length < 2) return 'no-run';
    var ph0 = document.createElement('div');
    ph0.innerHTML = html;
    var tbl0 = ph0.firstChild;
    ps[0].parentNode.insertBefore(tbl0, ps[0]);
    for (var m = 0; m < ps.length; m++) { ps[m].parentNode.removeChild(ps[m]); }
    return 'replaced-run:' + tbl0.querySelectorAll('tr').length;
  }

  var ph = document.createElement('div');
  ph.innerHTML = html;
  var table = ph.firstChild;
  container.parentNode.insertBefore(table, container);
  container.parentNode.removeChild(container);
  return 'replaced-ul:' + table.querySelectorAll('tr').length;
})()
