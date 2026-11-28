window.__dshSubmit = function (target) {
  var boxes = document.querySelectorAll('input[placeholder]');
  for (var i = 0; i < boxes.length; i++) {
    var ph = boxes[i].getAttribute('placeholder') || '';
    if (ph.indexOf('URL') === 0) {
      var input = boxes[i];
      var setter = Object.getOwnPropertyDescriptor(window.HTMLInputElement.prototype, 'value').set;
      setter.call(input, target);
      input.dispatchEvent(new Event('input', { bubbles: true }));
      input.dispatchEvent(new Event('change', { bubbles: true }));
      var form = input.closest('form');
      if (form) {
        var btn = form.querySelector('button');
        if (btn) { btn.click(); return 'submitted-button'; }
        form.submit(); return 'submitted-form';
      }
      return 'no-form';
    }
  }
  return 'no-url-box';
};
function () { return 'loaded'; }
