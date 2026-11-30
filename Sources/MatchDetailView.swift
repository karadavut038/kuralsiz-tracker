import SwiftUI

struct MatchDetailView: View {
    @EnvironmentObject var settings: AppSettings
    let match: Match
    let focusPuuid: String?

    var body: some View {
        let me = match.player(puuid: focusPuuid)
        let myTeam = match.team(of: me)
        let teamIds = orderedTeamIds(first: myTeam?.team_id)

        ScrollView {
            VStack(spacing: 14) {
                header(myTeam: myTeam)

                Text("Oyuncuya dokun → profilini aç")
                    .font(.caption)
                    .foregroundColor(Theme.muted)
                    .frame(maxWidth: .infinity, alignment: .leading)

                ForEach(teamIds, id: \.self) { tid in
                    teamBoard(teamId: tid)
                }
            }
            .padding()
            .frame(width: UIScreen.main.bounds.width)
            .clipped()
        }
        .background(Theme.bg.ignoresSafeArea())
        .navigationTitle(match.metadata.map?.name ?? "Maç")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func orderedTeamIds(first: String?) -> [String] {
        var ids = match.teams.compactMap { $0.team_id }
        if ids.isEmpty { ids = Array(Set(match.players.compactMap { $0.team_id })).sorted() }
        if let first, let i = ids.firstIndex(of: first) {
            ids.remove(at: i)
            ids.insert(first, at: 0)
        }
        return ids
    }

    private func header(myTeam: Match.Team?) -> some View {
        let won = myTeam?.won == true
        return ZStack {
            Color.clear
                .frame(maxWidth: .infinity)
                .frame(height: 120)
                .overlay(RemoteImage(url: Assets.mapImage(match.metadata.map?.id), contentMode: .fill))
                .clipped()
                .overlay(Color.black.opacity(0.5))

            VStack(spacing: 4) {
                Text(myTeam == nil ? "MAÇ" : (won ? "ZAFER" : "MAĞLUBİYET"))
                    .font(.caption.weight(.heavy))
                    .foregroundColor(myTeam == nil ? .white : (won ? Theme.win : Theme.loss))
                Text("\(myTeam?.rounds?.won ?? 0) : \(myTeam?.rounds?.lost ?? 0)")
                    .font(.system(size: 40, weight: .black, design: .rounded))
                HStack(spacing: 6) {
                    Text(turkishMode(match.metadata.queue?.mode_type ?? match.metadata.queue?.id))
                    if let ms = match.metadata.game_length_in_ms {
                        Text("· \(ms / 60000) dk")
                    }
                }
                .font(.caption)
                .foregroundColor(Theme.muted)
            }
        }
        .frame(maxWidth: .infinity)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private func teamBoard(teamId: String) -> some View {
        let team = match.teams.first { $0.team_id == teamId }
        let players = match.players
            .filter { $0.team_id == teamId }
            .sorted { ($0.stats?.score ?? 0) > ($1.stats?.score ?? 0) }
        let won = team?.won == true

        return VStack(spacing: 0) {
            HStack {
                Text(teamName(teamId)).font(.caption.weight(.heavy))
                Spacer()
                Text("\(team?.rounds?.won ?? 0)")
                    .font(.headline.weight(.heavy))
                    .foregroundColor(won ? Theme.win : Theme.loss)
            }
            .padding(.horizontal, 12).padding(.vertical, 8)
            .background((won ? Theme.win : Theme.loss).opacity(0.15))

            HStack {
                Text("OYUNCU").frame(maxWidth: .infinity, alignment: .leading)
                Text("ACS").frame(width: 40)
                Text("K/Ö/A").frame(width: 66)
                Text("HS%").frame(width: 38)
            }
            .font(.caption2.weight(.heavy))
            .foregroundColor(Theme.muted)
            .padding(.horizontal, 12).padding(.vertical, 6)

            ForEach(players) { p in
                playerRow(p)
                Divider().opacity(0.15)
            }
        }
        .background(Theme.card)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private func teamName(_ id: String) -> String {
        switch id.lowercased() {
        case "red": return "KIRMIZI TAKIM"
        case "blue": return "MAVİ TAKIM"
        default: return id.uppercased()
        }
    }

    @ViewBuilder
    private func playerRow(_ p: Match.Player) -> some View {
        let s = p.stats
        let acs = Double(s?.score ?? 0) / Double(match.totalRounds)
        let shots = (s?.headshots ?? 0) + (s?.bodyshots ?? 0) + (s?.legshots ?? 0)
        let hs = shots == 0 ? 0 : Double(s?.headshots ?? 0) / Double(shots) * 100
        let isFocus = p.puuid != nil && p.puuid == focusPuuid

        let content = HStack(spacing: 8) {
            RemoteImage(url: Assets.agentIcon(p.agent?.id))
                .frame(width: 30, height: 30)
                .clipShape(RoundedRectangle(cornerRadius: 6))

            VStack(alignment: .leading, spacing: 1) {
                Text(p.name ?? "?").font(.caption.bold()).lineLimit(1)
                HStack(spacing: 3) {
                    if let t = p.tier?.id, t > 0 {
                        RemoteImage(url: Assets.rankIcon(t)).frame(width: 12, height: 12)
                    }
                    Text("#\(p.tag ?? "")").font(.caption2).foregroundColor(Theme.muted).lineLimit(1)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Text(acs.f(0)).frame(width: 40)
            Text("\(s?.kills ?? 0)/\(s?.deaths ?? 0)/\(s?.assists ?? 0)").frame(width: 66)
            Text(hs.f(0)).frame(width: 38)
        }
        .font(.caption.monospacedDigit())
        .padding(.horizontal, 12).padding(.vertical, 8)
        .background(isFocus ? Theme.accent.opacity(0.18) : Color.clear)
        .contentShape(Rectangle())

        if let name = p.name, let tag = p.tag, !name.isEmpty, !tag.isEmpty {
            NavigationLink(value: RiotID(name: name, tag: tag)) { content }
                .buttonStyle(.plain)
                .simultaneousGesture(TapGesture().onEnded {
                    settings.addRecent(RiotID(name: name, tag: tag))
                })
        } else {
            content
        }
    }
}
