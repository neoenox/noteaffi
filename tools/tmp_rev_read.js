(function () {
  var out = {};
  out.url = location.href;
  var main = document.querySelector('main') || document.body;
  out.text = (main.innerText || '').slice(-20000);
  return JSON.stringify(out);
})()
