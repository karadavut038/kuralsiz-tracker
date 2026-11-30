import Foundation
import SwiftUI

// MARK: - Riot ID

struct RiotID: Hashable, Codable, Identifiable {
    var name: String
    var tag: String
    var id: String { "\(name.lowercased())#\(tag.lowercased())" }
    var display: String { "\(name)#\(tag)" }

    init(name: String, tag: String) {
        self.name = name
        self.tag = tag
    }

    /// "İsim#Etiket" metninden oluşturur
    init?(_ text: String) {
        let parts = text.split(separator: "#", maxSplits: 1).map {
            $0.trimmingCharacters(in: .whitespaces)
        }
        guard parts.count == 2, !parts[0].isEmpty, !parts[1].isEmpty else { return nil }
        name = parts[0]
        tag = parts[1]
    }
}

// MARK: - Uygulama ayarları (kalıcı)

@MainActor
final class AppSettings: ObservableObject {
    private let d = UserDefaults.standard

    @Published var apiKey: String {
        didSet { d.set(apiKey, forKey: "apiKey") }
    }
    @Published var myID: RiotID? {
        didSet { save(myID, "myID") }
    }
    @Published var recents: [RiotID] {
        didSet { save(recents, "recents") }
    }
    @Published var favorites: [RiotID] {
        didSet { save(favorites, "favorites") }
    }
    @Published var onlyCompetitive: Bool {
        didSet { d.set(onlyCompetitive, forKey: "onlyCompetitive") }
    }

    init() {
        apiKey = d.string(forKey: "apiKey") ?? ""
        onlyCompetitive = true
        myID = Self.load("myID") ?? RiotID(name: "Sleeper", tag: "BJK")
        recents = Self.load("recents") ?? []
        favorites = Self.load("favorites") ?? []
    }

    var api: HenrikAPI { HenrikAPI(apiKey: apiKey) }

    func addRecent(_ id: RiotID) {
        recents.removeAll { $0.id == id.id }
        recents.insert(id, at: 0)
        if recents.count > 15 { recents = Array(recents.prefix(15)) }
    }

    func isFavorite(_ id: RiotID) -> Bool { favorites.contains { $0.id == id.id } }

    func toggleFavorite(_ id: RiotID) {
        if isFavorite(id) { favorites.removeAll { $0.id == id.id } }
        else { favorites.insert(id, at: 0) }
    }

    private func save<T: Encodable>(_ v: T, _ key: String) {
        d.set(try? JSONEncoder().encode(v), forKey: key)
    }

    private static func load<T: Decodable>(_ key: String) -> T? {
        guard let data = UserDefaults.standard.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(T.self, from: data)
    }
}

// MARK: - Tek bir oyuncunun profil verisi

@MainActor
final class ProfileModel: ObservableObject {
    let riotID: RiotID

    @Published var account: Account?
    @Published var mmr: MMRData?
    @Published var matches: [Match] = []
    @Published var analytics = ProfileAnalytics()
    @Published var isLoading = false
    @Published var isLoadingMore = false
    @Published var canLoadMore = true
    @Published var errorText: String?
    private var loadedOnce = false
    private var region = "eu"

    init(riotID: RiotID) { self.riotID = riotID }

    func loadIfNeeded(api: HenrikAPI, competitive: Bool) async {
        guard !loadedOnce else { return }
        await load(api: api, competitive: competitive)
    }

    /// Hesap + rank + ilk 20 rekabetçi maç
    func load(api: HenrikAPI, competitive: Bool) async {
        isLoading = true
        errorText = nil
        defer { isLoading = false; loadedOnce = true }

        do {
            let acc = try await api.account(name: riotID.name, tag: riotID.tag)
            account = acc
            region = (acc.region ?? "eu").lowercased()
            let mode: String? = competitive ? "competitive" : nil

            async let m = api.mmr(region: region, name: riotID.name, tag: riotID.tag)
            async let p1 = api.matches(region: region, name: riotID.name, tag: riotID.tag, mode: mode, start: 0)
            async let p2 = api.matches(region: region, name: riotID.name, tag: riotID.tag, mode: mode, start: 10)

            mmr = try? await m
            let first = try await p1
            let second = (try? await p2) ?? []
            matches = dedupe(first + second)
            canLoadMore = second.count == 10
            recompute()
        } catch {
            errorText = error.localizedDescription
        }
    }

    /// 10 maç daha getirir
    func loadMore(api: HenrikAPI, competitive: Bool) async {
        guard !isLoadingMore, canLoadMore else { return }
        isLoadingMore = true
        defer { isLoadingMore = false }
        do {
            let more = try await api.matches(region: region, name: riotID.name, tag: riotID.tag,
                                             mode: competitive ? "competitive" : nil,
                                             start: matches.count)
            canLoadMore = more.count == 10
            matches = dedupe(matches + more)
            recompute()
        } catch {
            errorText = error.localizedDescription
        }
    }

    private func recompute() {
        analytics = ProfileAnalytics(matches: matches, puuid: account?.puuid)
    }

    private func dedupe(_ list: [Match]) -> [Match] {
        var seen = Set<String>()
        return list.filter { seen.insert($0.id).inserted }
    }
}
