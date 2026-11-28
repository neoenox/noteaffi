(function () {
  var b64 = window.__imgB64;
  var mime = window.__imgMime || 'image/png';
  var name = window.__imgName || 'image.png';
  if (!b64) return 'no-b64';
  var bin = atob(b64);
  var arr = new Uint8Array(bin.length);
  for (var i = 0; i < bin.length; i++) arr[i] = bin.charCodeAt(i);
  var blob = new Blob([arr], { type: mime });
  var file = new File([blob], name, { type: mime, lastModified: Date.now() });
  var dt = new DataTransfer();
  dt.items.add(file);
  var inp = document.querySelector('input[type=file]');
  if (!inp) return 'no-input';
  var setter = Object.getOwnPropertyDescriptor(window.HTMLInputElement.prototype, 'files').set;
  setter.call(inp, dt.files);
  inp.dispatchEvent(new Event('change', { bubbles: true }));
  return 'set:' + file.size + ':' + name;
})()
