(function () {
  "use strict";
  const VERSION = "2.0";
  const API = "https://api.henrikdev.xyz/valorant";
  const TIER_SET = "03621f52-342b-cf4e-4f86-9350a49c6d04";
  const $app = document.getElementById("app");

  // ---------- Görseller ----------
  const A = {
    rank: (t) => (t > 0 ? `https://media.valorant-api.com/competitivetiers/${TIER_SET}/${t}/largeicon.png` : ""),
    agent: (id) => (id ? `https://media.valorant-api.com/agents/${id.toLowerCase()}/displayicon.png` : ""),
    map: (id) => (id ? `https://media.valorant-api.com/maps/${id.toLowerCase()}/listviewicon.png` : ""),
    weapon: (id) => (id ? `https://media.valorant-api.com/weapons/${id.toLowerCase()}/displayicon.png` : ""),
    card: (id) => (id ? `https://media.valorant-api.com/playercards/${id.toLowerCase()}/wideart.png` : ""),
  };

  // ---------- Simgeler ----------
  const I = {
    search: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><circle cx="11" cy="11" r="7"/><path d="m20 20-3.5-3.5"/></svg>',
    arrow: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"><path d="M5 12h14M13 6l6 6-6 6"/></svg>',
    back: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><path d="M15 18l-6-6 6-6"/></svg>',
    chev: '<svg class="chev" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><path d="m9 6 6 6-6 6"/></svg>',
    gear: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="3"/><path d="M19.4 15a1.7 1.7 0 0 0 .3 1.8l.1.1a2 2 0 1 1-2.8 2.8l-.1-.1a1.7 1.7 0 0 0-1.8-.3 1.7 1.7 0 0 0-1 1.5V21a2 2 0 1 1-4 0v-.1a1.7 1.7 0 0 0-1.1-1.5 1.7 1.7 0 0 0-1.8.3l-.1.1a2 2 0 1 1-2.8-2.8l.1-.1a1.7 1.7 0 0 0 .3-1.8 1.7 1.7 0 0 0-1.5-1H3a2 2 0 1 1 0-4h.1a1.7 1.7 0 0 0 1.5-1.1 1.7 1.7 0 0 0-.3-1.8l-.1-.1a2 2 0 1 1 2.8-2.8l.1.1a1.7 1.7 0 0 0 1.8.3H9a1.7 1.7 0 0 0 1-1.5V3a2 2 0 1 1 4 0v.1a1.7 1.7 0 0 0 1 1.5 1.7 1.7 0 0 0 1.8-.3l.1-.1a2 2 0 1 1 2.8 2.8l-.1.1a1.7 1.7 0 0 0-.3 1.8V9a1.7 1.7 0 0 0 1.5 1H21a2 2 0 1 1 0 4h-.1a1.7 1.7 0 0 0-1.5 1z"/></svg>',
    star: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"><path d="m12 3 2.7 5.6 6.1.9-4.4 4.3 1 6.1L12 17l-5.4 2.9 1-6.1-4.4-4.3 6.1-.9z"/></svg>',
    user: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><circle cx="12" cy="8" r="4"/><path d="M4 21c1.5-4 4.5-6 8-6s6.5 2 8 6"/></svg>',
    clock: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/></svg>',
    key: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><circle cx="8" cy="15" r="4"/><path d="m11 12 9-9M17 6l3 3M15 8l2 2"/></svg>',
    refresh: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M20 11a8 8 0 1 0-2.3 5.7M20 4v7h-7"/></svg>',
    spark: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"><path d="M12 3v4M12 17v4M3 12h4M17 12h4M6 6l2.5 2.5M15.5 15.5 18 18M6 18l2.5-2.5M15.5 8.5 18 6"/></svg>',
  };

  // ---------- Yardımcılar ----------
  const esc = (s) => String(s == null ? "" : s).replace(/[&<>"']/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[c]));
  const f = (n, d = 1) => (Number.isFinite(n) ? n.toFixed(d) : "0");
  const img = (src, cls, alt = "") => (src ? `<img class="${cls}" src="${esc(src)}" alt="${esc(alt)}" loading="lazy" onerror="this.style.visibility='hidden'">` : `<div class="${cls}"></div>`);
  const idKey = (r) => `${r.name.toLowerCase()}#${r.tag.toLowerCase()}`;
  const parseRiot = (t) => {
    const i = (t || "").indexOf("#");
    if (i < 1) return null;
    const name = t.slice(0, i).trim(), tag = t.slice(i + 1).trim();
    return name && tag ? { name, tag } : null;
  };
  const MODES = { competitive: "Rekabetçi", unrated: "Derecesiz", swiftplay: "Tam Gaz", premier: "Premier" };
  function ago(iso) {
    const d = new Date(iso); if (isNaN(d)) return "";
    const s = (Date.now() - d.getTime()) / 1000;
    if (s < 3600) return `${Math.max(1, Math.round(s / 60))} dk önce`;
    if (s < 86400) return `${Math.round(s / 3600)} saat önce`;
    if (s < 86400 * 30) return `${Math.round(s / 86400)} gün önce`;
    return d.toLocaleDateString("tr-TR");
  }

  // ---------- Köprü (iPhone / PC / tarayıcı) ----------
  const isIOS = !!(window.webkit && window.webkit.messageHandlers && window.webkit.messageHandlers.bridge);
  const isDesk = !!window.kuralsiz;
  async function http(url, headers) {
    if (window.__MOCK__) return window.__MOCK__(url);
    if (isIOS) return window.webkit.messageHandlers.bridge.postMessage({ op: "http", url, headers });
    if (isDesk) return window.kuralsiz.http(url, headers);
    const r = await fetch(url, { headers });
    return { status: r.status, body: await r.text() };
  }

  // ---------- Kalıcı ayarlar ----------
  const DEF = { apiKey: "", myID: { name: "Sleeper", tag: "BJK" }, recents: [], favorites: [] };
  let cfg = { ...DEF };
  async function loadCfg() {
    try {
      let raw = null;
      if (isIOS) raw = await window.webkit.messageHandlers.bridge.postMessage({ op: "load" });
      else raw = localStorage.getItem("kuralsiz");
      if (raw) cfg = { ...DEF, ...JSON.parse(raw) };
    } catch (e) { /* varsayılanlar */ }
  }
  function saveCfg() {
    const raw = JSON.stringify(cfg);
    try {
      if (isIOS) window.webkit.messageHandlers.bridge.postMessage({ op: "save", value: raw });
      else localStorage.setItem("kuralsiz", raw);
    } catch (e) { /* yoksay */ }
  }
  function addRecent(r) {
    cfg.recents = [r, ...cfg.recents.filter((x) => idKey(x) !== idKey(r))].slice(0, 15);
    saveCfg();
  }
  const isFav = (r) => cfg.favorites.some((x) => idKey(x) === idKey(r));
  function toggleFav(r) {
    cfg.favorites = isFav(r) ? cfg.favorites.filter((x) => idKey(x) !== idKey(r)) : [r, ...cfg.favorites];
    saveCfg();
  }

  // ---------- API ----------
  async function api(path, params) {
    if (!cfg.apiKey.trim()) throw new Error("Ayarlar'dan HenrikDev API anahtarını gir.");
    const q = params ? "?" + new URLSearchParams(params).toString() : "";
    let res;
    try { res = await http(API + path + q, { Authorization: cfg.apiKey.trim() }); }
    catch (e) { throw new Error("Bağlantı kurulamadı. İnternetini kontrol et."); }
    let j = null; try { j = JSON.parse(res.body); } catch (e) { /* boş */ }
    if (res.status === 200 && j && j.data) return j.data;
    const msg = j && j.errors && j.errors[0] && j.errors[0].message;
    if (res.status === 401 || res.status === 403) throw new Error("API anahtarı geçersiz. Ayarlardan kontrol et.");
    if (res.status === 404) throw new Error(msg || "Oyuncu bulunamadı. İsim#Etiket doğru mu?");
    if (res.status === 429) throw new Error("Çok fazla istek. Bir dakika sonra tekrar dene.");
    throw new Error(msg || `Hata (${res.status}). Tekrar dene.`);
  }
  const enc = encodeURIComponent;

  // ---------- Profil verisi ----------
  const profiles = {};
  function getProfile(r) {
    const k = idKey(r);
    if (!profiles[k]) profiles[k] = { r, account: null, mmr: null, matches: [], stats: null, loading: false, more: false, canMore: true, error: "", region: "eu", started: false };
    return profiles[k];
  }
  function dedupe(list) { const s = new Set(); return list.filter((m) => { const id = m.metadata && m.metadata.match_id; if (!id || s.has(id)) return !id; s.add(id); return true; }); }
  function recompute(p) { p.stats = window.KAnalytics.analyze(p.matches, p.account && p.account.puuid, A); }

  async function loadProfile(p) {
    p.started = true; p.loading = true; p.error = ""; render();
    try {
      const n = enc(p.r.name), t = enc(p.r.tag);
      p.account = await api(`/v2/account/${n}/${t}`);
      p.region = (p.account.region || "eu").toLowerCase();
      const base = `/${p.region}/pc/${n}/${t}`;
      const [mmr, m1, m2] = await Promise.allSettled([
        api(`/v3/mmr${base}`),
        api(`/v4/matches${base}`, { mode: "competitive", size: 10, start: 0 }),
        api(`/v4/matches${base}`, { mode: "competitive", size: 10, start: 10 }),
      ]);
      p.mmr = mmr.status === "fulfilled" ? mmr.value : null;
      if (m1.status === "rejected") throw m1.reason;
      const second = m2.status === "fulfilled" ? m2.value : [];
      p.matches = dedupe([...(m1.value || []), ...second]);
      p.canMore = second.length === 10;
      recompute(p);
    } catch (e) { p.error = e.message || String(e); }
    p.loading = false; render();
  }
  async function loadMore(p) {
    if (p.more || !p.canMore) return;
    p.more = true; render();
    try {
      const more = await api(`/v4/matches/${p.region}/pc/${enc(p.r.name)}/${enc(p.r.tag)}`, { mode: "competitive", size: 10, start: p.matches.length });
      p.canMore = more.length === 10;
      p.matches = dedupe([...p.matches, ...more]);
      recompute(p);
    } catch (e) { p.error = e.message; }
    p.more = false; render();
  }

  // ---------- Gezinme ----------
  let stack = [{ v: "home" }];
  const tabs = {};
  let searchErr = "";
  const cur = () => stack[stack.length - 1];
  function push(s) { stack.push(s); render(); scrollTop(); }
  function pop() { if (stack.length > 1) stack.pop(); render(); scrollTop(); }
  function openProfile(r, fromSide) {
    addRecent(r);
    const s = { v: "profile", r };
    if (fromSide) stack = [{ v: "home" }, s]; else stack.push(s);
    render(); scrollTop();
  }
  function scrollTop() { const m = document.querySelector(".main"); if (m) m.scrollTop = 0; }

  // ---------- Görünümler ----------
  function sideView() {
    const c = cur();
    const activeKey = c.v === "profile" ? idKey(c.r) : "";
    const item = (r, icon, color) => `
      <button class="list-item ${activeKey === idKey(r) ? "active" : ""}" data-a="open" data-n="${esc(r.name)}" data-t="${esc(r.tag)}">
        <span class="dot" style="color:${color}">${icon}</span>
        <span class="ell"><b>${esc(r.name)}</b> <span class="tag">#${esc(r.tag)}</span></span>${I.chev}
      </button>`;
    return `
      <div class="brand">
        <div><div class="logo">KURALSIZ</div><div class="logo-sub">VALORANT TRACKER</div></div>
        <button class="icon-btn" data-a="settings" aria-label="Ayarlar">${I.gear}</button>
      </div>
      <form class="search" data-a="search">
        ${I.search}
        <input id="q" placeholder="Oyuncu ara: İsim#Etiket" autocomplete="off" autocapitalize="off" spellcheck="false">
        <button class="go-btn" type="submit" aria-label="Ara">${I.arrow}</button>
      </form>
      ${searchErr ? `<div class="err">${esc(searchErr)}</div>` : ""}
      ${cfg.apiKey ? "" : `<button class="notice" data-a="settings">${I.key}<span><b>API anahtarı gerekli</b><br><span class="muted" style="font-size:13px">Ayarlar'a dokun ve HenrikDev anahtarını yapıştır.</span></span></button>`}
      ${cfg.myID ? `<div class="sec-title">Benim profilim</div>${item(cfg.myID, I.user, "var(--mint)")}` : ""}
      ${cfg.favorites.length ? `<div class="sec-title">Favoriler</div>${cfg.favorites.map((r) => item(r, I.star, "var(--gold)")).join("")}` : ""}
      ${cfg.recents.length ? `<div class="sec-title">Son arananlar <button data-a="clear">Temizle</button></div>${cfg.recents.map((r) => item(r, I.clock, "var(--muted)")).join("")}` : ""}
      <div class="foot">Kuralsız v${VERSION} · Veriler HenrikDev ve valorant-api.com'dan gelir.<br>Riot Games ile bağlantılı değildir.</div>`;
  }

  function topbar(title, right) {
    return `<div class="topbar">
      <button class="icon-btn ${stack.length > 1 ? "" : "desk-only"}" data-a="back" aria-label="Geri" ${stack.length > 1 ? "" : 'style="visibility:hidden"'}>${I.back}</button>
      <h1 class="ell">${esc(title)}</h1>${right || '<span class="icon-btn" style="visibility:hidden"></span>'}</div>`;
  }

  function mainView() {
    const c = cur();
    if (c.v === "profile") return profileView(c);
    if (c.v === "match") return matchView(c);
    if (c.v === "settings") return settingsView();
    return `<div class="main-inner"><div class="welcome"><div><div class="logo">KURALSIZ</div>
      <p class="muted">Soldan bir oyuncu seç ya da İsim#Etiket ile ara.</p>
      ${cfg.myID ? `<button class="btn pri" data-a="open" data-n="${esc(cfg.myID.name)}" data-t="${esc(cfg.myID.tag)}">Profilimi aç</button>` : ""}
      </div></div></div>`;
  }

  // Profil
  function profileView(c) {
    const p = getProfile(c.r);
    if (!p.started) setTimeout(() => loadProfile(p), 0);
    const tab = tabs[idKey(c.r)] || "ozet";
    const fav = isFav(c.r);
    const right = `<button class="icon-btn ${fav ? "on" : ""}" data-a="fav" aria-label="Favori">${I.star}</button>`;
    let body = "";
    if (p.error) body += `<div class="toast-err">${esc(p.error)}<button data-a="reload">Tekrar</button></div>`;
    if (p.loading && !p.account) body += `<div class="spin"></div><p class="empty" style="padding-top:0">Yükleniyor…</p>`;
    if (p.account && p.stats) {
      const T = [["ozet", "Özet"], ["ajan", "Ajanlar"], ["silah", "Silahlar"], ["harita", "Haritalar"], ["sezon", "Sezonlar"]];
      body += `<div class="tabs">${T.map(([k, l]) => `<button class="tab ${tab === k ? "on" : ""}" data-a="tab" data-k="${k}">${l}</button>`).join("")}</div>`;
      body += ({ ozet: summaryTab, ajan: agentsTab, silah: weaponsTab, harita: mapsTab, sezon: seasonsTab }[tab])(p);
    }
    return topbar(c.r.name, right) + `<div class="main-inner stack">${heroView(p)}${body}</div>`;
  }

  function heroView(p) {
    const a = p.account || {};
    const tier = p.mmr && p.mmr.current && p.mmr.current.tier ? p.mmr.current.tier.id : 0;
    const me = cfg.myID && idKey(cfg.myID) === idKey(p.r);
    return `<div class="hero">${a.card ? img(A.card(a.card), "hero-bg") : ""}
      <div class="hero-body">
        ${tier > 0 ? img(A.rank(tier), "hero-rank") : ""}
        <div style="flex:1">
          <div class="hero-name ell">${esc(a.name || p.r.name)} <span>#${esc(a.tag || p.r.tag)}</span></div>
          <div class="pills">
            ${a.account_level ? `<span class="pill">Seviye ${a.account_level}</span>` : ""}
            ${a.region ? `<span class="pill">${esc(a.region.toUpperCase())}</span>` : ""}
            ${me ? `<span class="pill me">Sen</span>` : ""}
          </div>
        </div>
        <button class="icon-btn" data-a="reload" aria-label="Yenile">${I.refresh}</button>
      </div></div>`;
  }

  function rankCard(mmr) {
    const cur = (mmr && mmr.current) || {};
    const tier = (cur.tier && cur.tier.id) || 0;
    const rr = cur.rr || 0;
    const ch = cur.last_change;
    const peak = mmr && mmr.peak;
    return `<div class="card rank">
      ${tier > 0 ? img(A.rank(tier), "rank-icon") : `<div class="rank-icon" style="display:grid;place-items:center;color:var(--muted);font-size:34px">?</div>`}
      <div style="flex:1">
        <div class="rank-label">GÜNCEL RANK</div>
        <div class="rank-tier">${tier > 0 ? esc(cur.tier.name) : "Derecesiz"}</div>
        ${tier > 0 ? `<div class="bar"><i style="width:${Math.min(100, Math.max(2, rr))}%"></i></div>
          <div class="rank-line"><span>${rr} RR</span>
          ${ch != null ? `<span class="${ch >= 0 ? "win" : "loss"}">${ch >= 0 ? "+" : ""}${ch}</span>` : ""}
          ${cur.leaderboard_placement && cur.leaderboard_placement.rank ? `<span class="gold">#${cur.leaderboard_placement.rank}</span>` : ""}</div>`
          : cur.games_needed_for_rating ? `<div class="muted" style="font-size:13px">Rank için ${cur.games_needed_for_rating} maç daha</div>` : ""}
        ${peak && peak.tier && peak.tier.id > 0 ? `<div class="peak">${img(A.rank(peak.tier.id), "")}En yüksek: ${esc(peak.tier.name)}${peak.season && peak.season.short ? ` (${esc(peak.season.short.toUpperCase())})` : ""}</div>` : ""}
      </div></div>`;
  }

  const stat = (v, l, cls = "", sm = false) => `<div class="stat ${sm ? "sm" : ""}"><b class="${cls}">${v}</b><span>${l}</span></div>`;

  function summaryTab(p) {
    const st = p.stats, s = st.summary;
    const grid = `<div class="card"><div class="grid-head"><span class="t">SON ${s.games} REKABETÇİ MAÇ</span>
      <span class="wl"><span class="win">${s.wins}G</span> <span class="loss">${s.losses}M</span></span></div>
      <div class="stats">
        ${stat("%" + f(s.winRate, 0), "Kazanma", s.winRate >= 50 ? "win" : "loss")}
        ${stat(f(s.kd, 2), "K/D", s.kd >= 1 ? "win" : "loss")}
        ${stat(f(s.kda, 2), "KDA")}
        ${stat("%" + f(s.hsPct, 1), "HS%")}
        ${stat(f(s.acs, 0), "ACS")}
        ${stat(f(s.adr, 0), "ADR")}
        ${stat(st.firstBloods, "İlk Kan", "win")}
        ${stat(st.firstDeaths, "İlk Ölüm", "loss")}
        ${stat(`${st.clutchWins}/${st.clutchChances}`, "Clutch", "gold")}
        ${stat(`${s.kills}/${s.deaths}/${s.assists}`, "K / Ö / A", "", true)}
        ${stat(st.fourKills, "4K")}
        ${stat(st.aces, "ACE", "gold")}
      </div></div>`;
    const mates = (title, list) => `<div class="card"><div class="grid-head"><span class="t">${title}</span></div>
      ${list.length ? list.map((m) => `<button class="mate" data-a="open" data-n="${esc(m.name)}" data-t="${esc(m.tag)}">
        <span class="ell"><b>${esc(m.name)}</b> <span class="muted">#${esc(m.tag)}</span></span>
        <span class="r"><span class="muted">${m.games} maç</span><b class="${m.wins * 2 >= m.games ? "win" : "loss"}">${m.wins}G ${m.games - m.wins}M</b></span></button>`).join("")
        : `<div class="muted" style="font-size:13px">Son maçlarda tekrar denk geldiğin oyuncu yok.</div>`}</div>`;
    return `${rankCard(p.mmr)}${grid}
      <div class="two">${mates("BİRLİKTE OYNADIKLARIN", st.teammates)}${mates("KARŞINA ÇIKANLAR", st.enemies)}</div>
      <div><div class="sec-title" style="margin-top:6px">Maç geçmişi</div>
      ${p.matches.length ? p.matches.map((m, i) => matchRow(p, m, i)).join("") : `<div class="card empty">Rekabetçi maç bulunamadı.</div>`}
      ${p.canMore && p.matches.length ? `<button class="more-btn" data-a="more">${p.more ? "Yükleniyor…" : "10 maç daha yükle"}</button>` : ""}</div>`;
  }

  function matchRow(p, m, i) {
    const K = window.KAnalytics;
    const me = K.playerOf(m, p.account.puuid) || {};
    const t = K.teamOf(m, me) || {};
    const won = !!t.won, s = me.stats || {}, r = t.rounds || {};
    const acs = (s.score || 0) / K.totalRounds(m);
    return `<button class="match" data-a="match" data-i="${i}">
      <span class="strip ${won ? "w" : "l"}"></span>
      ${img(A.agent(me.agent && me.agent.id), "agent")}
      <span class="mid"><b class="ell">${esc((m.metadata.map && m.metadata.map.name) || "Harita")}</b>
        <span class="ell" style="display:block">${esc((me.agent && me.agent.name) || "")} · ${ago(m.metadata.started_at)}</span></span>
      <span class="end"><div class="score ${won ? "win" : "loss"}">${r.won || 0} - ${r.lost || 0}</div>
        <div class="kda">${s.kills || 0}/${s.deaths || 0}/${s.assists || 0}</div><div class="acs">ACS ${f(acs, 0)}</div></span>
    </button>`;
  }

  const mini = (v, l, cls = "") => `<div><b class="${cls}">${v}</b><span>${l}</span></div>`;

  function agentsTab(p) {
    const L = p.stats.agents;
    if (!L.length) return `<div class="card empty">Ajan verisi yok.</div>`;
    return L.map((a) => `<div class="card row">${img(a.icon, "ic")}
      <div class="nm ell"><b class="ell">${esc(a.name)}</b><span>${a.games} maç · ${a.wins}G ${a.losses}M</span></div>
      <div class="mini">${mini("%" + f(a.winRate, 0), "Kazanma", a.winRate >= 50 ? "win" : "loss")}${mini(f(a.kd, 2), "K/D")}${mini(f(a.acs, 0), "ACS")}<div class="desk-only">${`<b>%${f(a.hsPct, 0)}</b><span>HS</span>`}</div></div></div>`).join("");
  }

  function weaponsTab(p) {
    const L = p.stats.weapons, total = Math.max(1, p.stats.weaponTotal);
    if (!L.length) return `<div class="card empty">Silah verisi yok.</div>`;
    return L.map((w) => {
      const pct = (w.kills / total) * 100;
      return `<div class="card"><div class="row">
        ${w.icon ? img(w.icon, "weap-img") : `<div class="weap-img" style="display:grid;place-items:center;color:var(--gold)">${I.spark}</div>`}
        <div class="nm ell"><b class="ell">${esc(w.name)}</b><span>${w.ability ? "Yetenek / diğer" : "Silah"}</span></div>
        <div style="text-align:right;flex:none"><b>${w.kills} kill</b><div class="muted" style="font-size:12px">%${f(pct, 1)}</div></div>
      </div><div class="bar" style="margin-top:12px"><i style="width:${Math.max(2, pct)}%"></i></div></div>`;
    }).join("");
  }

  function mapsTab(p) {
    const L = p.stats.maps;
    if (!L.length) return `<div class="card empty">Harita verisi yok.</div>`;
    return L.map((m) => `<div class="map-card">${img(m.icon, "")}<div class="row">
      <div class="nm ell"><b class="ell">${esc(m.name)}</b><span>${m.games} maç · ${m.wins}G ${m.losses}M</span></div>
      <div class="mini">${mini("%" + f(m.winRate, 0), "Kazanma", m.winRate >= 50 ? "win" : "loss")}${mini(f(m.kd, 2), "K/D")}${mini(f(m.acs, 0), "ACS")}</div></div></div>`).join("");
  }

  function seasonsTab(p) {
    const L = ((p.mmr && p.mmr.seasonal) || []).filter((s) => (s.games || 0) > 0).slice().reverse();
    return rankCard(p.mmr) + `<div class="sec-title">Sezon / act geçmişi</div>` + (L.length ? L.map((s) => {
      const g = s.games || 0, w = s.wins || 0, wr = g ? (w / g) * 100 : 0;
      const t = s.end_tier || {};
      return `<div class="card row">${img(A.rank(t.id), "ic")}
        <div class="nm ell"><span style="font-weight:800;letter-spacing:1px">${esc(((s.season && s.season.short) || "?").toUpperCase())}</span>
        <b class="ell">${esc(t.name || "Derecesiz")}</b>${s.end_rr != null ? `<span>${s.end_rr} RR</span>` : ""}</div>
        <div class="mini">${mini(`${w}/${g}`, "Galibiyet")}${mini("%" + f(wr, 0), "Kazanma", wr >= 50 ? "win" : "loss")}</div></div>`;
    }).join("") : `<div class="card empty">Sezon geçmişi yok.</div>`);
  }

  // Maç detayı
  function matchView(c) {
    const p = getProfile(c.r);
    const m = p.matches[c.i];
    if (!m) return topbar("Maç") + `<div class="main-inner"><div class="card empty">Maç bulunamadı.</div></div>`;
    const K = window.KAnalytics, puuid = p.account && p.account.puuid;
    const me = K.playerOf(m, puuid), myT = K.teamOf(m, me);
    const won = !!(myT && myT.won), r = (myT && myT.rounds) || {};
    const rounds = K.totalRounds(m);
    const md = m.metadata || {};
    let ids = (m.teams || []).map((t) => t.team_id).filter(Boolean);
    if (myT) ids = [myT.team_id, ...ids.filter((x) => x !== myT.team_id)];
    const tname = (id) => ({ red: "KIRMIZI TAKIM", blue: "MAVİ TAKIM" }[(id || "").toLowerCase()] || (id || "").toUpperCase());

    const board = (tid) => {
      const t = (m.teams || []).find((x) => x.team_id === tid) || {};
      const players = (m.players || []).filter((x) => x.team_id === tid).sort((a, b) => ((b.stats || {}).score || 0) - ((a.stats || {}).score || 0));
      return `<div class="card board"><div class="board-head ${t.won ? "w" : "l"}"><span>${tname(tid)}</span><span class="${t.won ? "win" : "loss"}" style="font-size:16px">${(t.rounds && t.rounds.won) || 0}</span></div>
        <div class="prow hdr"><span>OYUNCU</span><span class="c">ACS</span><span class="c">K/Ö/A</span><span class="c">HS%</span><span class="c adr">ADR</span></div>
        ${players.map((x) => {
          const s = x.stats || {}, shots = (s.headshots || 0) + (s.bodyshots || 0) + (s.legshots || 0);
          const hs = shots ? ((s.headshots || 0) / shots) * 100 : 0;
          const tier = x.tier && x.tier.id;
          return `<button class="prow ${x.puuid === puuid ? "me" : ""}" data-a="open" data-n="${esc(x.name)}" data-t="${esc(x.tag)}">
            <span class="who">${img(A.agent(x.agent && x.agent.id), "")}<span class="ell" style="display:block"><b class="ell">${esc(x.name)}</b>
            <span>${tier > 0 ? img(A.rank(tier), "") : ""}<span class="ell">#${esc(x.tag)}</span></span></span></span>
            <span class="c">${f((s.score || 0) / rounds, 0)}</span><span class="c">${s.kills || 0}/${s.deaths || 0}/${s.assists || 0}</span>
            <span class="c">${f(hs, 0)}</span><span class="c adr">${f(((s.damage || {}).dealt || 0) / rounds, 0)}</span></button>`;
        }).join("")}</div>`;
    };

    return topbar((md.map && md.map.name) || "Maç") + `<div class="main-inner stack">
      <div class="mhero">${img(A.map(md.map && md.map.id), "")}<div>
        <div class="res ${myT ? (won ? "win" : "loss") : ""}">${myT ? (won ? "ZAFER" : "MAĞLUBİYET") : "MAÇ"}</div>
        <div class="big">${r.won || 0} : ${r.lost || 0}</div>
        <div class="muted" style="font-size:13px">${esc(MODES[(md.queue && (md.queue.mode_type || md.queue.id) || "").toLowerCase()] || "Maç")}${md.game_length_in_ms ? ` · ${Math.round(md.game_length_in_ms / 60000)} dk` : ""} · ${ago(md.started_at)}</div>
      </div></div>
      <div class="muted" style="font-size:12px">Oyuncuya dokun → profilini aç</div>
      ${ids.map(board).join("")}</div>`;
  }

  // Ayarlar
  function settingsView() {
    return topbar("Ayarlar") + `<div class="main-inner stack" style="max-width:640px">
      <div class="card field"><label>BENİM RIOT ID'M</label>
        <input id="s-me" value="${esc(cfg.myID ? cfg.myID.name + "#" + cfg.myID.tag : "")}" placeholder="İsim#Etiket" autocapitalize="off" spellcheck="false">
        <p>Ana ekranda hızlı erişim için. Başka oyuncuları aramaya engel değil.</p></div>
      <div class="card field"><label>HENRIKDEV API ANAHTARI</label>
        <input id="s-key" type="password" value="${esc(cfg.apiKey)}" placeholder="HDEV-xxxxxxxx-...." autocapitalize="off" spellcheck="false">
        <div class="row-btns"><button class="btn sec" data-a="paste">Panodan yapıştır</button><button class="btn sec" data-a="showkey">Göster / gizle</button></div>
        <p>Ücretsiz anahtar: api.henrikdev.xyz/dashboard → API Keys → Generate New Key (Valorant, Standard). Anahtar sadece bu cihazda saklanır.</p></div>
      <div id="s-err" class="err"></div>
      <button class="btn pri" style="width:100%" data-a="save">Kaydet</button>
      <div class="foot">Kuralsız v${VERSION} · ${isIOS ? "iPhone" : isDesk ? "PC" : "Tarayıcı"}<br>Veriler HenrikDev (resmi olmayan Valorant API) ve valorant-api.com'dan gelir.<br>Riot Games ile bağlantılı değildir.</div>
    </div>`;
  }

  // ---------- Çizim ----------
  function render() {
    const c = cur();
    const q = document.getElementById("q");
    const qv = q ? q.value : "";
    const mainScroll = document.querySelector(".main");
    const sTop = mainScroll ? mainScroll.scrollTop : 0;
    $app.innerHTML = `<div class="app ${c.v === "home" ? "is-home" : ""}"><aside class="side">${sideView()}</aside><main class="main">${mainView()}</main></div>`;
    const nq = document.getElementById("q"); if (nq) nq.value = qv;
    const nm = document.querySelector(".main"); if (nm) nm.scrollTop = sTop;
  }

  // ---------- Olaylar ----------
  document.addEventListener("submit", (e) => {
    const form = e.target.closest("[data-a=search]");
    if (!form) return;
    e.preventDefault();
    const q = document.getElementById("q");
    const r = parseRiot(q.value);
    if (!r) { searchErr = "İsim#Etiket şeklinde yaz (örn. Sleeper#BJK)."; render(); return; }
    searchErr = ""; q.value = ""; q.blur();
    openProfile(r, true);
  });

  document.addEventListener("click", async (e) => {
    const el = e.target.closest("[data-a]");
    if (!el || el.tagName === "FORM") return;
    const a = el.dataset.a, c = cur();
    if (a === "open") {
      const r = { name: el.dataset.n, tag: el.dataset.t };
      if (!r.name || !r.tag) return;
      openProfile(r, !!el.closest(".side") || c.v === "home" || c.v === "settings");
    } else if (a === "back") pop();
    else if (a === "settings") { stack = [{ v: "home" }, { v: "settings" }]; render(); }
    else if (a === "clear") { cfg.recents = []; saveCfg(); render(); }
    else if (a === "fav") { toggleFav(c.r); render(); }
    else if (a === "tab") { tabs[idKey(c.r)] = el.dataset.k; render(); }
    else if (a === "reload") { const p = getProfile(c.r); loadProfile(p); }
    else if (a === "more") loadMore(getProfile(c.r));
    else if (a === "match") push({ v: "match", r: c.r, i: +el.dataset.i });
    else if (a === "showkey") { const k = document.getElementById("s-key"); k.type = k.type === "password" ? "text" : "password"; }
    else if (a === "paste") {
      try {
        let t = "";
        if (isIOS) t = await window.webkit.messageHandlers.bridge.postMessage({ op: "paste" });
        else if (isDesk) t = await window.kuralsiz.paste();
        else t = await navigator.clipboard.readText();
        document.getElementById("s-key").value = (t || "").trim();
      } catch (err) { document.getElementById("s-err").textContent = "Pano okunamadı, anahtarı elle yapıştır."; }
    } else if (a === "save") {
      const meTxt = document.getElementById("s-me").value.trim();
      const me = meTxt ? parseRiot(meTxt) : null;
      if (meTxt && !me) { document.getElementById("s-err").textContent = "Riot ID'yi İsim#Etiket şeklinde yaz."; return; }
      const newKey = document.getElementById("s-key").value.trim();
      const keyChanged = newKey !== cfg.apiKey;
      cfg.myID = me; cfg.apiKey = newKey; saveCfg();
      if (keyChanged) for (const k in profiles) delete profiles[k];
      stack = [{ v: "home" }];
      if (window.matchMedia("(min-width: 900px)").matches && cfg.myID) stack.push({ v: "profile", r: cfg.myID });
      render();
    }
  });

  // ---------- Başlat ----------
  (async function start() {
    await loadCfg();
    if (window.matchMedia("(min-width: 900px)").matches && cfg.myID && cfg.apiKey) stack.push({ v: "profile", r: cfg.myID });
    render();
  })();
  window.__K = { cfg: () => cfg, saveCfg, render, setCfg: (c) => { cfg = { ...DEF, ...c }; } };
})();
