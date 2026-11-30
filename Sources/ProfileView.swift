import SwiftUI

enum ProfileTab: String, CaseIterable, Identifiable {
    case ozet = "Özet"
    case ajanlar = "Ajanlar"
    case silahlar = "Silahlar"
    case haritalar = "Haritalar"
    case sezonlar = "Sezonlar"
    var id: String { rawValue }
}

struct ProfileView: View {
    @EnvironmentObject var settings: AppSettings
    @StateObject private var model: ProfileModel
    @State private var tab: ProfileTab = .ozet

    init(riotID: RiotID) {
        _model = StateObject(wrappedValue: ProfileModel(riotID: riotID))
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                banner

                if let err = model.errorText {
                    errorCard(err)
                }

                if model.isLoading && model.account == nil {
                    ProgressView("Yükleniyor…").padding(.top, 40)
                }

                if model.account != nil {
                    tabBar
                    tabContent
                }
            }
            .padding()
            .frame(width: UIScreen.main.bounds.width)
            .clipped()
        }
        .background(Theme.bg.ignoresSafeArea())
        .navigationTitle(model.riotID.name)
        .navigationBarTitleDisplayMode(.inline)
        .refreshable { await model.load(api: settings.api, competitive: true) }
        .task { await model.loadIfNeeded(api: settings.api, competitive: true) }
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button { settings.toggleFavorite(model.riotID) } label: {
                    Image(systemName: settings.isFavorite(model.riotID) ? "star.fill" : "star")
                        .foregroundColor(Theme.gold)
                }
            }
        }
    }

    @ViewBuilder
    private var tabContent: some View {
        switch tab {
        case .ozet: summaryTab
        case .ajanlar: AgentsTab(agents: model.analytics.agents)
        case .silahlar: WeaponsTab(analytics: model.analytics)
        case .haritalar: MapsTab(maps: model.analytics.maps)
        case .sezonlar: SeasonsTab(mmr: model.mmr)
        }
    }

    // MARK: Sekme çubuğu

    private var tabBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(ProfileTab.allCases) { t in
                    Button { tab = t } label: {
                        Text(t.rawValue)
                            .font(.subheadline.bold())
                            .padding(.horizontal, 14).padding(.vertical, 8)
                            .background(tab == t ? Theme.accent : Theme.card)
                            .foregroundColor(tab == t ? .white : Theme.muted)
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    // MARK: Banner

    private var banner: some View {
        ZStack(alignment: .bottomLeading) {
            Color.clear
                .frame(maxWidth: .infinity)
                .frame(height: 130)
                .overlay(RemoteImage(url: Assets.cardWide(model.account?.card), contentMode: .fill))
                .clipped()
                .overlay(LinearGradient(colors: [.clear, Theme.bg.opacity(0.95)],
                                        startPoint: .top, endPoint: .bottom))

            VStack(alignment: .leading, spacing: 4) {
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text(model.account?.name ?? model.riotID.name)
                        .font(.title2.weight(.heavy))
                    Text("#\(model.account?.tag ?? model.riotID.tag)")
                        .font(.headline)
                        .foregroundColor(Theme.muted)
                }
                HStack(spacing: 8) {
                    if let lvl = model.account?.account_level { pill("Seviye \(lvl)") }
                    if let r = model.account?.region { pill(r.uppercased()) }
                    if settings.myID?.id == model.riotID.id { pill("Sen", color: Theme.accent) }
                }
            }
            .padding(14)
        }
        .frame(maxWidth: .infinity)
        .background(Theme.card)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    // MARK: Özet sekmesi

    private var summaryTab: some View {
        VStack(spacing: 14) {
            RankCard(mmr: model.mmr)
            statsGrid
            MatesCard(title: "BİRLİKTE OYNADIKLARIN", mates: model.analytics.teammates)
            MatesCard(title: "KARŞINA ÇIKANLAR", mates: model.analytics.enemies)
            matchList
        }
    }

    private var statsGrid: some View {
        let a = model.analytics
        let s = a.summary
        let kda = s.deaths == 0 ? Double(s.kills + s.assists) : Double(s.kills + s.assists) / Double(s.deaths)

        return VStack(alignment: .leading, spacing: 10) {
            Text("SON \(s.games) REKABETÇİ MAÇ · \(s.wins)G \(s.games - s.wins)M")
                .font(.caption2.weight(.heavy))
                .foregroundColor(Theme.muted)
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 3), spacing: 10) {
                Group {
                StatTile(title: "Kazanma", value: "%\(s.winRate.f(0))", color: s.winRate >= 50 ? Theme.win : Theme.loss)
                StatTile(title: "K/D", value: s.kd.f(2), color: s.kd >= 1 ? Theme.win : Theme.loss)
                StatTile(title: "KDA", value: kda.f(2))
                StatTile(title: "HS%", value: "%\(s.hsPercent.f(1))")
                StatTile(title: "ACS", value: s.acs.f(0))
                StatTile(title: "ADR", value: s.adr.f(0))
                }
                Group {
                StatTile(title: "İlk Kan", value: "\(a.firstBloods)", color: Theme.win)
                StatTile(title: "İlk Ölüm", value: "\(a.firstDeaths)", color: Theme.loss)
                StatTile(title: "Clutch", value: "\(a.clutchWins)/\(a.clutchChances)", color: Theme.gold)
                StatTile(title: "K / Ö / A", value: "\(s.kills)/\(s.deaths)/\(s.assists)")
                StatTile(title: "4K", value: "\(a.fourKills)")
                StatTile(title: "ACE", value: "\(a.aces)", color: Theme.gold)
                }
            }
        }
        .card()
    }

    private var matchList: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("MAÇ GEÇMİŞİ").font(.caption2.weight(.heavy)).foregroundColor(Theme.muted)
            if model.matches.isEmpty && !model.isLoading {
                Text("Rekabetçi maç bulunamadı.").foregroundColor(Theme.muted).padding(.vertical)
            }
            ForEach(model.matches) { m in
                NavigationLink(value: MatchLink(match: m, puuid: model.account?.puuid)) {
                    MatchRow(match: m, puuid: model.account?.puuid)
                }
                .buttonStyle(.plain)
            }
            if model.canLoadMore && !model.matches.isEmpty {
                Button {
                    Task { await model.loadMore(api: settings.api, competitive: true) }
                } label: {
                    HStack {
                        if model.isLoadingMore { ProgressView() }
                        Text(model.isLoadingMore ? "Yükleniyor…" : "10 maç daha yükle").bold()
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(Theme.card)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                .buttonStyle(.plain)
                .disabled(model.isLoadingMore)
            }
        }
    }

    // MARK: Yardımcılar

    private func pill(_ t: String, color: Color = .white.opacity(0.12)) -> some View {
        Text(t)
            .font(.caption.bold())
            .padding(.horizontal, 8).padding(.vertical, 3)
            .background(color)
            .clipShape(Capsule())
    }

    private func errorCard(_ text: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: "exclamationmark.triangle.fill").foregroundColor(Theme.loss)
            Text(text).font(.subheadline)
            Spacer()
            Button("Tekrar") {
                Task { await model.load(api: settings.api, competitive: true) }
            }
            .font(.caption.bold())
        }
        .card()
    }
}

// MARK: - Ortak parçalar

struct StatTile: View {
    let title: String
    let value: String
    var color: Color = .white

    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(.headline, design: .rounded).weight(.bold))
                .foregroundColor(color)
                .minimumScaleFactor(0.6)
                .lineLimit(1)
            Text(title).font(.caption2).foregroundColor(Theme.muted)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(Theme.cardHi)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

struct SectionTitle: View {
    let text: String
    var body: some View {
        Text(text)
            .font(.caption2.weight(.heavy))
            .foregroundColor(Theme.muted)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct EmptyNote: View {
    let text: String
    var body: some View {
        Text(text)
            .font(.subheadline)
            .foregroundColor(Theme.muted)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 24)
            .card()
    }
}

// MARK: - Rank kartı

struct RankCard: View {
    let mmr: MMRData?

    var body: some View {
        let cur = mmr?.current
        let tierId = cur?.tier?.id ?? 0
        let rr = cur?.rr ?? 0

        HStack(spacing: 16) {
            Group {
                if tierId > 0 {
                    RemoteImage(url: Assets.rankIcon(tierId))
                } else {
                    Image(systemName: "questionmark.circle")
                        .font(.system(size: 40))
                        .foregroundColor(Theme.muted)
                }
            }
            .frame(width: 72, height: 72)

            VStack(alignment: .leading, spacing: 6) {
                Text("GÜNCEL RANK").font(.caption2.weight(.heavy)).foregroundColor(Theme.muted)
                Text(tierId > 0 ? (cur?.tier?.name ?? "-") : "Derecesiz")
                    .font(.title3.weight(.bold))

                if tierId > 0 {
                    ProgressView(value: Double(min(rr, 100)), total: 100)
                        .tint(Theme.accent)
                    rrLine(cur)
                } else if let need = cur?.games_needed_for_rating, need > 0 {
                    Text("Rank için \(need) maç daha").font(.caption).foregroundColor(Theme.muted)
                }

                if let peak = mmr?.peak, let pid = peak.tier?.id, pid > 0 {
                    HStack(spacing: 4) {
                        RemoteImage(url: Assets.rankIcon(pid)).frame(width: 18, height: 18)
                        Text("En yüksek: \(peak.tier?.name ?? "")")
                        if let s = peak.season?.short { Text("(\(s.uppercased()))") }
                    }
                    .font(.caption)
                    .foregroundColor(Theme.muted)
                }
            }
            Spacer(minLength: 0)
        }
        .card()
    }

    private func rrLine(_ cur: MMRData.Current?) -> some View {
        HStack {
            Text("\(cur?.rr ?? 0) RR").font(.caption.bold())
            if let ch = cur?.last_change {
                Text(ch >= 0 ? "+\(ch)" : "\(ch)")
                    .font(.caption.bold())
                    .foregroundColor(ch >= 0 ? Theme.win : Theme.loss)
            }
            if let lb = cur?.leaderboard_placement?.rank {
                Text("· #\(lb)").font(.caption.bold()).foregroundColor(Theme.gold)
            }
            Spacer()
        }
    }
}

// MARK: - Birlikte / karşı oynananlar

struct MatesCard: View {
    let title: String
    let mates: [MateStat]

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionTitle(text: title)
            if mates.isEmpty {
                Text("Son maçlarda tekrar denk geldiğin oyuncu yok.")
                    .font(.caption)
                    .foregroundColor(Theme.muted)
            }
            ForEach(mates) { m in
                row(m)
            }
        }
        .card()
    }

    @ViewBuilder
    private func row(_ m: MateStat) -> some View {
        let content = HStack {
            Text(m.name).font(.subheadline.bold()).lineLimit(1)
            Text("#\(m.tag)").font(.caption).foregroundColor(Theme.muted).lineLimit(1)
            Spacer()
            Text("\(m.games) maç").font(.caption).foregroundColor(Theme.muted)
            Text("\(m.wins)G \(m.games - m.wins)M")
                .font(.caption.bold())
                .foregroundColor(m.winRate >= 50 ? Theme.win : Theme.loss)
                .frame(width: 60, alignment: .trailing)
        }
        .padding(.vertical, 4)
        .contentShape(Rectangle())

        if let id = m.riotID {
            NavigationLink(value: id) { content }.buttonStyle(.plain)
        } else {
            content
        }
    }
}

// MARK: - Ajanlar sekmesi

struct AgentsTab: View {
    let agents: [GroupStat]

    var body: some View {
        VStack(spacing: 8) {
            if agents.isEmpty { EmptyNote(text: "Ajan verisi yok.") }
            ForEach(agents) { a in
                HStack(spacing: 12) {
                    RemoteImage(url: a.iconURL)
                        .frame(width: 46, height: 46)
                        .background(Theme.cardHi)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                    VStack(alignment: .leading, spacing: 3) {
                        Text(a.name).font(.subheadline.bold())
                        Text("\(a.games) maç · \(a.wins)G \(a.losses)M")
                            .font(.caption).foregroundColor(Theme.muted)
                    }
                    Spacer()
                    miniStat("%\(a.winRate.f(0))", "Kazanma", a.winRate >= 50 ? Theme.win : Theme.loss)
                    miniStat(a.kd.f(2), "K/D", .white)
                    miniStat(a.acs.f(0), "ACS", .white)
                    miniStat("%\(a.hs.f(0))", "HS", .white)
                }
                .card()
            }
        }
    }
}

func miniStat(_ value: String, _ title: String, _ color: Color) -> some View {
    VStack(spacing: 2) {
        Text(value).font(.caption.bold()).foregroundColor(color).lineLimit(1).minimumScaleFactor(0.7)
        Text(title).font(.system(size: 9)).foregroundColor(Theme.muted)
    }
    .frame(width: 44)
}

// MARK: - Silahlar sekmesi

struct WeaponsTab: View {
    let analytics: ProfileAnalytics

    var body: some View {
        let total = max(1, analytics.totalWeaponKills)
        VStack(spacing: 8) {
            if analytics.weapons.isEmpty { EmptyNote(text: "Silah verisi yok.") }
            ForEach(analytics.weapons) { w in
                let pct = Double(w.kills) / Double(total)
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 12) {
                        Group {
                            if w.iconURL != nil {
                                RemoteImage(url: w.iconURL)
                            } else {
                                Image(systemName: "sparkles").foregroundColor(Theme.gold)
                            }
                        }
                        .frame(width: 90, height: 32)

                        VStack(alignment: .leading, spacing: 2) {
                            Text(w.name).font(.subheadline.bold())
                            Text(w.isAbility ? "Yetenek / diğer" : "Silah")
                                .font(.caption2).foregroundColor(Theme.muted)
                        }
                        Spacer()
                        VStack(alignment: .trailing, spacing: 2) {
                            Text("\(w.kills) kill").font(.subheadline.bold())
                            Text("%\((pct * 100).f(1))").font(.caption2).foregroundColor(Theme.muted)
                        }
                    }
                    ProgressView(value: pct).tint(Theme.accent)
                }
                .card()
            }
        }
    }
}

// MARK: - Haritalar sekmesi

struct MapsTab: View {
    let maps: [GroupStat]

    var body: some View {
        VStack(spacing: 10) {
            if maps.isEmpty { EmptyNote(text: "Harita verisi yok.") }
            ForEach(maps) { m in
                ZStack(alignment: .leading) {
                    Color.clear
                        .frame(maxWidth: .infinity)
                        .frame(height: 76)
                        .overlay(RemoteImage(url: m.iconURL, contentMode: .fill))
                        .clipped()
                        .overlay(LinearGradient(colors: [Theme.bg.opacity(0.95), Theme.bg.opacity(0.35)],
                                                startPoint: .leading, endPoint: .trailing))
                    HStack {
                        VStack(alignment: .leading, spacing: 3) {
                            Text(m.name.uppercased()).font(.headline.weight(.heavy))
                            Text("\(m.games) maç · \(m.wins)G \(m.losses)M")
                                .font(.caption).foregroundColor(Theme.muted)
                        }
                        Spacer()
                        miniStat("%\(m.winRate.f(0))", "Kazanma", m.winRate >= 50 ? Theme.win : Theme.loss)
                        miniStat(m.kd.f(2), "K/D", .white)
                        miniStat(m.acs.f(0), "ACS", .white)
                    }
                    .padding(.horizontal, 14)
                }
                .frame(height: 76)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
        }
    }
}

// MARK: - Sezonlar sekmesi

struct SeasonsTab: View {
    let mmr: MMRData?

    var body: some View {
        let seasons = (mmr?.seasonal ?? []).filter { ($0.games ?? 0) > 0 }.reversed()
        VStack(spacing: 8) {
            RankCard(mmr: mmr)
            SectionTitle(text: "SEZON / ACT GEÇMİŞİ").padding(.top, 4)
            if seasons.isEmpty { EmptyNote(text: "Sezon geçmişi yok.") }
            ForEach(Array(seasons)) { s in
                let games = s.games ?? 0
                let wins = s.wins ?? 0
                let wr = games == 0 ? 0 : Double(wins) / Double(games) * 100
                HStack(spacing: 12) {
                    RemoteImage(url: Assets.rankIcon(s.end_tier?.id))
                        .frame(width: 44, height: 44)
                    VStack(alignment: .leading, spacing: 3) {
                        Text((s.season?.short ?? "?").uppercased())
                            .font(.caption.weight(.heavy)).foregroundColor(Theme.muted)
                        Text(s.end_tier?.name ?? "Derecesiz").font(.subheadline.bold())
                        if let rr = s.end_rr { Text("\(rr) RR").font(.caption2).foregroundColor(Theme.muted) }
                    }
                    Spacer()
                    miniStat("\(wins)/\(games)", "Galibiyet", .white)
                    miniStat("%\(wr.f(0))", "Kazanma", wr >= 50 ? Theme.win : Theme.loss)
                }
                .card()
            }
        }
    }
}

// MARK: - Maç satırı

/// Navigasyon için maç + odak oyuncu
struct MatchLink: Hashable {
    let match: Match
    let puuid: String?

    static func == (a: MatchLink, b: MatchLink) -> Bool { a.match.id == b.match.id && a.puuid == b.puuid }
    func hash(into h: inout Hasher) { h.combine(match.id); h.combine(puuid) }
}

struct MatchRow: View {
    let match: Match
    let puuid: String?

    var body: some View {
        let p = match.player(puuid: puuid)
        let team = match.team(of: p)
        let won = team?.won == true
        let s = p?.stats
        let acs = Double(s?.score ?? 0) / Double(match.totalRounds)

        HStack(spacing: 12) {
            Rectangle()
                .fill(won ? Theme.win : Theme.loss)
                .frame(width: 4)

            RemoteImage(url: Assets.agentIcon(p?.agent?.id))
                .frame(width: 44, height: 44)
                .background(Theme.cardHi)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

            VStack(alignment: .leading, spacing: 3) {
                Text(match.metadata.map?.name ?? "Harita").font(.subheadline.bold())
                Text(p?.agent?.name ?? "")
                    .font(.caption).foregroundColor(Theme.muted)
                if let d = match.startDate {
                    Text(d, style: .relative).font(.caption2).foregroundColor(Theme.muted)
                    + Text(" önce").font(.caption2).foregroundColor(Theme.muted)
                }
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 3) {
                Text("\(team?.rounds?.won ?? 0) - \(team?.rounds?.lost ?? 0)")
                    .font(.system(.headline, design: .rounded).weight(.heavy))
                    .foregroundColor(won ? Theme.win : Theme.loss)
                Text("\(s?.kills ?? 0)/\(s?.deaths ?? 0)/\(s?.assists ?? 0)")
                    .font(.caption.bold())
                Text("ACS \(acs.f(0))").font(.caption2).foregroundColor(Theme.muted)
            }
            .padding(.trailing, 12)
        }
        .frame(height: 68)
        .background(Theme.card)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}
