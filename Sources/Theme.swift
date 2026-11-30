import SwiftUI

enum Theme {
    static let bg = Color(red: 0.06, green: 0.07, blue: 0.09)
    static let card = Color(red: 0.11, green: 0.12, blue: 0.15)
    static let cardHi = Color(red: 0.15, green: 0.16, blue: 0.20)
    static let accent = Color(red: 1.0, green: 0.27, blue: 0.33)
    static let gold = Color(red: 1.0, green: 0.78, blue: 0.30)
    static let win = Color(red: 0.25, green: 0.85, blue: 0.62)
    static let loss = Color(red: 1.0, green: 0.35, blue: 0.40)
    static let muted = Color.white.opacity(0.55)
}

struct CardStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(16)
            .background(Theme.card)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(Color.white.opacity(0.06), lineWidth: 1)
            )
    }
}

extension View {
    func card() -> some View { modifier(CardStyle()) }
}

struct RemoteImage: View {
    let url: URL?
    var contentMode: ContentMode = .fit

    var body: some View {
        AsyncImage(url: url) { phase in
            if let img = phase.image {
                img.resizable().aspectRatio(contentMode: contentMode)
            } else {
                Color.white.opacity(0.05)
            }
        }
    }
}

extension Double {
    func f(_ digits: Int = 1) -> String { String(format: "%.\(digits)f", self) }
}

func turkishMode(_ m: String?) -> String {
    switch (m ?? "").lowercased() {
    case "competitive": return "Rekabetçi"
    case "unrated": return "Derecesiz"
    case "swiftplay": return "Tam Gaz"
    case "spikerush": return "Spike Rush"
    case "deathmatch": return "Ölüm Maçı"
    case "teamdeathmatch", "hurm": return "Takım Ölüm Maçı"
    case "premier": return "Premier"
    case "custom": return "Özel"
    default: return (m ?? "Maç").capitalized
    }
}
