(function () {
  var text = decodeURIComponent(escape(atob(window.__revB64 || '')));
  if (!text) return 'no-payload';
  var box = document.querySelector('#prompt-textarea')
         || document.querySelector('rich-textarea div[contenteditable="true"]')
         || document.querySelector('div[contenteditable="true"]')
         || document.querySelector('textarea');
  if (!box) return 'no-box';
  box.focus();
  if (box.tagName === 'TEXTAREA') {
    var setter = Object.getOwnPropertyDescriptor(window.HTMLTextAreaElement.prototype, 'value').set;
    setter.call(box, text);
    box.dispatchEvent(new Event('input', { bubbles: true }));
  } else {
    var dt = new DataTransfer();
    dt.setData('text/plain', text);
    box.dispatchEvent(new ClipboardEvent('paste', { clipboardData: dt, bubbles: true, cancelable: true }));
  }
  return 'inserted:' + text.length;
})()
