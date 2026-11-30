import Foundation

// MARK: - Genel yanıt

struct APIResponse<T: Decodable>: Decodable {
    let status: Int?
    let data: T?
    let errors: [APIError]?
}

struct APIError: Decodable {
    let message: String?
    let code: Int?
    let details: String?
}

struct NamedID: Decodable, Hashable {
    let id: String?
    let name: String?
}

struct TierRef: Decodable, Hashable {
    let id: Int?
    let name: String?
}

struct SeasonRef: Decodable, Hashable {
    let id: String?
    let short: String?
}

// MARK: - Hesap (v2)

struct Account: Decodable {
    let puuid: String?
    let region: String?
    let account_level: Int?
    let name: String?
    let tag: String?
    let card: String?
    let title: String?
}

// MARK: - Rank (MMR v3)

struct MMRData: Decodable {
    let peak: Peak?
    let current: Current?
    let seasonal: [Seasonal]?

    struct Peak: Decodable {
        let season: SeasonRef?
        let tier: TierRef?
        let rr: Int?
    }

    struct Current: Decodable {
        let tier: TierRef?
        let rr: Int?
        let last_change: Int?
        let elo: Int?
        let games_needed_for_rating: Int?
        let leaderboard_placement: Leaderboard?
    }

    struct Leaderboard: Decodable {
        let rank: Int?
    }

    struct Seasonal: Decodable, Identifiable {
        var id: String { season?.id ?? season?.short ?? UUID().uuidString }
        let season: SeasonRef?
        let wins: Int?
        let games: Int?
        let end_tier: TierRef?
        let end_rr: Int?
    }
}

// MARK: - Maçlar (v4)

struct Match: Decodable, Identifiable {
    var id: String { metadata.match_id ?? UUID().uuidString }
    let metadata: Metadata
    let players: [Player]
    let teams: [Team]
    let kills: [Kill]?
    let rounds: [Round]?

    struct RoundPlayer: Decodable {
        let puuid: String?
        let name: String?
        let tag: String?
        let team: String?
    }

    struct WeaponRef: Decodable {
        let id: String?
        let name: String?
        let type: String?
    }

    struct Kill: Decodable {
        let round: Int?
        let time_in_round_in_ms: Int?
        let killer: RoundPlayer?
        let victim: RoundPlayer?
        let weapon: WeaponRef?
    }

    struct Round: Decodable {
        let id: Int?
        let winning_team: String?
        let first_blood: RoundPlayer?
    }

    struct Metadata: Decodable {
        let match_id: String?
        let map: NamedID?
        let queue: Queue?
        let started_at: String?
        let game_length_in_ms: Int?
    }

    struct Queue: Decodable {
        let id: String?
        let name: String?
        let mode_type: String?
    }

    struct Player: Decodable, Identifiable {
        var id: String { puuid ?? (name ?? "") + (tag ?? "") }
        let puuid: String?
        let name: String?
        let tag: String?
        let team_id: String?
        let agent: NamedID?
        let stats: Stats?
        let tier: TierRef?
    }

    struct Stats: Decodable {
        let score: Int?
        let kills: Int?
        let deaths: Int?
        let assists: Int?
        let headshots: Int?
        let bodyshots: Int?
        let legshots: Int?
        let damage: Damage?
    }

    struct Damage: Decodable {
        let dealt: Int?
        let received: Int?
    }

    struct Team: Decodable {
        let team_id: String?
        let rounds: Rounds?
        let won: Bool?
    }

    struct Rounds: Decodable {
        let won: Int?
        let lost: Int?
    }

    // Yardımcılar
    var totalRounds: Int {
        let r = teams.first?.rounds
        return max(1, (r?.won ?? 0) + (r?.lost ?? 0))
    }

    func player(puuid: String?) -> Player? {
        guard let puuid else { return nil }
        return players.first { $0.puuid == puuid }
    }

    func team(of player: Player?) -> Team? {
        guard let tid = player?.team_id else { return nil }
        return teams.first { $0.team_id == tid }
    }

    var startDate: Date? {
        guard let s = metadata.started_at else { return nil }
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let d = f.date(from: s) { return d }
        f.formatOptions = [.withInternetDateTime]
        return f.date(from: s)
    }
}

// MARK: - Özet istatistik

struct SummaryStats {
    var games = 0
    var wins = 0
    var kills = 0
    var deaths = 0
    var assists = 0
    var headshots = 0
    var totalShots = 0
    var score = 0
    var damage = 0
    var rounds = 0

    var winRate: Double { games == 0 ? 0 : Double(wins) / Double(games) * 100 }
    var kd: Double { deaths == 0 ? Double(kills) : Double(kills) / Double(deaths) }
    var hsPercent: Double { totalShots == 0 ? 0 : Double(headshots) / Double(totalShots) * 100 }
    var acs: Double { rounds == 0 ? 0 : Double(score) / Double(rounds) }
    var adr: Double { rounds == 0 ? 0 : Double(damage) / Double(rounds) }

    init() {}

    init(matches: [Match], puuid: String?) {
        for m in matches {
            guard let p = m.player(puuid: puuid), let s = p.stats else { continue }
            games += 1
            if m.team(of: p)?.won == true { wins += 1 }
            kills += s.kills ?? 0
            deaths += s.deaths ?? 0
            assists += s.assists ?? 0
            headshots += s.headshots ?? 0
            totalShots += (s.headshots ?? 0) + (s.bodyshots ?? 0) + (s.legshots ?? 0)
            score += s.score ?? 0
            damage += s.damage?.dealt ?? 0
            rounds += m.totalRounds
        }
    }
}
