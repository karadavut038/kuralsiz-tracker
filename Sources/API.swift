import Foundation

enum TrackerError: LocalizedError {
    case missingKey
    case server(String)
    case badResponse

    var errorDescription: String? {
        switch self {
        case .missingKey: return "Ayarlar'dan HenrikDev API anahtarını gir."
        case .server(let m): return m
        case .badResponse: return "Sunucudan beklenmeyen yanıt geldi."
        }
    }
}

struct HenrikAPI {
    let apiKey: String
    private let base = "https://api.henrikdev.xyz/valorant"

    private func get<T: Decodable>(_ path: String, query: [URLQueryItem] = []) async throws -> T {
        guard !apiKey.trimmingCharacters(in: .whitespaces).isEmpty else { throw TrackerError.missingKey }
        var comps = URLComponents(string: base + path)
        if !query.isEmpty { comps?.queryItems = query }
        guard let url = comps?.url else { throw TrackerError.badResponse }

        var req = URLRequest(url: url)
        req.timeoutInterval = 20
        req.setValue(apiKey.trimmingCharacters(in: .whitespaces), forHTTPHeaderField: "Authorization")

        let (data, resp) = try await URLSession.shared.data(for: req)
        let code = (resp as? HTTPURLResponse)?.statusCode ?? 0
        let decoded = try? JSONDecoder().decode(APIResponse<T>.self, from: data)

        if code == 200, let d = decoded?.data { return d }

        let msg = decoded?.errors?.first?.message
        switch code {
        case 401, 403: throw TrackerError.server("API anahtarı geçersiz. Ayarlardan kontrol et.")
        case 404: throw TrackerError.server(msg ?? "Oyuncu bulunamadı. İsim#etiket doğru mu?")
        case 429: throw TrackerError.server("Çok fazla istek. Bir dakika sonra tekrar dene.")
        default: throw TrackerError.server(msg ?? "Hata (\(code)). Tekrar dene.")
        }
    }

    private func esc(_ s: String) -> String {
        s.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed.subtracting(CharacterSet(charactersIn: "/#?"))) ?? s
    }

    func account(name: String, tag: String) async throws -> Account {
        try await get("/v2/account/\(esc(name))/\(esc(tag))")
    }

    func mmr(region: String, name: String, tag: String) async throws -> MMRData {
        try await get("/v3/mmr/\(region)/pc/\(esc(name))/\(esc(tag))")
    }

    func matches(region: String, name: String, tag: String, mode: String?, start: Int = 0) async throws -> [Match] {
        var q = [URLQueryItem(name: "size", value: "10"), URLQueryItem(name: "start", value: String(start))]
        if let mode { q.append(URLQueryItem(name: "mode", value: mode)) }
        return try await get("/v4/matches/\(region)/pc/\(esc(name))/\(esc(tag))", query: q)
    }
}

// MARK: - Görseller (valorant-api.com, anahtar gerekmez)

enum Assets {
    static let tierSet = "03621f52-342b-cf4e-4f86-9350a49c6d04"

    static func rankIcon(_ tier: Int?) -> URL? {
        guard let t = tier, t > 0 else { return nil }
        return URL(string: "https://media.valorant-api.com/competitivetiers/\(tierSet)/\(t)/largeicon.png")
    }

    static func agentIcon(_ id: String?) -> URL? {
        guard let id, !id.isEmpty else { return nil }
        return URL(string: "https://media.valorant-api.com/agents/\(id.lowercased())/displayicon.png")
    }

    static func mapImage(_ id: String?) -> URL? {
        guard let id, !id.isEmpty else { return nil }
        return URL(string: "https://media.valorant-api.com/maps/\(id.lowercased())/listviewicon.png")
    }

    static func weaponIcon(_ id: String?) -> URL? {
        guard let id, !id.isEmpty else { return nil }
        return URL(string: "https://media.valorant-api.com/weapons/\(id.lowercased())/displayicon.png")
    }

    static func cardWide(_ id: String?) -> URL? {
        guard let id, !id.isEmpty else { return nil }
        return URL(string: "https://media.valorant-api.com/playercards/\(id.lowercased())/wideart.png")
    }
}
