(() => {
  if (document.getElementById('dcgMenuPanel')) return;
  const groups = [
    { title: '網站總覽', links: [['首頁', 'home.html'], ['年度節慶活動中心', 'holiday-center.html'], ['全站搜尋', 'search.html']] },
    { title: '一、基本收藏管理', links: [['收藏清單與新增編輯', 'collection.html#carForm'], ['待入手願望清單', 'collection.html#wishlistTitle'], ['搜尋、篩選與排序', 'collection.html#listTitle'], ['收藏統計與品牌統計', 'collection.html#brandStatsTitle']] },
    { title: '二、品牌與系列資料庫', links: [['品牌車款與產品編號資料庫', 'brand-catalog.html'], ['品牌分類與車款紀錄', 'collection.html#brand'], ['系列／車系資料', 'collection.html#series']] },
    { title: '三、收藏詳細資訊', links: [['購買價格、日期與市場參考價', 'collection.html#carForm'], ['車色、版本、車況與盒況', 'collection.html#carForm'], ['收藏照片與備註', 'collection.html#carForm']] },
    { title: '四、進階收藏功能', links: [['價格紀錄、新品追蹤、AI 工具', 'features.html'], ['收藏完成度與排行榜', 'features.html#rank'], ['收藏匯出、備份與還原', 'collection.html#exportJson']] },
    { title: '五、車友交流功能', links: [['車友交流中心（動態／私訊／通知）', 'community.html'], ['改裝作品工坊（前後對比／排行榜）', 'workshop.html'], ['DCG 多元投票中心', 'voting.html'], ['公開收藏與分享連結', 'collection.html#shareArea'], ['車友個人收藏展示頁', 'showcase.html'], ['交換／二手交易', 'features.html#market'], ['改裝作品投稿', 'workshop.html'], ['車友交流論壇', 'https://diecastcustomgarage.freeflarum.com/'], ['Facebook 社團介紹與加入', 'facebook-community.html'], ['直接加入 DCG Facebook 社團', 'https://www.facebook.com/groups/1135650059267633?locale=zh_TW']] },
    { title: '六、帳號與使用體驗', links: [['會員專區與展示資料設定', 'member.html'], ['會員訂單中心／蝦皮賣場管理', 'orders.html'], ['我的個人展示頁', 'showcase.html'], ['登入／註冊（含 Google 登入入口）', 'login.html'], ['隱私與公開設定', 'collection.html#isPublic']] },
    { title: '合作賣家與活動', links: [['合作賣家專區', 'vendors.html'], ['抽獎活動中心', 'giveaways.html'], ['申請合作', 'vendor-apply.html'], ['合作賣家中心／管理', 'vendor-center.html'], ['合作賣家審核（管理員）', 'vendor-admin.html']] },
    { title: '網站管理', links: [['雙 AI 協作中心（ChatGPT × Gemini）', 'ai-center.html'], ['年度節慶管理', 'holiday-admin.html'], ['管理員後台', 'admin.html']] },
    { title: 'DCG 內容專區', links: [['改裝教學', 'guides.html'], ['改裝工具清單', 'toolkit.html'], ['改裝預算計算器', 'budget.html'], ['1:64 模型車情報', 'news.html'], ['全球新車速報', 'car-news.html'], ['台灣現行車型資料庫', 'car-spec.html']] }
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
    header .top,header .nav{padding-left:60px}
    @media(prefers-reduced-motion:reduce){#dcgMenuToggle span,#dcgMenuShade,#dcgMenuPanel{transition:none}}
    @media(max-width:600px){#dcgMenuToggle{left:12px;top:10px}}
    @media(max-width:760px){header .nav{min-height:0;padding:10px 0 7px;align-items:stretch;flex-direction:column;gap:8px}header .logo{font-size:12px;letter-spacing:1px;line-height:1.35}header .navlinks{display:flex!important;width:100%;max-width:100%;gap:7px;overflow-x:auto;overflow-y:hidden;flex-wrap:nowrap;white-space:nowrap;padding:2px 0 9px;scrollbar-width:thin;scrollbar-color:#8d713d #211e18;-webkit-overflow-scrolling:touch;overscroll-behavior-x:contain;scroll-snap-type:x proximity}header .navlinks a{flex:0 0 auto;padding:7px 12px;border:1px solid #39342b;background:#191919;font-size:12px;scroll-snap-align:start}header .navlinks .login{border-color:#8d713d;background:#211e18}#dcgMenuToggle{display:grid!important;left:12px;top:10px;width:44px;height:42px}#dcgMenuPanel{width:min(330px,88vw);padding:18px 16px 28px}#dcgMenuPanel .dcg-menu-head{padding-top:46px}#dcgMenuPanel a{min-height:42px;padding:10px;font-size:13px}#dcgBackTop{right:14px;bottom:calc(14px + env(safe-area-inset-bottom))}}
  `;

  style.textContent += `
    @media(min-width:761px){header .nav{gap:18px;min-width:0}header .logo{flex:0 0 auto;white-space:nowrap;font-size:13px;letter-spacing:.8px}header .navlinks{display:flex!important;flex:1 1 auto;min-width:0;max-width:calc(100% - 205px);overflow-x:auto;overflow-y:hidden;flex-wrap:nowrap;white-space:nowrap;gap:16px;padding:8px 4px;scrollbar-width:thin;scrollbar-color:#8d713d #211e18;overscroll-behavior-x:contain}header .navlinks a{flex:0 0 auto;white-space:nowrap;font-size:12px;letter-spacing:0}header .navlinks::-webkit-scrollbar{height:6px}header .navlinks::-webkit-scrollbar-track{background:#211e18}header .navlinks::-webkit-scrollbar-thumb{background:#8d713d;border-radius:8px}}
    body{font-family:"Noto Sans TC","Microsoft JhengHei",Arial,sans-serif;letter-spacing:0;font-weight:400}
    h1,h2,h3,h4{letter-spacing:0;font-weight:650}
    p,li,label,input,button,select,textarea{letter-spacing:0}
    @media(max-width:760px){header .logo{font-weight:650}header .navlinks a{font-weight:500;border-radius:4px}}
    @keyframes dcgFadeUp{from{opacity:0;transform:translateY(22px)}to{opacity:1;transform:translateY(0)}}
    @keyframes dcgSoftGlow{0%,100%{box-shadow:0 0 0 rgba(197,164,94,0)}50%{box-shadow:0 0 24px rgba(197,164,94,.13)}}
    body.dcg-motion-ready main{animation:dcgFadeUp .65s cubic-bezier(.2,.7,.2,1) both}
    .dcg-reveal{opacity:0;transform:translateY(22px);transition:opacity .65s ease,transform .65s cubic-bezier(.2,.7,.2,1)}
    .dcg-reveal.dcg-visible{opacity:1;transform:translateY(0)}
    .dcg-reveal.dcg-visible.dcg-glow{animation:dcgSoftGlow 2.8s ease-in-out 1}
    .dcg-motion-ready .btn,.dcg-motion-ready button,.dcg-motion-ready .button{transition:transform .22s ease,box-shadow .22s ease,background-color .22s ease,border-color .22s ease}
    .dcg-motion-ready .btn:hover,.dcg-motion-ready button:hover,.dcg-motion-ready .button:hover{transform:translateY(-2px);box-shadow:0 7px 20px rgba(197,164,94,.16)}
    .dcg-motion-ready .card,.dcg-motion-ready .poll,.dcg-motion-ready .panel,.dcg-motion-ready .stat,.dcg-motion-ready .backup-action{transition:transform .25s ease,border-color .25s ease,box-shadow .25s ease}
    .dcg-motion-ready .card:hover,.dcg-motion-ready .poll:hover,.dcg-motion-ready .panel:hover,.dcg-motion-ready .stat:hover,.dcg-motion-ready .backup-action:hover{transform:translateY(-4px);border-color:#8d713d;box-shadow:0 12px 30px rgba(0,0,0,.22)}
    .dcg-motion-ready .chip{transition:background .2s ease,color .2s ease,border-color .2s ease,transform .2s ease}
    .dcg-motion-ready .chip:hover{background:#2a2419;border-color:#c5a45e;color:#f2d99b;transform:translateY(-2px)}
    @media(prefers-reduced-motion:reduce){.dcg-motion-ready main img,.dcg-motion-ready main img:hover{transform:none!important;filter:none!important}}
    #dcgScrollProgress{position:fixed;z-index:10003;inset:0 auto auto 0;height:3px;width:100%;background:linear-gradient(90deg,#8d713d,#e5cc8d);transform:scaleX(0);transform-origin:left center;pointer-events:none;will-change:transform}
    #dcgBackTop{position:fixed;z-index:9998;right:20px;bottom:20px;width:44px;height:44px;border:1px solid #8d713d;border-radius:50%;background:#171511;color:#e0c27b;font-size:20px;box-shadow:0 5px 20px #0007;opacity:0;visibility:hidden;transform:translateY(10px);transition:opacity .22s,transform .22s,visibility .22s;cursor:pointer}
    #dcgBackTop.visible{opacity:1;visibility:visible;transform:translateY(0)}
    #dcgBackTop:hover{background:#2a2419;box-shadow:0 7px 22px rgba(197,164,94,.22)}
    .dcg-motion-ready main article,.dcg-motion-ready main .post,.dcg-motion-ready main .poll-list>* ,.dcg-motion-ready main .grid>* ,.dcg-motion-ready main .stats>*{transition:transform .25s ease,border-color .25s ease,box-shadow .25s ease}
    .dcg-motion-ready main article:hover,.dcg-motion-ready main .post:hover,.dcg-motion-ready main .poll-list>*:hover,.dcg-motion-ready main .grid>*:hover,.dcg-motion-ready main .stats>*:hover{border-color:#8d713d;box-shadow:0 10px 26px rgba(0,0,0,.2)}
    .dcg-motion-ready main img{transition:transform .45s cubic-bezier(.2,.7,.2,1),filter .35s ease}
    .dcg-motion-ready main a:focus-visible,.dcg-motion-ready main button:focus-visible,#dcgBackTop:focus-visible{outline:2px solid #e0c27b;outline-offset:3px}
    @media(hover:hover) and (pointer:fine){.dcg-motion-ready main .post:hover img,.dcg-motion-ready main article:hover img{transform:scale(1.025);filter:saturate(1.06)}}
    @media(prefers-reduced-motion:reduce){body.dcg-motion-ready main{animation:none}.dcg-reveal{opacity:1;transform:none;transition:none}#dcgBackTop{transition:none}.dcg-motion-ready .btn,.dcg-motion-ready button,.dcg-motion-ready .button,.dcg-motion-ready .card,.dcg-motion-ready .poll,.dcg-motion-ready .panel,.dcg-motion-ready .stat,.dcg-motion-ready .backup-action,.dcg-motion-ready .chip,.dcg-motion-ready main img,.dcg-motion-ready main article,.dcg-motion-ready main .post,.dcg-motion-ready main .poll-list>* ,.dcg-motion-ready main .grid>* ,.dcg-motion-ready main .stats>*{transition:none}.dcg-motion-ready .btn:hover,.dcg-motion-ready button:hover,.dcg-motion-ready .button:hover,.dcg-motion-ready .card:hover,.dcg-motion-ready .poll:hover,.dcg-motion-ready .panel:hover,.dcg-motion-ready .stat:hover,.dcg-motion-ready .backup-action:hover,.dcg-motion-ready .chip:hover{transform:none;box-shadow:none}}
  `;

  style.textContent += `
    /* DCG 全站質感動態：低干擾金色光暈、互動回饋與載入層次 */
    body{isolation:isolate}
    body::before{content:"";position:fixed;inset:-20%;z-index:-1;pointer-events:none;background:radial-gradient(ellipse at 12% 18%,rgba(197,164,94,.075),transparent 32%),radial-gradient(ellipse at 88% 72%,rgba(197,164,94,.055),transparent 34%);animation:dcgAmbientDrift 22s ease-in-out infinite alternate}
    @keyframes dcgAmbientDrift{from{transform:translate3d(-1.2%,0,0) scale(1)}to{transform:translate3d(1.2%,1%,0) scale(1.035)}}
    @keyframes dcgGoldSweep{0%{background-position:180% 0}100%{background-position:-180% 0}}
    @keyframes dcgBorderPulse{0%,100%{border-color:rgba(141,113,61,.45)}50%{border-color:rgba(224,194,123,.9)}}
    .dcg-motion-ready main .hero{position:relative;overflow:hidden}
    .dcg-motion-ready main .hero::after{content:"";position:absolute;inset:0;pointer-events:none;background:linear-gradient(110deg,transparent 25%,rgba(224,194,123,.055) 48%,transparent 68%);background-size:220% 100%;animation:dcgGoldSweep 11s linear infinite}
    .dcg-motion-ready main .hero>*{position:relative;z-index:1}
    .dcg-motion-ready main h1,.dcg-motion-ready main h2{ text-wrap:balance }
    .dcg-motion-ready main .btn,.dcg-motion-ready main button,.dcg-motion-ready main .button{position:relative;overflow:hidden}
    @media(hover:hover) and (pointer:fine){.dcg-motion-ready main .btn:hover,.dcg-motion-ready main button:hover,.dcg-motion-ready main .button:hover{border-color:#e0c27b}.dcg-motion-ready main a:not(.btn):not(.logo){text-decoration-color:rgba(224,194,123,.0);text-underline-offset:4px;transition:color .2s ease,text-decoration-color .2s ease}.dcg-motion-ready main a:not(.btn):not(.logo):hover{text-decoration:underline;text-decoration-color:rgba(224,194,123,.75)}}
    .dcg-motion-ready main section:not(.hero){position:relative}
    .dcg-motion-ready main section:not(.hero)::before{content:"";position:absolute;top:0;left:50%;width:min(180px,28vw);height:1px;transform:translateX(-50%);background:linear-gradient(90deg,transparent,rgba(197,164,94,.55),transparent);opacity:.55}
    .dcg-motion-ready main img{transform-origin:center;backface-visibility:hidden}
    .dcg-motion-ready main .card:hover,.dcg-motion-ready main .panel:hover,.dcg-motion-ready main article:hover{animation:dcgBorderPulse 1.6s ease-in-out 1}
    #dcgScrollProgress{box-shadow:0 0 10px rgba(224,194,123,.28)}
    #dcgBackTop{backdrop-filter:blur(8px)}
    @media(prefers-reduced-motion:reduce){body::before,.dcg-motion-ready main .hero::after{animation:none!important}.dcg-motion-ready main .card:hover,.dcg-motion-ready main .panel:hover,.dcg-motion-ready main article:hover{animation:none!important}}


    /* 第二批：導覽、首頁內容與選單的細節動態 */
    @keyframes dcgMenuEnter{from{opacity:0;transform:translateX(-10px)}to{opacity:1;transform:translateX(0)}}
    @keyframes dcgHeroTextEnter{from{opacity:0;transform:translateY(16px)}to{opacity:1;transform:translateY(0)}}
    @keyframes dcgRuleGrow{from{transform:scaleX(0);opacity:0}to{transform:scaleX(1);opacity:.7}}
    #dcgMenuPanel.open .dcg-menu-head{animation:dcgHeroTextEnter .42s ease both}
    #dcgMenuPanel.open .dcg-menu-group{animation:dcgMenuEnter .38s ease both}
    #dcgMenuPanel.open .dcg-menu-group:nth-of-type(2){animation-delay:.025s}
    #dcgMenuPanel.open .dcg-menu-group:nth-of-type(3){animation-delay:.05s}
    #dcgMenuPanel.open .dcg-menu-group:nth-of-type(4){animation-delay:.075s}
    #dcgMenuPanel.open .dcg-menu-group:nth-of-type(5){animation-delay:.1s}
    #dcgMenuPanel.open .dcg-menu-group:nth-of-type(6){animation-delay:.125s}
    #dcgMenuPanel.open .dcg-menu-group:nth-of-type(7){animation-delay:.15s}
    #dcgMenuPanel.open .dcg-menu-group:nth-of-type(8){animation-delay:.175s}
    #dcgMenuPanel.open .dcg-menu-group:nth-of-type(9){animation-delay:.2s}
    #dcgMenuPanel.open .dcg-menu-foot{animation:dcgHeroTextEnter .4s .22s ease both}
    body.dcg-scrolled header{box-shadow:0 8px 26px rgba(0,0,0,.24);border-bottom-color:rgba(197,164,94,.35);transition:box-shadow .25s ease,border-color .25s ease}
    body.dcg-scrolled header .nav{min-height:62px;transition:min-height .25s ease}
    header .nav{transition:min-height .25s ease}
    .dcg-motion-ready main .hero .eyebrow{animation:dcgHeroTextEnter .55s .08s ease both}
    .dcg-motion-ready main .hero h1{animation:dcgHeroTextEnter .65s .18s ease both}
    .dcg-motion-ready main .hero p{animation:dcgHeroTextEnter .65s .28s ease both}
    .dcg-motion-ready main .hero .actions{animation:dcgHeroTextEnter .65s .4s ease both}
    .dcg-motion-ready main .section-tag::after{content:"";display:block;width:44px;height:1px;margin-top:7px;background:linear-gradient(90deg,#c5a45e,transparent);transform-origin:left;animation:dcgRuleGrow .65s .15s ease both}
    .dcg-motion-ready main .grid>*:nth-child(3n+1),.dcg-motion-ready main .stats>*:nth-child(3n+1){transition-delay:0ms}
    .dcg-motion-ready main .grid>*:nth-child(3n+2),.dcg-motion-ready main .stats>*:nth-child(3n+2){transition-delay:70ms}
    .dcg-motion-ready main .grid>*:nth-child(3n),.dcg-motion-ready main .stats>*:nth-child(3n){transition-delay:140ms}
    .dcg-motion-ready main ::selection{background:rgba(197,164,94,.35);color:#fff}
    @media(prefers-reduced-motion:reduce){#dcgMenuPanel.open .dcg-menu-head,#dcgMenuPanel.open .dcg-menu-group,#dcgMenuPanel.open .dcg-menu-foot,.dcg-motion-ready main .hero .eyebrow,.dcg-motion-ready main .hero h1,.dcg-motion-ready main .hero p,.dcg-motion-ready main .hero .actions,.dcg-motion-ready main .section-tag::after{animation:none!important}body.dcg-scrolled header .nav{min-height:0}}


    /* 第三批：收藏、新聞、投票與作品展示專屬動態 */
    .dcg-motion-ready main .catalog-results>*,
    .dcg-motion-ready main .poll-list>*,
    .dcg-motion-ready main .backup-grid>*,
    .dcg-motion-ready main .update,
    .dcg-motion-ready main .option,
    .dcg-motion-ready main .option-result,
    .dcg-motion-ready main .photo-preview,
    .dcg-motion-ready main .album-preview,
    .dcg-motion-ready main .showcase-card,
    .dcg-motion-ready main .work-card{transition:transform .28s ease,border-color .28s ease,box-shadow .28s ease,opacity .55s ease}
    @media(hover:hover) and (pointer:fine){
      .dcg-motion-ready main .catalog-results>*:hover,
      .dcg-motion-ready main .poll-list>*:hover,
      .dcg-motion-ready main .backup-grid>*:hover,
      .dcg-motion-ready main .update:hover,
      .dcg-motion-ready main .option:hover,
      .dcg-motion-ready main .option-result:hover,
      .dcg-motion-ready main .photo-preview:hover,
      .dcg-motion-ready main .album-preview:hover,
      .dcg-motion-ready main .showcase-card:hover,
      .dcg-motion-ready main .work-card:hover{transform:translateY(-3px);border-color:#a8894d;box-shadow:0 10px 26px rgba(0,0,0,.22)}
      .dcg-motion-ready main .poll-cover img,
      .dcg-motion-ready main .option-img img,
      .dcg-motion-ready main .photo-preview img,
      .dcg-motion-ready main .album-preview img{transition:transform .4s ease,filter .35s ease}
      .dcg-motion-ready main .poll-cover:hover img,
      .dcg-motion-ready main .option-img:hover img,
      .dcg-motion-ready main .photo-preview:hover img,
      .dcg-motion-ready main .album-preview:hover img{transform:scale(1.035);filter:saturate(1.08)}
    }
    .dcg-motion-ready main .stat{position:relative;overflow:hidden}
    .dcg-motion-ready main .stat::after{content:"";position:absolute;left:0;right:0;bottom:0;height:2px;background:linear-gradient(90deg,transparent,#c5a45e,transparent);transform:scaleX(.25);opacity:.35;transition:transform .35s ease,opacity .35s ease}
    .dcg-motion-ready main .stat:hover::after{transform:scaleX(1);opacity:.9}
    .dcg-motion-ready main .option-result .bar>*,.dcg-motion-ready main .option-result .bar span{transition:width .75s cubic-bezier(.2,.7,.2,1)}
    .dcg-motion-ready main .tabs .tab,.dcg-motion-ready main .toolbar button,.dcg-motion-ready main .filters button{transition:color .2s ease,background .2s ease,border-color .2s ease,transform .2s ease}
    .dcg-motion-ready main .tabs .tab:hover,.dcg-motion-ready main .toolbar button:hover,.dcg-motion-ready main .filters button:hover{transform:translateY(-1px);border-color:#c5a45e}
    @media(prefers-reduced-motion:reduce){.dcg-motion-ready main .catalog-results>*,.dcg-motion-ready main .poll-list>*,.dcg-motion-ready main .backup-grid>*,.dcg-motion-ready main .update,.dcg-motion-ready main .option,.dcg-motion-ready main .option-result,.dcg-motion-ready main .photo-preview,.dcg-motion-ready main .album-preview,.dcg-motion-ready main .showcase-card,.dcg-motion-ready main .work-card,.dcg-motion-ready main .stat::after,.dcg-motion-ready main .poll-cover img,.dcg-motion-ready main .option-img img{transition:none!important}.dcg-motion-ready main .catalog-results>*:hover,.dcg-motion-ready main .poll-list>*:hover,.dcg-motion-ready main .backup-grid>*:hover,.dcg-motion-ready main .update:hover,.dcg-motion-ready main .option:hover,.dcg-motion-ready main .option-result:hover{transform:none;box-shadow:none}}
    /* 第四批：鍵盤焦點、觸控按壓與表單回饋 */
    .dcg-motion-ready :where(a,button,input,select,textarea,[role="button"],[tabindex]):focus-visible{
      outline:2px solid #e0c27b;outline-offset:3px;border-radius:4px
    }
    .dcg-motion-ready :where(input,select,textarea){
      transition:border-color .2s ease,box-shadow .2s ease,background-color .2s ease
    }
    .dcg-motion-ready :where(input,select,textarea):focus{
      border-color:#c5a45e!important;box-shadow:0 0 0 3px rgba(197,164,94,.13)
    }
    .dcg-motion-ready :where(button,.btn,.button,[role="button"]){
      -webkit-tap-highlight-color:transparent;touch-action:manipulation
    }
    @media(hover:none){
      .dcg-motion-ready :where(button,.btn,.button,[role="button"]):active{
        transform:scale(.975);filter:brightness(1.12)
      }
      .dcg-motion-ready main .card:active,.dcg-motion-ready main .panel:active{
        border-color:#c5a45e
      }
    }
    .dcg-motion-ready main :where(img,video){height:auto}
    @media(prefers-reduced-motion:reduce){
      .dcg-motion-ready :where(input,select,textarea){transition:none}
      .dcg-motion-ready :where(button,.btn,.button,[role="button"]):active{transform:none}
    }
  `;

  document.head.appendChild(style);

  // 將會員登入固定放在水平導覽列最左側，所有共用導覽頁面一致。
  document.querySelectorAll('header .navlinks').forEach(nav => {
    const loginLink = nav.querySelector('a.login, a[href$="login.html"]');
    if (loginLink && nav.firstElementChild !== loginLink) nav.insertBefore(loginLink, nav.firstElementChild);
  });

  document.body.classList.add('dcg-motion-ready');
  const motionTargets = document.querySelectorAll('main .hero, main section, main article, main .card, main .step, main .panel, main .poll, main .post, main .stat, main .newsbox, main .backup-action, main .poll-list > *, main .grid > *, main .stats > *, main .catalog-results > *, main .update, main .option, main .option-result, main .photo-preview, main .album-preview, main .backup-grid > *, main .tabs > *, main details, main > .kicker');
  if (!window.matchMedia('(prefers-reduced-motion: reduce)').matches && 'IntersectionObserver' in window) {
    const motionObserver = new IntersectionObserver(entries => {
      entries.forEach(entry => {
        if (entry.isIntersecting) {
          entry.target.classList.add('dcg-visible');
          motionObserver.unobserve(entry.target);
        }
      });
    }, { threshold: 0.12, rootMargin: '0px 0px -36px 0px' });
    motionTargets.forEach((element, index) => {
      element.classList.add('dcg-reveal');
      element.style.transitionDelay = (index % 4) * 65 + 'ms';
      motionObserver.observe(element);
    });
  }


  // 讓即時載入的收藏、投票與新聞卡片也能套用進場效果。
  if (!window.matchMedia('(prefers-reduced-motion: reduce)').matches && 'IntersectionObserver' in window) {
    const dynamicMotionObserver = new IntersectionObserver(entries => {
      entries.forEach(entry => {
        if (entry.isIntersecting) {
          entry.target.classList.add('dcg-visible');
          dynamicMotionObserver.unobserve(entry.target);
        }
      });
    }, { threshold: 0.08, rootMargin: '0px 0px -24px 0px' });
    const dynamicSelector = 'main .catalog-results > *, main .poll-list > *, main .backup-grid > *, main .update, main .option, main .option-result, main .photo-preview, main .album-preview, main .showcase-card, main .work-card';
    const observeDynamic = root => {
      if (root.nodeType !== 1) return;
      if (root.matches && root.matches(dynamicSelector) && !root.classList.contains('dcg-reveal')) {
        root.classList.add('dcg-reveal');
        dynamicMotionObserver.observe(root);
      }
      if (root.querySelectorAll) root.querySelectorAll(dynamicSelector).forEach(element => {
        if (!element.classList.contains('dcg-reveal')) {
          element.classList.add('dcg-reveal');
          dynamicMotionObserver.observe(element);
        }
      });
    };
    const contentRoot = document.querySelector('main');
    if (contentRoot) {
      const contentObserver = new MutationObserver(records => records.forEach(record => record.addedNodes.forEach(observeDynamic)));
      contentObserver.observe(contentRoot, { childList: true, subtree: true });
    }
  }

  const progress = document.createElement('div');
  progress.id = 'dcgScrollProgress';
  progress.setAttribute('aria-hidden', 'true');
  const backTop = document.createElement('button');
  backTop.id = 'dcgBackTop';
  backTop.type = 'button';
  backTop.textContent = '↑';
  backTop.setAttribute('aria-label', '回到頁面頂端');
  backTop.title = '回到頂端';
  document.body.append(progress, backTop);
  let scrollTicking = false;
  function updateScrollUI() {
    const maxScroll = document.documentElement.scrollHeight - window.innerHeight;
    const amount = maxScroll > 0 ? Math.min(1, Math.max(0, window.scrollY / maxScroll)) : 0;
    progress.style.transform = 'scaleX(' + amount + ')';
    backTop.classList.toggle('visible', window.scrollY > 420);
    document.body.classList.toggle('dcg-scrolled', window.scrollY > 12);
    scrollTicking = false;
  }
  window.addEventListener('scroll', () => {
    if (!scrollTicking) {
      scrollTicking = true;
      window.requestAnimationFrame(updateScrollUI);
    }
  }, { passive: true });
  window.addEventListener('resize', updateScrollUI, { passive: true });
  backTop.addEventListener('click', () => window.scrollTo({
    top: 0,
    behavior: window.matchMedia('(prefers-reduced-motion: reduce)').matches ? 'auto' : 'smooth'
  }));
  updateScrollUI();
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
      if (!href.startsWith('https://') && (href === 'home.html' ? current === 'home.html' : href.split('#')[0] === current)) a.setAttribute('aria-current', 'page');
      section.appendChild(a);
    });
    panel.appendChild(section);
  });
  const foot = document.createElement('div');
  foot.className = 'dcg-menu-foot';
  foot.textContent = 'DCG｜持續擴充模型車收藏、改裝與交流功能';
  panel.appendChild(foot);
  const button = document.getElementById('dcgMenuToggle') || document.createElement('button');
  button.id = 'dcgMenuToggle';
  const isHomePage = document.body.classList.contains('dcg-homepage');
  button.style.cssText = 'display:grid!important;position:'+(isHomePage?'absolute':'fixed')+'!important;z-index:10002!important;left:12px!important;top:10px!important;width:44px!important;height:42px!important;place-content:center!important;gap:5px!important;padding:9px!important;background:#171511!important;color:#e0c27b!important;border:1px solid #8d713d!important;cursor:pointer!important;';
  button.type = 'button';
  button.setAttribute('aria-label', '開啟網站目錄');
  button.setAttribute('aria-controls', 'dcgMenuPanel');
  button.setAttribute('aria-expanded', 'false');
  button.innerHTML = '<span></span><span></span><span></span>';
  document.body.append(shade, panel);
  if (isHomePage) {
    const homeNav = document.querySelector('header .nav');
    if (homeNav) { homeNav.style.position = 'relative'; homeNav.prepend(button); }
    else document.body.append(button);
  } else document.body.append(button);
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
  document.addEventListener('keydown', event => {
    if (button.getAttribute('aria-expanded') !== 'true') return;
    if (event.key === 'Escape') { setOpen(false); return; }
    if (event.key !== 'Tab') return;
    const focusable = [...panel.querySelectorAll('a[href],button:not([disabled]),[tabindex]:not([tabindex="-1"])')];
    if (!focusable.length) { event.preventDefault(); button.focus(); return; }
    const first = focusable[0], last = focusable[focusable.length - 1];
    if (event.shiftKey && (document.activeElement === first || !panel.contains(document.activeElement))) {
      event.preventDefault(); last.focus();
    } else if (!event.shiftKey && document.activeElement === last) {
      event.preventDefault(); first.focus();
    }
  });


  // DCG 年度節慶模式
  (function initDcgHolidayMode(){
    const API='https://fevdtmokwtvgqhwrnotu.supabase.co/rest/v1';
    const KEY='sb_publishable_ltZibdKK-nsxt7YO11S7gQ_FAHgFVzj';
    const headers={apikey:KEY};
    const dateNow=()=>{const d=new Date();return d.getFullYear()+'-'+String(d.getMonth()+1).padStart(2,'0')+'-'+String(d.getDate()).padStart(2,'0')};
    const style=document.createElement('style');
    style.textContent=`
      #dcgHolidayRibbon{position:relative;z-index:20;display:flex;align-items:center;justify-content:center;gap:9px;flex-wrap:wrap;padding:10px 14px;background:linear-gradient(100deg,#211a12,#332619,#211a12);border-block:1px solid #8d713d;color:#f5e7c6;text-align:center;font-size:13px;line-height:1.5}
      #dcgHolidayRibbon strong{color:#f1d18a}#dcgHolidayRibbon a{color:#f1d18a;text-decoration:underline;text-underline-offset:3px}
      body.dcg-holiday-lunar-new-year #dcgHolidayRibbon{background:linear-gradient(100deg,#681719,#9a2724,#681719);border-color:#d6b36b}
      body.dcg-holiday-lunar-new-year .hero{background-image:radial-gradient(ellipse at 50% 0%,rgba(150,35,34,.32),transparent 65%)}
      body.dcg-holiday-lunar-new-year main h1,body.dcg-holiday-lunar-new-year main h2{text-shadow:0 2px 16px rgba(174,43,35,.22)}
      body.dcg-holiday-national #dcgHolidayRibbon{background:linear-gradient(100deg,#152b47,#284a70,#152b47);border-color:#d6b36b}
      @media(prefers-reduced-motion:no-preference){#dcgHolidayRibbon{animation:dcgHolidayAppear .45s ease both}@keyframes dcgHolidayAppear{from{opacity:0;transform:translateY(-7px)}to{opacity:1;transform:none}}}
    `;
    document.head.appendChild(style);
    async function mount(){
      document.getElementById('dcgHolidayRibbon')?.remove();
      [...document.body.classList].filter(x=>x.startsWith('dcg-holiday-')).forEach(x=>document.body.classList.remove(x));
      try{
        const [evRes,stRes,jsonRes]=await Promise.all([
          fetch(API+'/dcg_holiday_calendar?select=*&is_published=eq.true&order=priority.desc,start_date.asc',{headers}),
          fetch(API+'/dcg_holiday_settings?select=*&id=eq.true',{headers}),
          fetch('./data/holiday-calendar.json',{cache:'no-store'})
        ]);
        const dbEvents=evRes.ok?await evRes.json():[];
        const settings=stRes.ok?(await stRes.json())[0]:null;
        let staticEvents=[];
        if(jsonRes.ok){const calendar=await jsonRes.json();staticEvents=Array.isArray(calendar.events)?calendar.events:[]}
        const events=[...dbEvents];
        for(const item of staticEvents){if(!events.some(x=>x.holiday_key===item.holiday_key&&Number(x.year)===Number(item.year)))events.push(item)}
        if(!events.length)return;
        const today=dateNow();
        let admin=false;
        try{const session=JSON.parse(localStorage.getItem('sb-fevdtmokwtvgqhwrnotu-auth-token')||'null');admin=session?.user?.app_metadata?.role==='admin'}catch(e){}
        if(settings?.manual_mode==='off'||settings?.auto_mode===false&&settings?.manual_mode==='auto')return;
        let event=null,preview=false;
        if(admin&&settings?.preview_holiday_id){event=dbEvents.find(x=>x.id===settings.preview_holiday_id);preview=!!event}
        if(!event&&settings?.manual_mode==='on')event=events.find(x=>x.start_date<=today&&x.end_date>=today)||events.filter(x=>x.start_date>=today).sort((a,b)=>a.start_date.localeCompare(b.start_date))[0]||events[0];
        const active=events.find(x=>x.start_date<=today&&x.end_date>=today);
        const next=events.filter(x=>x.start_date>today).sort((a,b)=>a.start_date.localeCompare(b.start_date))[0];
        const lunarPreview=active?.holiday_key==='new-year'?events.find(x=>x.holiday_key==='lunar-new-year'&&x.start_date>today):null;
        if(!event&&settings?.auto_mode!==false)event=lunarPreview||active||next;
        if(!event)return;
        const isActive=preview||settings?.manual_mode==='on'||(active&&active.id===event.id);
        const ribbon=document.createElement('div');ribbon.id='dcgHolidayRibbon';
        if(isActive){document.body.classList.add('dcg-holiday-'+(event.theme_key||'festival'));ribbon.innerHTML='<strong>🎊 '+event.title+(preview?'｜管理員預覽':'限定模式啟用中')+'</strong><span>'+(event.subtitle||'DCG 節慶活動進行中')+'</span><a href="./holiday-center.html">進入活動中心</a>'}
        else{const days=Math.max(0,Math.ceil((new Date(event.start_date+'T00:00:00+08:00')-new Date(today+'T00:00:00+08:00'))/86400000));if(days>7)return;const dt=new Date(event.start_date+'T00:00:00+08:00');ribbon.innerHTML='<strong>🔔 DCG '+event.title+'即將到來</strong><span>距離 '+(dt.getMonth()+1)+'月'+dt.getDate()+'日開始還有 '+days+' 天，提前做好過節準備！</span><a href="./holiday-center.html">查看節慶預告</a>'}
        const header=document.querySelector('header');if(header?.parentNode)header.insertAdjacentElement('afterend',ribbon);else document.body.insertBefore(ribbon,document.body.firstChild);
      }catch(e){console.warn('DCG holiday mode unavailable',e)}
    }
    if(document.readyState==='loading')document.addEventListener('DOMContentLoaded',()=>{mount();setInterval(mount,300000)},{once:true});else{mount();setInterval(mount,300000)}
  })();
})();