(function () {
  var ms = document.querySelectorAll('[data-message-author-role=assistant]');
  if (!ms.length) return '';
  return ms[ms.length - 1].innerText || '';
})()
