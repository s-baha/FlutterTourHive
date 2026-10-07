// TourHive design generator — Honey Hive theme v1
// Run: node build.js  →  generates index.html + 16 standalone screen files
const fs = require('fs');
const path = require('path');

/* ---------- icons (lucide-style stroke SVG) ---------- */
const S = (inner, fill) => `<svg viewBox="0 0 24 24" fill="${fill || 'none'}" stroke="${fill ? 'none' : 'currentColor'}" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">${inner}</svg>`;
const I = {
  search: S('<circle cx="11" cy="11" r="7"/><path d="m20 20-3.5-3.5"/>'),
  sliders: S('<path d="M4 21v-7"/><path d="M4 10V3"/><path d="M12 21v-9"/><path d="M12 8V3"/><path d="M20 21v-5"/><path d="M20 12V3"/><path d="M1 14h6"/><path d="M9 8h6"/><path d="M17 16h6"/>'),
  bell: S('<path d="M6 8a6 6 0 0 1 12 0c0 7 3 9 3 9H3s3-2 3-9"/><path d="M10.3 21a1.94 1.94 0 0 0 3.4 0"/>'),
  back: S('<path d="m15 18-6-6 6-6"/>'),
  chevR: S('<path d="m9 18 6-6-6-6"/>'),
  heart: S('<path d="M19 14c1.49-1.46 3-3.21 3-5.5A5.5 5.5 0 0 0 16.5 3c-1.76 0-3 .5-4.5 2-1.5-1.5-2.74-2-4.5-2A5.5 5.5 0 0 0 2 8.5c0 2.3 1.5 4.05 3 5.5l7 7Z"/>'),
  heartF: S('<path d="M19 14c1.49-1.46 3-3.21 3-5.5A5.5 5.5 0 0 0 16.5 3c-1.76 0-3 .5-4.5 2-1.5-1.5-2.74-2-4.5-2A5.5 5.5 0 0 0 2 8.5c0 2.3 1.5 4.05 3 5.5l7 7Z"/>', 'currentColor'),
  home: S('<path d="m3 10 9-7 9 7v10a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2Z"/><path d="M9 22V12h6v10"/>'),
  chat: S('<path d="M21 15a2 2 0 0 1-2 2H7l-4 4V5a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2z"/>'),
  user: S('<path d="M19 21v-2a4 4 0 0 0-4-4H9a4 4 0 0 0-4 4v2"/><circle cx="12" cy="7" r="4"/>'),
  plus: S('<path d="M5 12h14"/><path d="M12 5v14"/>'),
  calendar: S('<rect x="3" y="4" width="18" height="18" rx="2"/><path d="M16 2v4M8 2v4M3 10h18"/>'),
  users: S('<path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M22 21v-2a4 4 0 0 0-3-3.87"/><path d="M16 3.13a4 4 0 0 1 0 7.75"/>'),
  wallet: S('<path d="M21 12V7H5a2 2 0 0 1 0-4h14v4"/><path d="M3 5v14a2 2 0 0 0 2 2h16v-5"/><path d="M18 12a2 2 0 0 0 0 4h4v-4Z"/>'),
  route: S('<circle cx="6" cy="19" r="3"/><path d="M9 19h8.5a3.5 3.5 0 0 0 0-7h-11a3.5 3.5 0 0 1 0-7H15"/><circle cx="18" cy="5" r="3"/>'),
  starF: S('<path d="m12 2 3.09 6.26L22 9.27l-5 4.87 1.18 6.88L12 17.77l-6.18 3.25L7 14.14 2 9.27l6.91-1.01L12 2z"/>', 'currentColor'),
  star: S('<path d="m12 2 3.09 6.26L22 9.27l-5 4.87 1.18 6.88L12 17.77l-6.18 3.25L7 14.14 2 9.27l6.91-1.01L12 2z"/>'),
  send: S('<path d="m22 2-7 20-4-9-9-4Z"/><path d="M22 2 11 13"/>'),
  edit: S('<path d="M17 3a2.85 2.83 0 1 1 4 4L7.5 20.5 2 22l1.5-5.5Z"/>'),
  trash: S('<path d="M3 6h18"/><path d="M19 6v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V6"/><path d="M8 6V4a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2"/>'),
  eye: S('<path d="M2 12s3-7 10-7 10 7 10 7-3 7-10 7-10-7-10-7Z"/><circle cx="12" cy="12" r="3"/>'),
  lock: S('<rect x="3" y="11" width="18" height="11" rx="2"/><path d="M7 11V7a5 5 0 0 1 10 0v4"/>'),
  mail: S('<rect x="2" y="4" width="20" height="16" rx="2"/><path d="m22 7-10 6L2 7"/>'),
  camera: S('<path d="M20 5h-3.2l-1.3-2H8.5L7.2 5H4a2 2 0 0 0-2 2v12a2 2 0 0 0 2 2h16a2 2 0 0 0 2-2V7a2 2 0 0 0-2-2Z"/><circle cx="12" cy="12" r="3"/>'),
  check: S('<path d="M20 6 9 17l-5-5"/>'),
  x: S('<path d="M18 6 6 18"/><path d="m6 6 12 12"/>'),
  logout: S('<path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4"/><path d="m16 17 5-5-5-5"/><path d="M21 12H9"/>'),
  globe: S('<circle cx="12" cy="12" r="10"/><path d="M12 2a14.5 14.5 0 0 0 0 20 14.5 14.5 0 0 0 0-20"/><path d="M2 12h20"/>'),
  pin: S('<path d="M20 10c0 6-8 12-8 12s-8-6-8-12a8 8 0 0 1 16 0Z"/><circle cx="12" cy="10" r="3"/>'),
  clock: S('<circle cx="12" cy="12" r="10"/><path d="M12 6v6l4 2"/>'),
};
const ic = (name, size, cls) => `<span class="ic ${cls || ''}" style="width:${size}px;height:${size}px">${I[name]}</span>`;

/* ---------- CSS ---------- */
const css = `
*{margin:0;padding:0;box-sizing:border-box;-webkit-font-smoothing:antialiased}
:root{
  --honey:#F5A623;--honey-2:#FFB13D;--honey-dark:#C77E08;--honey-deep:#8F5B04;
  --honey-bg:#FFF4DE;--amber-soft:#FFE9C4;
  --bg:#FBF6ED;--card:#FFFFFF;--line:#F0E5D4;
  --text:#33261A;--text-2:#95836F;--text-3:#B8A88F;
  --green:#2F9E62;--green-bg:#E6F6ED;--green-tx:#1E7A45;
  --red:#E0524C;--red-bg:#FDEBEA;--red-tx:#C2372F;
  --r:20px;
  --shadow:0 10px 30px rgba(70,48,20,.10);
}
body{font-family:-apple-system,BlinkMacSystemFont,'SF Pro Text','Segoe UI',Roboto,sans-serif;background:#161310;color:var(--text)}
.ic{display:inline-flex;align-items:center;justify-content:center;flex:none}
.ic svg{width:100%;height:100%}

/* device */
.device{width:416px;padding:12px;background:#0E0C0A;border-radius:60px;box-shadow:0 30px 70px rgba(0,0,0,.5),inset 0 0 0 2px #2A241E;flex:none}
.phone{position:relative;width:392px;min-height:852px;background:var(--bg);border-radius:48px;overflow:hidden;display:flex;flex-direction:column}
.phone.tall{height:auto}
.island{position:absolute;top:12px;left:50%;transform:translateX(-50%);width:122px;height:34px;background:#0E0C0A;border-radius:20px;z-index:60}
.sb{height:56px;display:flex;align-items:flex-end;justify-content:space-between;padding:0 34px 10px;font-weight:700;font-size:15px;color:var(--text);flex:none;position:relative;z-index:50}
.sb .ic{gap:6px}
.sb-r{display:flex;gap:7px;align-items:center}
.content{flex:1;display:flex;flex-direction:column;gap:14px;padding:2px 22px 24px}
.hi{height:24px;width:134px;margin:0 auto 10px;border-radius:20px;background:#0E0C0A}

/* bottom nav */
.bnav{flex:none;background:rgba(255,255,255,.92);backdrop-filter:blur(10px);border-top:1px solid var(--line);padding:10px 18px 26px;display:flex;justify-content:space-between;align-items:center}
.tab{display:flex;flex-direction:column;align-items:center;gap:4px;font-size:10px;font-weight:600;color:var(--text-3);width:64px}
.tab.on{color:var(--honey-dark)}
.tab .ic{width:24px;height:24px}
.fab{width:54px;height:54px;border-radius:18px;background:linear-gradient(135deg,var(--honey-2),var(--honey));display:flex;align-items:center;justify-content:center;color:#fff;box-shadow:0 8px 20px rgba(245,166,35,.45);margin-top:-26px}

/* appbar */
.appbar{display:flex;align-items:center;gap:12px;flex:none}
.appbar h2{font-size:22px;font-weight:800;letter-spacing:-.3px;flex:1}
.icobtn{width:40px;height:40px;border-radius:14px;background:var(--card);border:1px solid var(--line);display:flex;align-items:center;justify-content:center;color:var(--text)}
.icobtn .ic{width:20px;height:20px}
.icobtn.act{background:var(--text);color:#FFD98A;border-color:var(--text)}

/* buttons */
.btn{height:54px;border-radius:17px;display:flex;align-items:center;justify-content:center;gap:9px;font-size:16px;font-weight:700;flex:none}
.btn.pri{background:linear-gradient(135deg,var(--honey-2),var(--honey));color:#fff;box-shadow:0 10px 24px rgba(245,166,35,.35)}
.btn.dark{background:var(--text);color:#FFE9C4}
.btn.ghost{background:var(--card);border:1.5px solid var(--line);color:var(--text)}
.btn.gr{background:var(--green);color:#fff}
.btn.rd{background:var(--red-bg);color:var(--red-tx)}
.btn.sm{height:40px;padding:0 16px;font-size:13.5px;border-radius:12px}
.tbtn{background:none;border:none;font-size:14px;font-weight:700;color:var(--honey-dark)}

/* inputs */
.field{background:var(--card);border:1.5px solid var(--line);border-radius:16px;padding:12px 16px;display:flex;gap:12px;align-items:center}
.field .ic{width:20px;height:20px;color:var(--text-3)}
.field .fx{flex:1}
.field label{display:block;font-size:11.5px;font-weight:700;color:var(--text-3);text-transform:uppercase;letter-spacing:.6px;margin-bottom:3px}
.field .val{font-size:15.5px;font-weight:600;color:var(--text)}
.field .ph{font-size:15.5px;font-weight:500;color:var(--text-3)}
.field.focus{border-color:var(--honey);box-shadow:0 0 0 3px rgba(245,166,35,.15)}
.field.focus label{color:var(--honey-dark)}

/* chips / tabs */
.chips{display:flex;gap:8px;overflow:hidden;flex:none}
.chip{height:36px;padding:0 15px;border-radius:12px;background:var(--card);border:1.5px solid var(--line);display:flex;align-items:center;font-size:13px;font-weight:700;color:var(--text-2);white-space:nowrap}
.chip.on{background:var(--text);border-color:var(--text);color:#FFD98A}
.tabs{display:flex;gap:6px;background:#F1E8D8;border-radius:14px;padding:4px;flex:none}
.tabb{flex:1;height:36px;border-radius:11px;display:flex;align-items:center;justify-content:center;font-size:12.5px;font-weight:700;color:var(--text-2)}
.tabb.on{background:var(--card);color:var(--text);box-shadow:0 2px 8px rgba(70,48,20,.08)}

/* badges */
.badge{min-width:18px;height:18px;border-radius:9px;background:var(--red);color:#fff;font-size:11px;font-weight:800;display:flex;align-items:center;justify-content:center;padding:0 5px}
.pill{height:26px;padding:0 10px;border-radius:9px;font-size:11.5px;font-weight:800;display:inline-flex;align-items:center;gap:5px;white-space:nowrap}
.pill.gr{background:var(--green-bg);color:var(--green-tx)}
.pill.am{background:var(--honey-bg);color:var(--honey-deep)}
.pill.rd{background:var(--red-bg);color:var(--red-tx)}
.pill.gy{background:#F0EBE2;color:var(--text-2)}

/* cards */
.card{background:var(--card);border:1px solid var(--line);border-radius:var(--r);box-shadow:var(--shadow)}
.photo{border-radius:16px;display:flex;align-items:center;justify-content:center;position:relative;overflow:hidden}
.photo .em{font-size:52px;filter:drop-shadow(0 6px 10px rgba(0,0,0,.25))}
.photo .heart-b{position:absolute;top:10px;right:10px;width:34px;height:34px;border-radius:12px;background:rgba(20,14,8,.35);backdrop-filter:blur(6px);display:flex;align-items:center;justify-content:center;color:#fff}
.photo .heart-b .ic{width:17px;height:17px}
.photo .dur{position:absolute;left:10px;bottom:10px;height:26px;padding:0 10px;border-radius:9px;background:rgba(20,14,8,.4);backdrop-filter:blur(6px);color:#fff;font-size:11.5px;font-weight:700;display:flex;align-items:center;gap:5px}
.photo .dur .ic{width:13px;height:13px}

/* avatar */
.av{border-radius:50%;display:flex;align-items:center;justify-content:center;font-weight:800;flex:none;background:var(--amber-soft);color:var(--honey-deep)}
.av.s{width:40px;height:40px;font-size:14px}
.av.m{width:48px;height:48px;font-size:16px}
.av.l{width:84px;height:84px;font-size:28px;border:3px solid #fff;box-shadow:0 8px 20px rgba(70,48,20,.18)}

/* rows */
.row{display:flex;align-items:center;gap:12px}
.grow{flex:1;min-width:0}
h3.t{font-size:16.5px;font-weight:800;letter-spacing:-.2px}
.sub{font-size:12.5px;color:var(--text-2);font-weight:500}
.sect{display:flex;align-items:center;justify-content:space-between;flex:none}
.sect h3{font-size:17px;font-weight:800;letter-spacing:-.2px}
.sect a{font-size:13px;font-weight:700;color:var(--honey-dark);text-decoration:none}

/* timeline */
.tline{position:relative;padding-left:24px;display:flex;flex-direction:column;gap:0}
.tline:before{content:'';position:absolute;left:7px;top:10px;bottom:10px;width:2px;background:var(--amber-soft);border-radius:2px}
.tstop{position:relative;padding:9px 0}
.tstop .dot{position:absolute;left:-24px;top:13px;width:16px;height:16px;border-radius:50%;background:#fff;border:4px solid var(--honey)}
.tstop:first-child .dot{border-color:var(--honey-dark)}
.tstop .dur{font-size:11px;font-weight:700;color:var(--text-3);margin-top:1px}

/* stats */
.stats3{display:flex;gap:10px;flex:none}
.stat{flex:1;background:var(--card);border:1px solid var(--line);border-radius:16px;padding:12px 10px;display:flex;flex-direction:column;align-items:center;gap:5px}
.stat .ic{width:19px;height:19px;color:var(--honey-dark)}
.stat b{font-size:14.5px;font-weight:800}
.stat span{font-size:10.5px;font-weight:600;color:var(--text-2)}

/* chat */
.msg{max-width:75%;padding:11px 15px;border-radius:20px;font-size:14.5px;line-height:1.45;font-weight:500}
.msg.in{background:var(--card);border:1px solid var(--line);border-bottom-left-radius:7px;align-self:flex-start}
.msg.out{background:linear-gradient(135deg,var(--honey-2),var(--honey));color:#fff;border-bottom-right-radius:7px;align-self:flex-end}
.day{align-self:center;font-size:11px;font-weight:700;color:var(--text-3);background:#F1E8D8;padding:5px 12px;border-radius:10px}

/* gallery */
.wrap{max-width:1760px;margin:0 auto;padding:48px 40px}
.gtitle{font-family:inherit;color:#FFF4DE;font-size:30px;font-weight:800;letter-spacing:-.5px}
.gsub{color:#9C8A75;font-size:14.5px;margin-top:8px;line-height:1.6}
.tokens{display:flex;gap:12px;flex-wrap:wrap;margin:28px 0 8px}
.tok{display:flex;align-items:center;gap:10px;background:#221D18;border:1px solid #342C22;border-radius:14px;padding:10px 16px;color:#D9CBB4;font-size:13px;font-weight:600}
.tok i{width:22px;height:22px;border-radius:8px;display:block}
.grid{display:flex;flex-wrap:wrap;gap:44px 36px;margin-top:36px}
.item{display:flex;flex-direction:column;gap:14px}
.cap{color:#C9B99F;font-size:14px;font-weight:700;text-align:center}
.cap span{color:#7A6B56;font-weight:600}
.center{min-height:100vh;display:flex;align-items:center;justify-content:center;padding:40px 0}
`;

/* ---------- shared parts ---------- */
const sb = () => `<div class="sb"><span>9:41</span><span class="sb-r">
<svg width="18" height="12" viewBox="0 0 18 12" fill="currentColor"><rect x="0" y="7" width="3" height="5" rx="1"/><rect x="5" y="5" width="3" height="7" rx="1"/><rect x="10" y="2.5" width="3" height="9.5" rx="1"/><rect x="15" y="0" width="3" height="12" rx="1"/></svg>
<svg width="16" height="12" viewBox="0 0 16 12" fill="currentColor"><path d="M8 10.8 6 8.6a3 3 0 0 1 4 0l-2 2.2ZM8 6.2a6 6 0 0 0-4.3 1.8L2.2 6.5a8 8 0 0 1 11.6 0l-1.5 1.5A6 6 0 0 0 8 6.2ZM8 2a10 10 0 0 0-7.2 3L0 3.7a12 12 0 0 1 16 0l-.8 1.3A10 10 0 0 0 8 2Z"/></svg>
<svg width="25" height="12" viewBox="0 0 25 12"><rect x="0.5" y="0.5" width="21" height="11" rx="3.5" fill="none" stroke="currentColor" opacity=".4"/><rect x="2" y="2" width="15" height="8" rx="2" fill="currentColor"/><path d="M23 4v4a2.2 2.2 0 0 0 0-4Z" fill="currentColor" opacity=".4"/></svg>
</span></div>`;

const phone = (inner, { tab = null, tall = false, cta = null } = {}) => {
  const tabs = [
    { id: 'home', i: 'home', l: 'Главная' },
    { id: 'fav', i: 'heart', l: 'Избранное' },
    { id: 'fab', fab: true },
    { id: 'chat', i: 'chat', l: 'Чаты' },
    { id: 'prof', i: 'user', l: 'Профиль' },
  ];
  const bnav = tab ? `<div class="bnav">${tabs.map(t => t.fab
    ? `<div class="fab">${ic('plus', 24)}</div>`
    : `<div class="tab ${t.id === tab ? 'on' : ''}">${ic(t.i, 24)}<span>${t.l}</span></div>`).join('')}</div>` : '';
  const ctaBar = cta ? `<div style="padding:14px 22px 30px;background:linear-gradient(to top,var(--bg) 55%,rgba(251,246,237,0));margin-top:-24px;position:relative">${cta}</div>` : '';
  return `<div class="device"><div class="phone ${tall ? 'tall' : ''}"><div class="island"></div>${sb()}<div class="content">${inner}</div>${ctaBar}${bnav}</div></div>`;
};

const appbar = (title, right = '') => `<div class="appbar"><div class="icobtn">${ic('back', 20)}</div><h2>${title}</h2>${right}</div>`;

const stars = n => `<span style="display:inline-flex;gap:1.5px;color:var(--honey)">${[1,2,3,4,5].map(i => ic(i <= n ? 'starF' : 'star', 13)).join('')}</span>`;

const tourCard = d => `<div class="card" style="padding:12px">
<div class="photo" style="height:148px;background:${d.bg}">
<span class="em">${d.em}</span>
<div class="heart-b">${ic(d.fav ? 'heartF' : 'heart', 17)}</div>
<div class="dur">${ic('clock', 13)}${d.dur}</div>
</div>
<div style="padding:12px 6px 4px">
<div class="row" style="justify-content:space-between;margin-bottom:5px">
<h3 class="t">${d.title}</h3>
<div class="row" style="gap:4px">${ic('starF', 14)}<b style="font-size:13.5px">${d.rate}</b><span class="sub">(${d.reviews})</span></div>
</div>
<div class="sub" style="margin-bottom:9px">${ic('pin', 13)}&nbsp; ${d.loc}</div>
<div class="row" style="justify-content:space-between">
<div class="row" style="gap:6px">${ic('calendar', 15)}<span style="font-size:13px;font-weight:600">${d.dates}</span></div>
<b style="font-size:15px">${d.price}</b>
</div>
<div class="row" style="justify-content:space-between;margin-top:10px">
<div style="height:6px;flex:1;border-radius:3px;background:#F1E8D8;margin-right:12px;overflow:hidden"><div style="width:${d.fill}%;height:100%;background:linear-gradient(90deg,var(--honey-2),var(--honey))"></div></div>
<span style="font-size:11.5px;font-weight:700;color:var(--text-2)">${d.seats}</span>
</div>
</div></div>`;

const reqCard = (name, initials, txt, sub, mode) => `<div class="card" style="padding:14px">
<div class="row"><div class="av s">${initials}</div>
<div class="grow"><h3 class="t" style="font-size:15px">${name}</h3><div class="sub">${sub}</div></div></div>
${mode === 'v' ? `<div class="sub" style="margin:10px 2px">${txt}</div>` : ''}
${mode === 'v' ? `<div class="row" style="gap:10px"><div class="btn sm gr grow">${ic('check', 16)}Принять</div><div class="btn sm rd grow">${ic('x', 16)}Отклонить</div></div>`
: mode === 'ok' ? `<div class="row" style="justify-content:space-between;margin-top:6px"><span class="pill gr">${ic('check', 13)}Принято</span><span class="pill gy">${sub}</span></div>`
: `<div class="row" style="justify-content:space-between;margin-top:6px"><span class="pill rd">${ic('x', 13)}Отклонено</span><span class="pill gy">${sub}</span></div>`}
</div>`;

/* ---------- screens ---------- */
const SC = [];

/* 01 login */
SC.push({ id: '01-login', name: 'Вход', html: `
<div style="display:flex;flex-direction:column;gap:16px;padding-top:26px">
<div style="text-align:center;margin:26px 0 8px">
<div style="width:88px;height:88px;margin:0 auto 18px;border-radius:28px;background:linear-gradient(135deg,var(--honey-2),var(--honey));display:flex;align-items:center;justify-content:center;font-size:42px;box-shadow:0 16px 36px rgba(245,166,35,.4)">🐝</div>
<div style="font-size:28px;font-weight:800;letter-spacing:-.5px">TourHive</div>
<div class="sub" style="margin-top:6px">Найди своё приключение</div>
</div>
<div class="field focus">${ic('mail')}<div class="fx"><label>Email</label><div class="val">bagdaulet@gmail.com</div></div></div>
<div class="field">${ic('lock')}<div class="fx"><label>Пароль</label><div class="val">••••••••••</div></div>${ic('eye')}</div>
<div style="display:flex;justify-content:flex-end"><button class="tbtn">Забыли пароль?</button></div>
<div class="btn pri">Войти</div>
<div class="row" style="gap:14px;align-items:center"><div style="flex:1;height:1px;background:var(--line)"></div><span class="sub" style="font-weight:700">или</span><div style="flex:1;height:1px;background:var(--line)"></div></div>
<div class="btn ghost">Создать аккаунт</div>
</div>` });

/* 02 register */
SC.push({ id: '02-register', name: 'Регистрация', html: `
<div style="display:flex;flex-direction:column;gap:14px;padding-top:18px">
<div style="margin-bottom:6px"><div style="font-size:26px;font-weight:800;letter-spacing:-.5px">Создать аккаунт</div><div class="sub" style="margin-top:5px">Пара шагов — и в путь 🌏</div></div>
<div class="row" style="gap:12px">
<div class="field grow">${ic('user')}<div class="fx"><label>Имя</label><div class="val">Багдаулет</div></div></div>
<div class="field grow">${ic('user')}<div class="fx"><label>Фамилия</label><div class="ph">Турсынбек</div></div></div>
</div>
<div class="field">${ic('mail')}<div class="fx"><label>Email</label><div class="ph">you@email.com</div></div></div>
<div class="field">${ic('lock')}<div class="fx"><label>Пароль</label><div class="ph">Минимум 8 символов</div></div>${ic('eye')}</div>
<div class="row" style="gap:9px;align-items:center;padding:2px 4px">
<span style="width:34px;height:6px;border-radius:3px;background:linear-gradient(90deg,var(--red),var(--honey))"></span>
<span style="width:18px;height:6px;border-radius:3px;background:#F1E8D8"></span>
<span style="width:18px;height:6px;border-radius:3px;background:#F1E8D8"></span>
<span class="sub" style="font-size:11.5px;margin-left:4px">Надёжность пароля</span>
</div>
<div class="btn pri" style="margin-top:8px">Зарегистрироваться</div>
<div style="text-align:center;margin-top:6px" class="sub">Уже есть аккаунт? <a class="tbtn" style="font-size:14px">Войти</a></div>
</div>` });

/* 03 home */
SC.push({ id: '03-home', name: 'Главная · Лента туров', tab: 'home', html: `
<div class="row" style="gap:12px">
<div class="grow"><div style="font-size:21px;font-weight:800;letter-spacing:-.3px">Привет, Багдаулет 👋</div><div class="sub">Куда отправимся?</div></div>
<div class="av s" style="background:#FFE3B3">🐝</div>
<div class="icobtn" style="position:relative">${ic('bell')}<span class="badge" style="position:absolute;top:-4px;right:-4px">3</span></div>
</div>
<div class="row" style="gap:10px">
<div class="field grow" style="border-radius:16px">${ic('search')}<div class="fx"><div class="ph">Поиск: страна, город, тур…</div></div></div>
<div class="icobtn act" style="width:50px;height:50px;border-radius:16px">${ic('sliders')}</div>
</div>
<div class="chips">
<span class="chip on">Все</span><span class="chip">🏔 Горы</span><span class="chip">🌊 Море</span><span class="chip">🕌 Города</span><span class="chip">🧭 Экстрим</span>
</div>
<div class="sect"><h3>Популярные туры</h3><a>Смотреть все</a></div>
${tourCard({ em: '🏔️', bg: 'linear-gradient(135deg,#7BA05B,#4F7A5A 55%,#3B5E49)', title: 'Треккинг к озеру Кольсай', loc: 'Алматинская область', dates: '12–14 июн', dur: '3 дня', price: '45 000 ₸', rate: '4.9', reviews: 24, seats: '3 из 8 мест', fill: 38, fav: true })}
${tourCard({ em: '🏜️', bg: 'linear-gradient(135deg,#E8A15C,#C86B3B 55%,#9C4E28)', title: 'Каньон Чарын + Лунное поле', loc: 'Чарынский каньон', dates: '20–21 июн', dur: '2 дня', price: '28 000 ₸', rate: '4.7', reviews: 18, seats: '6 из 12 мест', fill: 50 })}
` });

/* 04 tour detail */
SC.push({ id: '04-tour', name: 'Карточка тура (развёрнутая)', tall: true, html: `
<div class="photo" style="height:230px;background:linear-gradient(135deg,#7BA05B,#4F7A5A 55%,#3B5E49);border-radius:24px;flex:none">
<span class="em" style="font-size:76px">🏔️</span>
<div class="icobtn" style="position:absolute;top:12px;left:12px;border:none">${ic('back')}</div>
<div class="heart-b" style="top:12px;right:12px">${ic('heartF')}</div>
<div class="dur">${ic('clock', 13)}3 дня · 2 ночи</div>
</div>
<div><div style="font-size:23px;font-weight:800;letter-spacing:-.4px">Треккинг к озеру Кольсай</div>
<div class="row" style="gap:8px;margin-top:7px">
<span class="sub">${ic('pin', 14)}&nbsp;Алматинская область</span>
<span class="sub">·</span>
<span class="row" style="gap:4px">${stars(5)}<span class="sub" style="font-weight:700">4.9 (24)</span></span>
</div></div>
<div class="card" style="padding:13px">
<div class="row"><div class="av s" style="background:#E9F0E4;color:#3E6B3A">АП</div>
<div class="grow"><h3 class="t" style="font-size:15px">Александр Петров</h3><div class="sub">Гид · 12 туров · ⭐ 4.8</div></div>
<div class="btn sm ghost">Подписаться</div></div>
</div>
<div class="stats3">
<div class="stat">${ic('calendar')}<b>12–14 июня</b><span>даты</span></div>
<div class="stat">${ic('wallet')}<b>45 000 ₸</b><span>за человека</span></div>
<div class="stat">${ic('users')}<b>5 / 8</b><span>мест занято</span></div>
</div>
<div class="sect"><h3>Маршрут</h3><a>На карте</a></div>
<div class="card" style="padding:16px 18px">
<div class="tline">
<div class="tstop"><span class="dot"></span><h3 class="t" style="font-size:14.5px">Алматы</h3><div class="dur">Сбор в 07:00 · ТЦ «Мега»</div></div>
<div class="tstop"><span class="dot"></span><h3 class="t" style="font-size:14.5px">Ущелье Сатты</h3><div class="dur">Трансфер 4 ч · обед</div></div>
<div class="tstop"><span class="dot"></span><h3 class="t" style="font-size:14.5px">Озеро Кольсай-1</h3><div class="dur">Треккинг 9 км · ночёвка в юрте</div></div>
<div class="tstop"><span class="dot"></span><h3 class="t" style="font-size:14.5px">Озеро Кайынды</h3><div class="dur">Возвращение в Алматы к 20:00</div></div>
</div></div>
<div class="sect"><h3>Что включено</h3></div>
<div class="row" style="gap:8px;flex-wrap:wrap">
<span class="pill gr">${ic('check', 13)}Трансфер</span><span class="pill gr">${ic('check', 13)}Питание</span>
<span class="pill gr">${ic('check', 13)}Гид</span><span class="pill gr">${ic('check', 13)}Снаряжение</span>
<span class="pill rd">${ic('x', 13)}Страховка</span>
</div>
<div class="sect"><h3>Отзывы <span class="sub" style="font-weight:700">24</span></h3><a>Все отзывы</a></div>
<div class="card" style="padding:14px"><div class="row"><div class="av s">АЙ</div><div class="grow"><div class="row" style="justify-content:space-between"><h3 class="t" style="font-size:14.5px">Айгерим</h3><span class="sub" style="font-size:11px">май 2026</span></div>${stars(5)}</div></div>
<div class="sub" style="margin-top:9px;line-height:1.55">Лучшие выходные за год! Александр знает про горы всё — от погоды до цветов на склонах. Юрта тёплая, еда вкусная 🔥</div></div>
`, cta: `<div class="row" style="gap:14px"><div class="grow"><div class="sub" style="font-size:11px;font-weight:800;letter-spacing:.5px">СТОИМОСТЬ</div><div style="font-size:20px;font-weight:800">45 000 ₸</div></div><div class="btn pri" style="flex:1">Присоединиться</div></div>` });

/* 05 notifications */
SC.push({ id: '05-notifications', name: 'Уведомления', html: `
${appbar('Уведомления', '<div class="icobtn">' + ic('check') + '</div>')}
<div class="sub" style="font-weight:800;font-size:12px;letter-spacing:.8px;padding-top:4px">ЗАЯВКИ НА ТУР · 2</div>
<div class="card" style="padding:14px">
<div class="row"><div class="av s">АЙ</div><div class="grow"><h3 class="t" style="font-size:15px">Айгерим Смагулова</h3><div class="sub">Хочет в «Треккинг к озеру Кольсай» · 5 мин назад</div></div></div>
<div class="row" style="gap:10px;margin-top:11px"><div class="btn sm gr grow">${ic('check', 16)}Принять</div><div class="btn sm rd grow">${ic('x', 16)}Отклонить</div></div>
</div>
<div class="card" style="padding:14px">
<div class="row"><div class="av s">ТМ</div><div class="grow"><h3 class="t" style="font-size:15px">Тимур Ахметов</h3><div class="sub">Хочет в «Каньон Чарын + Лунное поле» · 1 ч назад</div></div></div>
<div class="row" style="gap:10px;margin-top:11px"><div class="btn sm gr grow">${ic('check', 16)}Принять</div><div class="btn sm rd grow">${ic('x', 16)}Отклонить</div></div>
</div>
<div class="sub" style="font-weight:800;font-size:12px;letter-spacing:.8px;padding-top:6px">ЗАЯВКИ В ДРУЗЬЯ · 1</div>
<div class="card" style="padding:14px">
<div class="row"><div class="av s">ДК</div><div class="grow"><h3 class="t" style="font-size:15px">Дана Ким</h3><div class="sub">Хочет добавить вас в друзья · вчера</div></div></div>
<div class="row" style="gap:10px;margin-top:11px"><div class="btn sm gr grow">${ic('check', 16)}Принять</div><div class="btn sm rd grow">${ic('x', 16)}Отклонить</div></div>
</div>
<div class="sub" style="text-align:center;padding-top:6px">Раньше · всё прочитано</div>` });

/* 06 profile */
SC.push({ id: '06-profile', name: 'Профиль', tab: 'prof', html: `
<div style="text-align:center;padding-top:14px">
<div class="av l" style="margin:0 auto;background:linear-gradient(135deg,var(--honey-2),var(--honey));color:#fff">🐝</div>
<div style="font-size:20px;font-weight:800;margin-top:12px">Багдаулет Турсынбек</div>
<div class="sub" style="margin-top:3px">bagdaulet@gmail.com</div>
</div>
<div class="tabs" style="margin-top:6px"><div class="tabb">Турист</div><div class="tabb on">Организатор</div></div>
<div class="card" style="padding:16px;display:flex">
<div style="flex:1;text-align:center"><div style="font-size:19px;font-weight:800">18</div><div class="sub" style="font-size:11px">друзей</div></div>
<div style="width:1px;background:var(--line)"></div>
<div style="flex:1;text-align:center"><div style="font-size:19px;font-weight:800">7</div><div class="sub" style="font-size:11px">туров</div></div>
<div style="width:1px;background:var(--line)"></div>
<div style="flex:1;text-align:center"><div style="font-size:19px;font-weight:800">4.8</div><div class="sub" style="font-size:11px">рейтинг</div></div>
</div>
<div class="btn pri" style="height:48px">${ic('plus', 20)}Добавить тур</div>
${[['route', 'Мои туры', '7 активных · 2 с заявками', ''], ['users', 'Участники', '34 туриста', ''], ['heart', 'Избранное', '6 туров', ''], ['user', 'Редактировать профиль', '', ''], ['globe', 'Язык интерфейса', 'Русский', 'chevR']]
.map(([i, t, s, r]) => `<div class="card" style="padding:15px 16px"><div class="row"><span class="ic" style="width:21px;height:21px;color:var(--honey-dark)">${I[i]}</span><h3 class="t" style="font-size:15px;flex:1">${t}</h3>${s ? `<span class="sub" style="font-size:12px">${s}</span>` : ''}${r ? ic(r, 18) : ''}</div></div>`).join('')}
<div class="card" style="padding:15px 16px"><div class="row"><span class="ic" style="width:21px;height:21px;color:var(--red)">${I.logout}</span><h3 class="t" style="font-size:15px;flex:1;color:var(--red-tx)">Выйти</h3></div></div>` });

/* 07 edit profile */
SC.push({ id: '07-edit-profile', name: 'Редактирование профиля', tall: true, html: `
${appbar('Профиль', '<div class="tbtn" style="padding:0 6px">Сохранить</div>')}
<div style="text-align:center;padding:8px 0 2px;position:relative">
<div class="av l" style="margin:0 auto;background:linear-gradient(135deg,var(--honey-2),var(--honey));color:#fff">🐝</div>
<div class="row" style="justify-content:center;gap:7px;margin-top:10px"><span style="color:var(--honey-dark)">${ic('camera', 16)}</span><span style="font-size:13.5px;font-weight:700;color:var(--honey-dark)">Изменить фото</span></div>
</div>
<div class="row" style="gap:12px">
<div class="field grow">${ic('user')}<div class="fx"><label>Имя</label><div class="val">Багдаулет</div></div></div>
<div class="field grow">${ic('user')}<div class="fx"><label>Фамилия</label><div class="val">Турсынбек</div></div></div>
</div>
<div class="field">${ic('calendar')}<div class="fx"><label>Дата рождения</label><div class="val">15.03.2001</div></div>${ic('chevR')}</div>
<div class="field">${ic('globe')}<div class="fx"><label>Страна</label><div class="val">Казахстан</div></div>${ic('chevR')}</div>
<div class="field">${ic('user')}<div class="fx"><label>Пол</label><div class="val">Мужской</div></div>${ic('chevR')}</div>
<div class="field">${ic('chat')}<div class="fx"><label>Контакты</label><div class="val">@bagdaulet · +7 707 …</div></div></div>
<div class="field">${ic('globe')}<div class="fx"><label>О себе</label><div class="val" style="font-weight:500;font-size:14px;line-height:1.5">Организую горные туры по Заилийскому Алатау уже 4 года. Проводник и инструктор.</div></div></div>
<div class="sub" style="font-weight:800;font-size:12px;letter-spacing:.8px;padding-top:4px">ЯЗЫКИ · для организатора</div>
<div class="row" style="gap:8px;flex-wrap:wrap">
<span class="pill am">Русский ${ic('x', 12)}</span><span class="pill am">Қазақша ${ic('x', 12)}</span><span class="pill am">English ${ic('x', 12)}</span>
<span class="pill gy">${ic('plus', 12)}Добавить</span>
</div>
`, cta: `<div class="btn pri">Сохранить изменения</div>` });

/* 08 my tours tourist */
SC.push({ id: '08-my-tours', name: 'Мои туры · Турист', html: `
${appbar('Мои туры')}
<div class="tabs"><div class="tabb on">Все</div><div class="tabb">Будущие</div><div class="tabb">Текущие</div><div class="tabb">Прошлые</div></div>
<div class="card" style="padding:12px">
<div class="photo" style="height:110px;background:linear-gradient(135deg,#7BA05B,#4F7A5A 60%,#3B5E49)"><span class="em" style="font-size:40px">🏔️</span><div class="heart-b">${ic('heart')}</div></div>
<div style="padding:11px 6px 2px">
<div class="row" style="justify-content:space-between"><h3 class="t">Треккинг к озеру Кольсай</h3><span class="pill gr">${ic('check', 12)}Подтверждён</span></div>
<div class="sub" style="margin:6px 0 8px">${ic('calendar', 13)} 12–14 июня · ${ic('wallet', 13)} 45 000 ₸</div>
<div class="row" style="gap:8px"><div class="btn sm ghost" style="flex:1">${ic('chat', 15)}Чат с гидом</div><div class="btn sm ghost" style="flex:1;color:var(--red-tx)">${ic('x', 15)}Покинуть тур</div></div>
</div></div>
<div class="card" style="padding:12px">
<div class="photo" style="height:110px;background:linear-gradient(135deg,#E8A15C,#C86B3B 60%,#9C4E28)"><span class="em" style="font-size:40px">🏜️</span><div class="heart-b">${ic('heart')}</div></div>
<div style="padding:11px 6px 2px">
<div class="row" style="justify-content:space-between"><h3 class="t">Каньон Чарын</h3><span class="pill am">${ic('clock', 12)}Ожидает</span></div>
<div class="sub" style="margin:6px 0 8px">${ic('calendar', 13)} 20–21 июня · ${ic('wallet', 13)} 28 000 ₸</div>
<div class="row" style="gap:8px"><div class="btn sm ghost" style="flex:1;color:var(--red-tx)">${ic('x', 15)}Отменить заявку</div></div>
</div></div>
<div class="card" style="padding:12px">
<div class="photo" style="height:110px;background:linear-gradient(135deg,#6FA8C9,#4C7FA3 60%,#38617E);filter:saturate(.55);opacity:.75"><span class="em" style="font-size:40px">⛵</span></div>
<div style="padding:11px 6px 2px">
<div class="row" style="justify-content:space-between"><h3 class="t" style="color:var(--text-2)">Поездка на Балхаш</h3><span class="pill gy">Завершён</span></div>
<div class="sub" style="margin:6px 0 8px">${ic('calendar', 13)} 3–4 мая · ${ic('starF', 13)} Оставить отзыв</div>
</div></div>` });

/* 09 my tours organizer */
SC.push({ id: '09-my-tours-org', name: 'Мои туры · Организатор', html: `
${appbar('Мои туры', '<div class="icobtn act">' + ic('plus') + '</div>')}
<div class="tabs"><div class="tabb on">Активные</div><div class="tabb">Черновики</div><div class="tabb">Завершённые</div></div>
<div class="card" style="padding:13px">
<div class="row" style="margin-bottom:10px"><div class="photo" style="width:74px;height:74px;border-radius:14px;background:linear-gradient(135deg,#7BA05B,#3B5E49)"><span class="em" style="font-size:30px">🏔️</span></div>
<div class="grow"><div class="row" style="justify-content:space-between"><h3 class="t" style="font-size:15px">Треккинг к озеру Кольсай</h3><span class="pill am" style="margin-left:6px">2 заявки</span></div>
<div class="sub" style="margin:4px 0 7px">12–14 июня · 45 000 ₸</div>
<div class="row" style="gap:7px;align-items:center">
<div style="height:6px;width:90px;border-radius:3px;background:#F1E8D8;overflow:hidden"><div style="width:62%;height:100%;background:linear-gradient(90deg,var(--honey-2),var(--honey))"></div></div>
<span class="sub" style="font-size:11.5px;font-weight:700">5/8 участников</span></div></div></div>
<div class="row" style="gap:8px"><div class="btn sm ghost" style="flex:1">${ic('users', 15)}Участники</div><div class="btn sm ghost" style="flex:1">${ic('edit', 15)}Изменить</div><div class="btn sm rd">${ic('trash', 15)}</div></div>
</div>
<div class="card" style="padding:13px">
<div class="row" style="margin-bottom:10px"><div class="photo" style="width:74px;height:74px;border-radius:14px;background:linear-gradient(135deg,#E8A15C,#9C4E28)"><span class="em" style="font-size:30px">🏜️</span></div>
<div class="grow"><div class="row" style="justify-content:space-between"><h3 class="t" style="font-size:15px">Каньон Чарын</h3><span class="pill gr" style="margin-left:6px">Полная</span></div>
<div class="sub" style="margin:4px 0 7px">20–21 июня · 28 000 ₸</div>
<div class="row" style="gap:7px;align-items:center">
<div style="height:6px;width:90px;border-radius:3px;background:#F1E8D8;overflow:hidden"><div style="width:100%;height:100%;background:var(--green)"></div></div>
<span class="sub" style="font-size:11.5px;font-weight:700">12/12 участников</span></div></div></div>
<div class="row" style="gap:8px"><div class="btn sm ghost" style="flex:1">${ic('users', 15)}Участники</div><div class="btn sm rd">${ic('trash', 15)}</div></div>
</div>
<div class="sub" style="text-align:center">Завершённые туры →</div>` });

/* 10 tour requests */
SC.push({ id: '10-requests', name: 'Заявки на туры', html: `
${appbar('Заявки')}
<div class="tabs"><div class="tabb on">Новые · 2</div><div class="tabb">Принятые</div><div class="tabb">Отклонённые</div></div>
<div class="card" style="padding:14px">
<div class="row"><div class="av s">АЙ</div><div class="grow">
<div class="row" style="justify-content:space-between"><h3 class="t" style="font-size:15px">Айгерим Смагулова</h3><span class="sub" style="font-size:11px">5 мин назад</span></div>
<div class="sub">«Треккинг к озеру Кольсай»</div></div></div>
<div class="row" style="margin:11px 0 9px;gap:10px;align-items:center">
<div style="height:6px;flex:1;border-radius:3px;background:#F1E8D8;overflow:hidden"><div style="width:62%;height:100%;background:linear-gradient(90deg,var(--honey-2),var(--honey))"></div></div>
<span class="sub" style="font-size:11.5px;font-weight:700;white-space:nowrap">5/8 · осталось 3 места</span></div>
<div class="row" style="gap:10px"><div class="btn sm gr grow">${ic('check', 16)}Принять</div><div class="btn sm rd grow">${ic('x', 16)}Отклонить</div></div>
</div>
<div class="card" style="padding:14px">
<div class="row"><div class="av s">ТМ</div><div class="grow">
<div class="row" style="justify-content:space-between"><h3 class="t" style="font-size:15px">Тимур Ахметов +1</h3><span class="sub" style="font-size:11px">1 ч назад</span></div>
<div class="sub">«Треккинг к озеру Кольсай» · 2 человека</div></div></div>
<div class="sub" style="margin:11px 0 9px;font-weight:700;color:var(--red-tx);font-size:12px">⚠ Принять нельзя: в группе останется 1 место из 2</div>
<div class="row" style="gap:10px"><div class="btn sm gr grow" style="opacity:.45">${ic('check', 16)}Принять</div><div class="btn sm rd grow">${ic('x', 16)}Отклонить</div></div>
</div>
<div class="sub" style="font-weight:800;font-size:12px;letter-spacing:.8px;padding-top:6px">РАНЕЕ</div>
${reqCard('Дана Ким', 'ДК', '', '«Каньон Чарын» · вчера', 'ok')}
${reqCard('Ерлан Абаев', 'ЕА', '', '«Каньон Чарын» · 3 дня назад', 'no')}` });

/* 11 friend requests */
SC.push({ id: '11-friends-req', name: 'Заявки в друзья', html: `
${appbar('Заявки в друзья')}
<div class="sub" style="padding-top:4px">3 новые заявки</div>
${reqCard('Дана Ким', 'ДК', 'Хочет добавить вас в друзья', 'В туре «Каньон Чарын» · вчера', 'v')}
${reqCard('Максим Волков', 'МВ', 'Хочет добавить вас в друзья', 'Подписан на ваши туры · 2 дня назад', 'v')}
${reqCard('Алия Нурлан', 'АН', 'Хочет добавить вас в друзья', 'Общие друзья: 2 · неделю назад', 'v')}` });

/* 12 add tour */
SC.push({ id: '12-add-tour', name: 'Новый тур · Форма', tall: true, html: `
${appbar('Новый тур', '<div class="icobtn">' + ic('x') + '</div>')}
<div class="card" style="padding:0;border-style:dashed;border-width:2px;background:rgba(255,255,255,.55)">
<div style="padding:26px 0;display:flex;flex-direction:column;align-items:center;gap:8px">
<span style="color:var(--honey-dark)">${ic('camera', 30)}</span>
<span style="font-size:13.5px;font-weight:700;color:var(--text-2)">Добавить обложку тура</span>
<span class="sub" style="font-size:11.5px">до 5 фото, первое — главное</span>
</div></div>
<div class="field focus">${ic('edit')}<div class="fx"><label>Название</label><div class="val">Треккинг к озеру Кольсай</div></div></div>
<div class="row" style="gap:12px">
<div class="field grow">${ic('pin')}<div class="fx"><label>Страна</label><div class="val">Казахстан</div></div></div>
<div class="field grow">${ic('pin')}<div class="fx"><label>Регион / город</label><div class="val">Алматинская обл.</div></div></div>
</div>
<div class="row" style="gap:12px">
<div class="field grow">${ic('calendar')}<div class="fx"><label>Начало</label><div class="val">12.06.2026</div></div></div>
<div class="field grow">${ic('calendar')}<div class="fx"><label>Конец</label><div class="val">14.06.2026</div></div></div>
</div>
<div class="row" style="gap:12px">
<div class="field grow">${ic('wallet')}<div class="fx"><label>Бюджет, ₸/чел</label><div class="val">45 000</div></div></div>
<div class="field grow">${ic('users')}<div class="fx"><label>Размер группы</label><div class="val">8 человек</div></div></div>
</div>
<div class="sect"><h3>Маршрут</h3><a>${ic('plus', 14)} Точка</a></div>
<div class="card" style="padding:14px 16px">
<div class="tline">
<div class="tstop"><span class="dot"></span><h3 class="t" style="font-size:14px">Алматы</h3><div class="dur">${ic('x', 11)}</div></div>
<div class="tstop"><span class="dot"></span><h3 class="t" style="font-size:14px">Ущелье Сатты</h3><div class="dur">${ic('x', 11)}</div></div>
<div class="tstop"><span class="dot"></span><h3 class="t" style="font-size:14px">Озеро Кольсай-1</h3><div class="dur">${ic('x', 11)}</div></div>
</div></div>
<div class="sect"><h3>Что включено</h3></div>
<div class="row" style="gap:8px;flex-wrap:wrap">
<span class="chip on" style="height:32px">✓ Трансфер</span><span class="chip on" style="height:32px">✓ Питание</span><span class="chip on" style="height:32px">✓ Гид</span>
<span class="chip" style="height:32px">Снаряжение</span><span class="chip" style="height:32px">Страховка</span><span class="chip" style="height:32px">+ своё</span>
</div>
<div class="field" style="min-height:88px">${ic('edit')}<div class="fx"><label>Описание</label><div class="ph">Расскажите, чем хорош ваш тур…</div></div></div>
`, cta: `<div class="btn pri">Создать тур 🐝</div>` });

/* 13 friends */
SC.push({ id: '13-friends', name: 'Друзья', html: `
${appbar('Друзья', '<div class="icobtn">' + ic('plus') + '</div>')}
<div class="field">${ic('search')}<div class="fx"><div class="ph">Поиск по друзьям…</div></div></div>
<div class="sub" style="font-weight:700">18 друзей</div>
${[['АЙ', 'Айгерим Смагулова', '3 общих тура'], ['АП', 'Александр Петров', 'Гид · Кольсай'], ['ДК', 'Дана Ким', '1 общий тур'], ['ТМ', 'Тимур Ахметов', '2 общих тура'], ['МВ', 'Максим Волков', 'новый друг'], ['АН', 'Алия Нурлан', '1 общий тур']]
.map(([i, n, s]) => `<div class="card" style="padding:12px 14px"><div class="row">
<div class="av s">${i}</div>
<div class="grow"><h3 class="t" style="font-size:15px">${n}</h3><div class="sub">${s}</div></div>
<div class="icobtn">${ic('chat')}</div>
</div></div>`).join('')}` });

/* 14 favorites */
SC.push({ id: '14-favorites', name: 'Избранное', tab: 'fav', html: `
${appbar('Избранное', '<div class="icobtn">' + ic('sliders') + '</div>')}
${tourCard({ em: '🕌', bg: 'linear-gradient(135deg,#C9A2C9,#9C6FA3 55%,#7A4F84)', title: 'Великий Шёлковый путь: Туркестан', loc: 'Туркестан', dates: '5–7 июл', dur: '3 дня', price: '62 000 ₸', rate: '4.8', reviews: 31, seats: '4 из 10 мест', fill: 40, fav: true })}
${tourCard({ em: '🌊', bg: 'linear-gradient(135deg,#6FC2C9,#3E8FA3 55%,#2C6E84)', title: 'Дайвинг на Иссык-Куле', loc: 'Иссык-Куль, Киргизия', dates: '18–22 июл', dur: '5 дней', price: '120 000 ₸', rate: '4.6', reviews: 12, seats: '2 из 6 мест', fill: 33, fav: true })}
${tourCard({ em: '🐎', bg: 'linear-gradient(135deg,#C9B27B,#9C844F 55%,#6E5A33)', title: 'Конный тур по Ала-Арче', loc: 'Киргизский хребет', dates: '2–3 авг', dur: '2 дня', price: '38 000 ₸', rate: '4.9', reviews: 9, seats: '5 из 8 мест', fill: 62, fav: true })}` });

/* 15 chat */
SC.push({ id: '15-chat', name: 'Чат с организатором', html: `
<div class="appbar" style="flex:none">
<div class="icobtn">${ic('back')}</div>
<div class="av s" style="background:#E9F0E4;color:#3E6B3A">АП</div>
<div class="grow"><h3 class="t" style="font-size:16px">Александр Петров</h3>
<div class="sub" style="display:flex;align-items:center;gap:5px"><span style="width:7px;height:7px;border-radius:50%;background:var(--green);display:inline-block"></span>был(а) недавно</div></div>
<div class="icobtn">${ic('sliders')}</div>
</div>
<div style="display:flex;flex-direction:column;gap:10px;padding:6px 0">
<span class="day">Сегодня</span>
<div class="msg in">Привет! Хочу записаться на Кольсай 12 июня 🏔</div>
<div class="msg out">Привет, Багдаулет! Отлично, места есть. Уже подал заявку — осталось подтвердить ✅</div>
<div class="msg in">Супер! А снаряжение брать с собой или выдадите?</div>
<div class="msg out">Всё включено: палатки-юрты, спальники, треккинговые палки. Только одежду по погоде возьми, в горах холодно ночью 🌙</div>
<div class="msg in">Понял, спасибо! Тогда жду подтверждения заявки 🙌</div>
<div class="row" style="gap:8px;justify-content:flex-end"><span class="sub" style="font-size:10.5px">12:04</span><span class="ic" style="width:15px;height:15px;color:var(--honey)">${I.check}</span></div>
</div>`, cta: `<div class="field" style="border-radius:18px;padding:8px 8px 8px 16px"><div class="fx"><div class="ph">Сообщение…</div></div>
<div class="icobtn act" style="width:42px;height:42px;border-radius:14px">${ic('send')}</div></div>` });

/* 16 reviews */
SC.push({ id: '16-reviews', name: 'Отзывы и рейтинг', tall: true, html: `
${appbar('Отзывы')}
<div class="card" style="padding:18px;display:flex;gap:18px;align-items:center">
<div style="text-align:center"><div style="font-size:40px;font-weight:800;letter-spacing:-1px">4.8</div>${stars(5)}<div class="sub" style="font-size:11px;margin-top:3px">24 отзыва</div></div>
<div class="grow" style="display:flex;flex-direction:column;gap:6px">
${[['5', 86], ['4', 10], ['3', 4], ['2', 0], ['1', 0]].map(([s, w]) => `<div class="row" style="gap:8px;align-items:center"><span class="sub" style="font-size:11px;font-weight:700;width:6px">${s}</span><div style="height:7px;flex:1;border-radius:4px;background:#F1E8D8;overflow:hidden"><div style="width:${w}%;height:100%;background:linear-gradient(90deg,var(--honey-2),var(--honey));border-radius:4px"></div></div></div>`).join('')}
</div></div>
<div class="card" style="padding:14px;border:1.5px dashed var(--honey);background:var(--honey-bg)">
<div class="row"><span style="font-size:26px">✍️</span><div class="grow"><h3 class="t" style="font-size:15px">Вы были в этом туре!</h3><div class="sub" style="color:var(--honey-deep)">Поделитесь впечатлениями — это поможет другим</div></div></div>
<div class="btn dark sm" style="margin-top:10px">Оставить отзыв</div>
</div>
${[['АЙ', 'Айгерим', 'май 2026', 5, 'Лучшие выходные за год! Александр знает про горы всё — от погоды до цветов на склонах. Юрта тёплая, еда вкусная 🔥'], ['ТМ', 'Тимур', 'апрель 2026', 5, 'Организация на высоте. Треккинг умеренно сложный, новGORITHмы справятся. Вид на озеро — космос!'], ['МВ', 'Максим Волков', 'апрель 2026', 4, 'Всё понравилось, единственное — хотелось бы больше времени на фото-стопах. Гид супер 👍']]
.map(([i, n, d, r, t]) => `<div class="card" style="padding:14px">
<div class="row"><div class="av s">${i}</div><div class="grow">
<div class="row" style="justify-content:space-between"><h3 class="t" style="font-size:14.5px">${n}</h3><span class="sub" style="font-size:11px">${d}</span></div>${stars(r)}
</div></div>
<div class="sub" style="margin-top:9px;line-height:1.55">${t}</div>
</div>`).join('')}
` });

/* fix accidental artifact */
SC[15].html = SC[15].html.replace('новGORITHмы', 'новички');

/* ---------- render ---------- */
const phoneHtml = s => phone(s.html, { tab: s.tab, tall: s.tall, cta: s.cta });
const doc = (title, body) => `<!DOCTYPE html><html lang="ru"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>${title}</title><style>${css}</style></head><body>${body}</body></html>`;

/* standalone files */
const outDir = path.join(__dirname, 'screens');
fs.mkdirSync(outDir, { recursive: true });
SC.forEach(s => {
  fs.writeFileSync(path.join(outDir, s.id + '.html'),
    doc(`TourHive — ${s.name}`, `<div class="center">${phoneHtml(s)}</div>`));
});

/* gallery */
const tokens = [
  ['#F5A623', 'Honey — акцент'], ['#FFB13D', 'Honey light'], ['#C77E08', 'Honey dark'],
  ['#FBF6ED', 'Фон cream'], ['#33261A', 'Текст'], ['#95836F', 'Текст вторичный'],
  ['#2F9E62', 'Успех'], ['#E0524C', 'Ошибка'], ['#FFFFFF', 'Карточки'],
];
const gallery = doc('TourHive — дизайн всех экранов', `<div class="wrap">
<div class="gtitle">🐝 TourHive — дизайн-система v1 <span style="color:#F5A623">· Honey Hive</span></div>
<div class="gsub">16 экранов · iPhone 392×852 · реальный контент приложения · включая новые функции: поиск и фильтры, избранное, чаты, друзья, отзывы, форма добавления тура.<br>Импорт в Figma: плагин <b style="color:#D9CBB4">html.to.design</b> (Paste HTML) или расширение Chrome <b style="color:#D9CBB4">Builder.io HTML to Figma</b>.</div>
<div class="tokens">${tokens.map(([c, n]) => `<div class="tok"><i style="background:${c}"></i>${n}<code style="color:#7A6B56;font-size:11px">${c}</code></div>`).join('')}</div>
<div class="grid">${SC.map((s, i) => `<div class="item">${phoneHtml(s)}<div class="cap">${String(i + 1).padStart(2, '0')} · ${s.name} <span>· screens/${s.id}.html</span></div></div>`).join('')}</div>
</div>`);
fs.writeFileSync(path.join(__dirname, 'index.html'), gallery);

console.log('✓ generated index.html +', SC.length, 'screens');
