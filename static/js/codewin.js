/* Copy button for code windows.

   layouts/_default/_markup/render-codeblock.html draws every fenced code block
   as a window with a copy button in its title bar. This copies the code as
   plain text and says so on the button for a moment. */
(function () {
  var wins = document.querySelectorAll('.codewin');
  Array.prototype.forEach.call(wins, function (win) {
    var btn = win.querySelector('.copy');
    var code = win.querySelector('pre');
    if (!btn || !code) return;
    /* The clipboard API needs a secure page and a focused one. When it is
       missing or refuses, fall back to selecting the text in a hidden field. */
    function legacy(text) {
      var ta = document.createElement('textarea');
      ta.value = text;
      ta.setAttribute('readonly', '');
      ta.style.position = 'fixed';
      ta.style.opacity = '0';
      document.body.appendChild(ta);
      ta.select();
      var ok = false;
      try { ok = document.execCommand('copy'); } catch (e) { ok = false; }
      document.body.removeChild(ta);
      return ok;
    }
    function write(text) {
      if (navigator.clipboard && navigator.clipboard.writeText) {
        return navigator.clipboard.writeText(text).catch(function () {
          if (!legacy(text)) throw new Error('copy refused');
        });
      }
      return legacy(text) ? Promise.resolve() : Promise.reject(new Error('copy refused'));
    }

    var timer = null;
    btn.addEventListener('click', function () {
      var text = code.textContent.replace(/\n$/, '');
      write(text).then(function () {
        btn.textContent = 'copied';
        btn.classList.add('done');
      }, function () {
        btn.textContent = 'failed';
      }).then(function () {
        clearTimeout(timer);
        timer = setTimeout(function () {
          btn.textContent = 'copy';
          btn.classList.remove('done');
        }, 1600);
      });
    });
  });
})();
