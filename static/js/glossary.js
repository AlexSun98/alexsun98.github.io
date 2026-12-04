/* Glossary tips for posts and chapters.

   A post may end with a "Glossary" section holding one table, term in the first
   column and meaning in the second. Every term token in the post body
   (***term*** in markdown) that matches a row gets a tip on hover or focus, and
   a click jumps to its row. Same idea as the Zoocraft map: hover a marked word
   to see its meaning, click to reach the glossary.

   No glossary section, no effect. */
(function () {
  var md = document.querySelector('.md');
  if (!md) return;

  var head = Array.prototype.filter.call(md.querySelectorAll('h2'), function (h) {
    return h.textContent.trim().toLowerCase() === 'glossary';
  })[0];
  if (!head) return;

  /* The first table after the heading, before the next h2. */
  var table = null, el = head.nextElementSibling;
  while (el && el.tagName !== 'H2') {
    if (el.tagName === 'TABLE') { table = el; break; }
    var inner = el.querySelector && el.querySelector('table');
    if (inner) { table = inner; break; }
    el = el.nextElementSibling;
  }
  if (!table) return;
  table.classList.add('glossary');

  function key(s) { return s.trim().toLowerCase().replace(/\s+/g, ' '); }

  var entries = {};
  Array.prototype.forEach.call(table.querySelectorAll('tbody tr'), function (tr, i) {
    var cells = tr.children;
    if (cells.length < 2) return;
    var name = cells[0].textContent.trim();
    tr.id = 'gl-' + i;
    entries[key(name)] = { name: name, text: cells[1].textContent.trim(), row: tr };
  });

  var tip = document.createElement('div');
  tip.className = 'term-tip';
  tip.setAttribute('role', 'tooltip');
  document.body.appendChild(tip);

  function show(t, e) {
    tip.textContent = '';
    var b = document.createElement('b');
    b.textContent = e.name;
    var s = document.createElement('small');
    s.textContent = 'Click for the glossary.';
    tip.appendChild(b);
    tip.appendChild(document.createTextNode(e.text));
    tip.appendChild(s);
    tip.style.display = 'block';
    var r = t.getBoundingClientRect(), w = tip.offsetWidth, h = tip.offsetHeight;
    var x = Math.min(Math.max(8, r.left), window.innerWidth - w - 8);
    var y = r.bottom + 8;
    if (y + h > window.innerHeight - 8) y = r.top - h - 8;
    tip.style.left = x + 'px';
    tip.style.top = y + 'px';
  }
  function hide() { tip.style.display = 'none'; }

  var tokens = md.querySelectorAll('em > strong, strong > em');
  Array.prototype.forEach.call(tokens, function (t) {
    if (table.contains(t)) return;
    var e = entries[key(t.textContent)];
    if (!e) return;
    t.classList.add('has-gloss');
    t.tabIndex = 0;
    t.addEventListener('mouseenter', function () { show(t, e); });
    t.addEventListener('focus', function () { show(t, e); });
    t.addEventListener('mouseleave', hide);
    t.addEventListener('blur', hide);
    function go() {
      hide();
      Array.prototype.forEach.call(table.querySelectorAll('tr.hit'), function (r) { r.classList.remove('hit'); });
      e.row.classList.add('hit');
      e.row.scrollIntoView({ behavior: 'smooth', block: 'center' });
    }
    t.addEventListener('click', go);
    t.addEventListener('keydown', function (ev) { if (ev.key === 'Enter') go(); });
  });

  window.addEventListener('scroll', hide, { passive: true });
})();
