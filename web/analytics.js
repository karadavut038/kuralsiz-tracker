// Maç listesinden profil istatistiklerini hesaplar.
(function () {
  const lc = (s) => (s || "").toLowerCase();

  function playerOf(m, puuid) { return (m.players || []).find((p) => p.puuid === puuid); }
  function teamOf(m, p) { return p ? (m.teams || []).find((t) => lc(t.team_id) === lc(p.team_id)) : null; }
  function totalRounds(m) {
    const r = (m.teams && m.teams[0] && m.teams[0].rounds) || {};
    return Math.max(1, (r.won || 0) + (r.lost || 0));
  }

  function group(id, name, icon) {
    return { id, name, icon, games: 0, wins: 0, kills: 0, deaths: 0, assists: 0, score: 0, rounds: 0, hs: 0, shots: 0, dmg: 0 };
  }
  function addTo(g, s, won, rounds) {
    s = s || {};
    g.games++; if (won) g.wins++;
    g.kills += s.kills || 0; g.deaths += s.deaths || 0; g.assists += s.assists || 0;
    g.score += s.score || 0; g.dmg += (s.damage && s.damage.dealt) || 0;
    g.hs += s.headshots || 0; g.shots += (s.headshots || 0) + (s.bodyshots || 0) + (s.legshots || 0);
    g.rounds += rounds;
  }
  function derive(g) {
    g.losses = g.games - g.wins;
    g.winRate = g.games ? (g.wins / g.games) * 100 : 0;
    g.kd = g.deaths ? g.kills / g.deaths : g.kills;
    g.kda = g.deaths ? (g.kills + g.assists) / g.deaths : g.kills + g.assists;
    g.acs = g.rounds ? g.score / g.rounds : 0;
    g.adr = g.rounds ? g.dmg / g.rounds : 0;
    g.hsPct = g.shots ? (g.hs / g.shots) * 100 : 0;
    return g;
  }

  function analyze(matches, me, A) {
    const res = {
      summary: group("all", "Tümü"), firstBloods: 0, firstDeaths: 0, clutchWins: 0, clutchChances: 0,
      fourKills: 0, aces: 0, agents: [], maps: [], weapons: [], teammates: [], enemies: [],
    };
    if (!me) return res;
    const agents = {}, maps = {}, weapons = {}, mates = {}, enemies = {};

    for (const m of matches) {
      const p = playerOf(m, me);
      if (!p || !p.team_id) continue;
      const myTeam = lc(p.team_id);
      const t = teamOf(m, p);
      const won = !!(t && t.won);
      const r = totalRounds(m);
      addTo(res.summary, p.stats, won, r);

      const ak = (p.agent && (p.agent.id || p.agent.name)) || "?";
      agents[ak] = agents[ak] || group(ak, (p.agent && p.agent.name) || "?", A.agent(p.agent && p.agent.id));
      addTo(agents[ak], p.stats, won, r);

      const mapObj = m.metadata && m.metadata.map;
      const mk = (mapObj && (mapObj.id || mapObj.name)) || "?";
      maps[mk] = maps[mk] || group(mk, (mapObj && mapObj.name) || "?", A.map(mapObj && mapObj.id));
      addTo(maps[mk], p.stats, won, r);

      for (const o of m.players || []) {
        if (!o.puuid || o.puuid === me) continue;
        const same = lc(o.team_id) === myTeam;
        const dict = same ? mates : enemies;
        const e = dict[o.puuid] || (dict[o.puuid] = { id: o.puuid, name: o.name || "", tag: o.tag || "", games: 0, wins: 0 });
        e.games++; if (won) e.wins++;
      }

      for (const k of m.kills || []) {
        if (!k.killer || k.killer.puuid !== me) continue;
        const w = k.weapon || {};
        const name = w.name || "Diğer";
        const ability = lc(w.type) !== "weapon";
        const key = w.id || name;
        const e = weapons[key] || (weapons[key] = { id: key, name, ability, icon: ability ? null : A.weapon(w.id), kills: 0 });
        e.kills++;
      }

      rounds(m, me, myTeam, res);
    }

    res.summary = derive(res.summary);
    res.agents = Object.values(agents).map(derive).sort((a, b) => b.games - a.games || b.kills - a.kills);
    res.maps = Object.values(maps).map(derive).sort((a, b) => b.games - a.games);
    res.weapons = Object.values(weapons).sort((a, b) => b.kills - a.kills);
    res.weaponTotal = res.weapons.reduce((s, w) => s + w.kills, 0);
    const top = (d) => Object.values(d).filter((e) => e.games >= 2)
      .sort((a, b) => b.games - a.games || b.wins - a.wins).slice(0, 8);
    res.teammates = top(mates);
    res.enemies = top(enemies);
    return res;
  }

  // İlk kan, ilk ölüm, 4K, ACE ve clutch
  function rounds(m, me, myTeam, res) {
    const kills = m.kills || [];
    if (!kills.length) return;
    const allMine = new Set(), allEnemy = new Set();
    for (const p of m.players || []) {
      if (!p.puuid) continue;
      (lc(p.team_id) === myTeam ? allMine : allEnemy).add(p.puuid);
    }
    const winners = {}, fb = {};
    for (const r of m.rounds || []) {
      if (r.id == null) continue;
      if (r.winning_team) winners[r.id] = lc(r.winning_team);
      if (r.first_blood && r.first_blood.puuid) fb[r.id] = r.first_blood.puuid;
    }
    const byRound = {};
    for (const k of kills) { const n = k.round == null ? -1 : k.round; (byRound[n] = byRound[n] || []).push(k); }

    for (const [n, list] of Object.entries(byRound)) {
      const ks = list.slice().sort((a, b) => (a.time_in_round_in_ms || 0) - (b.time_in_round_in_ms || 0));
      const first = fb[n] || (ks[0].killer && ks[0].killer.puuid);
      if (first === me) res.firstBloods++;
      if (ks[0].victim && ks[0].victim.puuid === me) res.firstDeaths++;

      const mine = ks.filter((k) => k.killer && k.killer.puuid === me && (!k.victim || k.victim.puuid !== me)).length;
      if (mine >= 5) res.aces++; else if (mine === 4) res.fourKills++;

      const aliveM = new Set(allMine), aliveE = new Set(allEnemy);
      let clutch = false;
      for (const k of ks) {
        const v = k.victim && k.victim.puuid;
        if (v) { aliveM.delete(v); aliveE.delete(v); }
        if (!clutch && aliveM.size === 1 && aliveM.has(me) && aliveE.size > 0) clutch = true;
      }
      if (clutch) { res.clutchChances++; if (winners[n] === myTeam) res.clutchWins++; }
    }
  }

  window.KAnalytics = { analyze, playerOf, teamOf, totalRounds };
})();
