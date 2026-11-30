import Foundation

/// Ajan / harita bazında toplu istatistik
struct GroupStat: Identifiable {
    let id: String
    var name: String
    var iconURL: URL?
    var games = 0
    var wins = 0
    var kills = 0
    var deaths = 0
    var assists = 0
    var score = 0
    var rounds = 0
    var headshots = 0
    var shots = 0
    var damage = 0

    var losses: Int { games - wins }
    var winRate: Double { games == 0 ? 0 : Double(wins) / Double(games) * 100 }
    var kd: Double { deaths == 0 ? Double(kills) : Double(kills) / Double(deaths) }
    var acs: Double { rounds == 0 ? 0 : Double(score) / Double(rounds) }
    var adr: Double { rounds == 0 ? 0 : Double(damage) / Double(rounds) }
    var hs: Double { shots == 0 ? 0 : Double(headshots) / Double(shots) * 100 }

    mutating func add(_ s: Match.Stats?, won: Bool, rounds r: Int) {
        games += 1
        if won { wins += 1 }
        kills += s?.kills ?? 0
        deaths += s?.deaths ?? 0
        assists += s?.assists ?? 0
        score += s?.score ?? 0
        damage += s?.damage?.dealt ?? 0
        headshots += s?.headshots ?? 0
        shots += (s?.headshots ?? 0) + (s?.bodyshots ?? 0) + (s?.legshots ?? 0)
        rounds += r
    }
}

struct WeaponStat: Identifiable {
    let id: String
    var name: String
    var iconURL: URL?
    var isAbility: Bool
    var kills = 0
}

/// Birlikte / karşı oynanan oyuncu
struct MateStat: Identifiable {
    let id: String
    var name: String
    var tag: String
    var games = 0
    var wins = 0
    var winRate: Double { games == 0 ? 0 : Double(wins) / Double(games) * 100 }
    var riotID: RiotID? { name.isEmpty || tag.isEmpty ? nil : RiotID(name: name, tag: tag) }
}

struct ProfileAnalytics {
    var summary = SummaryStats()
    var firstBloods = 0
    var firstDeaths = 0
    var clutchWins = 0
    var clutchChances = 0
    var fourKills = 0
    var aces = 0
    var agents: [GroupStat] = []
    var maps: [GroupStat] = []
    var weapons: [WeaponStat] = []
    var teammates: [MateStat] = []
    var enemies: [MateStat] = []

    var totalWeaponKills: Int { weapons.reduce(0) { $0 + $1.kills } }

    init() {}

    init(matches: [Match], puuid: String?) {
        summary = SummaryStats(matches: matches, puuid: puuid)
        guard let me = puuid else { return }

        var agentMap: [String: GroupStat] = [:]
        var mapMap: [String: GroupStat] = [:]
        var weaponMap: [String: WeaponStat] = [:]
        var mateMap: [String: MateStat] = [:]
        var enemyMap: [String: MateStat] = [:]

        for m in matches {
            guard let p = m.player(puuid: me), let myTeam = p.team_id else { continue }
            let won = m.team(of: p)?.won == true
            let r = m.totalRounds

            // Ajan
            let aKey = p.agent?.id ?? p.agent?.name ?? "?"
            var a = agentMap[aKey] ?? GroupStat(id: aKey, name: p.agent?.name ?? "?",
                                                iconURL: Assets.agentIcon(p.agent?.id))
            a.add(p.stats, won: won, rounds: r)
            agentMap[aKey] = a

            // Harita
            let mKey = m.metadata.map?.id ?? m.metadata.map?.name ?? "?"
            var mp = mapMap[mKey] ?? GroupStat(id: mKey, name: m.metadata.map?.name ?? "?",
                                               iconURL: Assets.mapImage(m.metadata.map?.id))
            mp.add(p.stats, won: won, rounds: r)
            mapMap[mKey] = mp

            // Birlikte / karşı oynananlar
            for o in m.players where o.puuid != me {
                guard let op = o.puuid else { continue }
                let same = o.team_id == myTeam
                var entry = (same ? mateMap[op] : enemyMap[op])
                    ?? MateStat(id: op, name: o.name ?? "", tag: o.tag ?? "")
                entry.games += 1
                if won { entry.wins += 1 }
                if same { mateMap[op] = entry } else { enemyMap[op] = entry }
            }

            // Silahlar
            for k in m.kills ?? [] where k.killer?.puuid == me {
                let wName = k.weapon?.name ?? "Diğer"
                let isAbility = (k.weapon?.type ?? "").lowercased() != "weapon"
                let key = k.weapon?.id ?? wName
                var w = weaponMap[key] ?? WeaponStat(id: key, name: wName,
                                                     iconURL: isAbility ? nil : Assets.weaponIcon(k.weapon?.id),
                                                     isAbility: isAbility)
                w.kills += 1
                weaponMap[key] = w
            }

            analyzeRounds(match: m, me: me, myTeam: myTeam)
        }

        agents = agentMap.values.sorted { $0.games == $1.games ? $0.kills > $1.kills : $0.games > $1.games }
        maps = mapMap.values.sorted { $0.games > $1.games }
        weapons = weaponMap.values.sorted { $0.kills > $1.kills }
        teammates = Self.topMates(mateMap)
        enemies = Self.topMates(enemyMap)
    }

    private static func topMates(_ dict: [String: MateStat]) -> [MateStat] {
        Array(dict.values.filter { $0.games >= 2 }
            .sorted { $0.games == $1.games ? $0.wins > $1.wins : $0.games > $1.games }
            .prefix(8))
    }

    /// İlk kan, ilk ölüm, clutch, 4K ve ACE hesapları
    private mutating func analyzeRounds(match m: Match, me: String, myTeam: String) {
        let kills = m.kills ?? []
        guard !kills.isEmpty else { return }

        var teamOf: [String: String] = [:]
        for pl in m.players { if let id = pl.puuid, let t = pl.team_id { teamOf[id] = t.lowercased() } }
        let mine = myTeam.lowercased()
        let allMine = Set(teamOf.filter { $0.value == mine }.map { $0.key })
        let allEnemy = Set(teamOf.filter { $0.value != mine }.map { $0.key })

        let byRound = Dictionary(grouping: kills) { $0.round ?? -1 }
        var winners: [Int: String] = [:]
        var firstBloodOf: [Int: String] = [:]
        for rd in m.rounds ?? [] {
            guard let id = rd.id else { continue }
            if let w = rd.winning_team { winners[id] = w.lowercased() }
            if let fb = rd.first_blood?.puuid { firstBloodOf[id] = fb }
        }

        for (roundNo, roundKills) in byRound {
            let ks = roundKills.sorted { ($0.time_in_round_in_ms ?? 0) < ($1.time_in_round_in_ms ?? 0) }

            // İlk kan / ilk ölüm
            let fb = firstBloodOf[roundNo] ?? ks.first?.killer?.puuid
            if fb == me { firstBloods += 1 }
            if ks.first?.victim?.puuid == me { firstDeaths += 1 }

            // Çoklu kill
            let myKills = ks.filter { $0.killer?.puuid == me && $0.victim?.puuid != me }.count
            if myKills >= 5 { aces += 1 } else if myKills == 4 { fourKills += 1 }

            // Clutch: takımında tek kalıp en az 1 rakibe karşı kalma
            var aliveMine = allMine
            var aliveEnemy = allEnemy
            var inClutch = false
            for k in ks {
                if let v = k.victim?.puuid {
                    aliveMine.remove(v)
                    aliveEnemy.remove(v)
                }
                if !inClutch, aliveMine.count == 1, aliveMine.contains(me), !aliveEnemy.isEmpty {
                    inClutch = true
                }
            }
            if inClutch {
                clutchChances += 1
                if winners[roundNo] == mine { clutchWins += 1 }
            }
        }
    }
}
