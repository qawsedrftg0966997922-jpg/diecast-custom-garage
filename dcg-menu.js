(() => {
  if (document.getElementById('dcgMenuToggle')) return;
  const groups = [
    { title: '網站首頁', links: [['首頁', './']] },
    { title: '收藏管理', links: [['我的收藏', 'collection.html'], ['進階收藏功能', 'features.html']] },
    { title: '改裝專區', links: [['改裝教學', 'guides.html'], ['改裝工具清單', 'toolkit.html'], ['改裝預算計算器', 'budget.html'], ['作品投稿', 'submit-work.html']] },
    { title: '最新資訊', links: [['1:64 模型車情報', 'news.html'], ['全球新車速報', 'car-news.html']] },
    { title: '會員中心', links: [['會員專區', 'member.html'], ['會員登入／註冊', 'login.html']] },
    { title: '車友交流', links: [['DCG 車友交流論壇', 'https://diecastcustomgarage.freeflarum.com/']] }
  ];
  const style = document.createElement('style');
  style.textContent = `
    #dcgMenuToggle{position:fixed;z-index:10002;left:16px;top:14px;width:46px;height:44px;padding:9px;border:1px solid #8d713d;background:#171511;color:#e0c27b;display:grid;place-content:center;gap:5px;cursor:pointer;box-shadow:0 4px 18px #0008}
    #dcgMenuToggle span{display:block;width:23px;height:2px;background:#e0c27b;transition:transform .2s,opacity .2s}
    #dcgMenuToggle[aria-expanded="true"] span:first-child{transform:translateY(7px) rotate(45deg)}
    #dcgMenuToggle[aria-expanded="true"] span:nth-child(2){opacity:0}
    #dcgMenuToggle[aria-expanded="true"] span:last-child{transform:translateY(-7px) rotate(-45deg)}
    #dcgMenuShade{position:fixed;inset:0;z-index:10000;background:#0009;opacity:0;visibility:hidden;transition:opacity .2s,visibility .2s}
    #dcgMenuShade.open{opacity:1;visibility:visible}
    #dcgMenuPanel{position:fixed;z-index:10001;inset:0 auto 0 0;width:min(340px,88vw);overflow-y:auto;background:linear-gradient(160deg,#1d1a14,#101010 65%);border-right:1px solid #806638;box-shadow:12px 0 36px #0009;transform:translateX(-105%);transition:transform .24s ease;padding:24px 20px 34px}
    #dcgMenuPanel.open{transform:translateX(0)}
    #dcgMenuPanel .dcg-menu-head{padding:48px 8px 18px;border-bottom:1px solid #403725;margin-bottom:12px}
    #dcgMenuPanel .dcg-menu-title{color:#e0c27b;font-weight:800;letter-spacing:2px;font-size:14px}
    #dcgMenuPanel .dcg-menu-sub{color:#a9a093;font-size:11px;margin-top:5px}
    #dcgMenuPanel .dcg-menu-group{padding:10px 0;border-bottom:1px solid #302b22}
    #dcgMenuPanel .dcg-menu-group h2{font-size:11px;letter-spacing:2px;color:#b99555;margin:0 8px 6px;font-weight:700}
    #dcgMenuPanel a{display:block;padding:9px 10px;color:#eee8dc;text-decoration:none;font-size:14px;border-left:2px solid transparent}
    #dcgMenuPanel a:hover,#dcgMenuPanel a:focus-visible{background:#2a2419;border-left-color:#d4b36b;color:#f2d99b;outline:none}
    #dcgMenuPanel .dcg-menu-foot{font-size:11px;color:#8f887b;padding:18px 8px 0;line-height:1.7}
    @media(prefers-reduced-motion:reduce){#dcgMenuToggle span,#dcgMenuShade,#dcgMenuPanel{transition:none}}
    @media(max-width:600px){#dcgMenuToggle{left:12px;top:10px}}
  `;
  document.head.appendChild(style);
  const shade = document.createElement('div');
  shade.id = 'dcgMenuShade';
  shade.setAttribute('aria-hidden', 'true');
  const panel = document.createElement('aside');
  panel.id = 'dcgMenuPanel';
  panel.setAttribute('aria-label', 'DCG 網站目錄');
  panel.setAttribute('aria-hidden', 'true');
  panel.innerHTML = '<div class="dcg-menu-head"><div class="dcg-menu-title">DIECAST CUSTOM GARAGE</div><div class="dcg-menu-sub">1:64 DIECAST CUSTOM & COLLECTION</div></div>';
  groups.forEach(group => {
    const section = document.createElement('section');
    section.className = 'dcg-menu-group';
    const heading = document.createElement('h2');
    heading.textContent = group.title;
    section.appendChild(heading);
    group.links.forEach(([label, href]) => {
      const a = document.createElement('a');
      a.href = href;
      a.textContent = label;
      if (href.startsWith('https://')) { a.target = '_blank'; a.rel = 'noopener noreferrer'; }
      const current = location.pathname.split('/').pop() || 'index.html';
      if (!href.startsWith('https://') && (href === './' ? current === 'index.html' : href.split('#')[0] === current)) a.setAttribute('aria-current', 'page');
      section.appendChild(a);
    });
    panel.appendChild(section);
  });
  const foot = document.createElement('div');
  foot.className = 'dcg-menu-foot';
  foot.textContent = 'DCG｜持續擴充模型車收藏、改裝與交流功能';
  panel.appendChild(foot);
  const button = document.createElement('button');
  button.id = 'dcgMenuToggle';
  button.type = 'button';
  button.setAttribute('aria-label', '開啟網站目錄');
  button.setAttribute('aria-controls', 'dcgMenuPanel');
  button.setAttribute('aria-expanded', 'false');
  button.innerHTML = '<span></span><span></span><span></span>';
  document.body.append(shade, panel, button);
  let previousFocus = null;
  function setOpen(open) {
    button.setAttribute('aria-expanded', String(open));
    button.setAttribute('aria-label', open ? '關閉網站目錄' : '開啟網站目錄');
    shade.classList.toggle('open', open);
    panel.classList.toggle('open', open);
    panel.setAttribute('aria-hidden', String(!open));
    shade.setAttribute('aria-hidden', String(!open));
    document.body.style.overflow = open ? 'hidden' : '';
    if (open) { previousFocus = document.activeElement; const first = panel.querySelector('a'); if (first) first.focus(); }
    else if (previousFocus && previousFocus.focus) previousFocus.focus();
  }
  button.addEventListener('click', () => setOpen(button.getAttribute('aria-expanded') !== 'true'));
  shade.addEventListener('click', () => setOpen(false));
  panel.addEventListener('click', event => { if (event.target.closest('a')) setOpen(false); });
  document.addEventListener('keydown', event => { if (event.key === 'Escape' && button.getAttribute('aria-expanded') === 'true') setOpen(false); });
})();