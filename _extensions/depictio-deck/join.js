/* Local decks only (components.lua includes this when local/workshop.yml sets menti-code or
   app-base): the server address and the Mentimeter code written out on the slides, and a
   full-screen "how to join" card on the M key, for latecomers. */
(function () {
  var J = window.DEPICTIO_JOIN || {};
  var host = (J.app || '').replace(/^https?:\/\//, '').replace(/\/+$/, '');
  var box = null;

  function el(tag, css, html) {
    var e = document.createElement(tag);
    e.style.cssText = css;
    if (html !== undefined) e.innerHTML = html;
    return e;
  }
  function card(n, title, big, extra) {
    return '<div style="display:flex;align-items:center;gap:3vw;background:#fff;border:2px solid #e4e6f0;border-radius:28px;padding:4vh 3vw;box-shadow:0 8px 30px rgba(0,0,0,.08);">' +
      (extra || '') + '<div><div style="font-size:2.4vw;font-weight:600;color:#5b5b7a;">' + n + ' · ' + title + '</div>' +
      '<div style="font-size:' + big.size + ';font-weight:800;color:#0B0B2B;letter-spacing:.02em;line-height:1.15;font-variant-numeric:tabular-nums;">' + big.text + '</div></div></div>';
  }
  function build() {
    box = el('div', 'position:fixed;inset:0;z-index:9999;background:#f8f9fc;display:none;flex-direction:column;justify-content:center;align-items:center;gap:4vh;font-family:Inter,system-ui,sans-serif;cursor:pointer;');
    box.className = 'dp-join';
    var h = '';
    if (host) h += card(1, 'Open the workshop server', { text: host, size: '4.6vw' });
    if (J.code) h += card(host ? 2 : 1, 'Polls: menti.com, code', { text: J.code, size: '9vw' },
      J.qr ? '<div style="width:16vw;height:16vw;flex:none;">' + J.qr + '</div>' : '');
    box.innerHTML = h + '<div style="font-size:1.3vw;color:#868e96;">M or Esc to close</div>';
    box.addEventListener('click', function () { show(false); });
    document.body.appendChild(box);
  }
  function show(on) {
    if (!box) build();
    box.style.display = (on === undefined ? box.style.display === 'none' : on) ? 'flex' : 'none';
  }

  function decorate() {
    if (host) document.querySelectorAll('.reveal .slides .lnk').forEach(function (s) {
      if (!/workshop server address/i.test(s.textContent)) return;
      s.innerHTML = '<a href="' + J.app + '" target="_blank" rel="noopener" style="font-size:12px;font-weight:800;white-space:nowrap;">' + host + '</a>';
    });
    if (!J.code) return;
    var chip = '<b style="font-size:30px;font-weight:800;color:#0B0B2B;letter-spacing:.03em;white-space:nowrap;font-variant-numeric:tabular-nums;margin-left:12px;">' + J.code + '</b>';
    /* question slides that say "same code": write it */
    document.querySelectorAll('.reveal .slides .pollbar').forEach(function (bar) {
      var q = bar.querySelector('.q') || bar;
      q.insertAdjacentHTML('beforeend', chip);
    });
    /* live results: keep the code by the title for those who join late, so the chart gets the height */
    document.querySelectorAll('.reveal .slides .menti-live').forEach(function (m) {
      m.insertAdjacentHTML('afterend', '<div class="dp-code" style="position:absolute;right:0;top:14px;font-size:17px;font-weight:600;color:#5b5b7a;line-height:1.3;">menti.com ' + chip + '</div>');
    });
  }

  /* Automatic sign-in: start.command writes the session to a randomly named file and passes
     its name as ?s=. A hidden frame hands it to the server (#auth=, which the app consumes and
     strips), so every app frame of the deck is signed in and no link carries the token. */
  function signIn() {
    var name = new URLSearchParams(location.search).get('s') || '';
    if (!J.app || !/^session-[0-9a-f]{32}\.js$/.test(name)) return;
    var s = document.createElement('script');
    s.src = name;
    s.onload = function () {
      var hash = encodeURIComponent(btoa(unescape(encodeURIComponent(JSON.stringify(window.DEPICTIO_SESSION)))));
      delete window.DEPICTIO_SESSION;
      var f = document.createElement('iframe');
      f.style.cssText = 'position:fixed;width:1px;height:1px;opacity:0;pointer-events:none;';
      f.addEventListener('load', function () { setTimeout(function () { f.remove(); }, 4000); });
      f.src = J.app.replace(/\/*$/, '/') + 'dashboards#auth=' + hash;
      document.body.appendChild(f);
    };
    document.body.appendChild(s);
  }

  (function wait() {
    if (document.readyState === 'loading' || !(window.Reveal && Reveal.isReady && Reveal.isReady())) return setTimeout(wait, 100);
    decorate();
    signIn();
    Reveal.addKeyBinding({ keyCode: 77, key: 'M', description: 'How to join: server and Mentimeter code' }, function () { show(); });
    document.addEventListener('keydown', function (e) {
      if (e.key === 'Escape' && box && box.style.display !== 'none') { e.preventDefault(); e.stopImmediatePropagation(); show(false); }
    }, true);
  })();
})();
