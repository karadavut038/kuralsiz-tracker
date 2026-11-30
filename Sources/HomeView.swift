import SwiftUI

struct HomeView: View {
    @EnvironmentObject var settings: AppSettings
    @State private var query = ""
    @State private var path = NavigationPath()
    @State private var showSettings = false
    @State private var inputError: String?

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    header
                    searchBox

                    if settings.apiKey.isEmpty {
                        keyWarning
                    }

                    if let me = settings.myID {
                        section("Benim Profilim") {
                            row(me, icon: "person.crop.circle.fill", color: Theme.accent)
                        }
                    } else {
                        Button { showSettings = true } label: {
                            Label("Kendi Riot ID'ni ekle", systemImage: "person.badge.plus")
                                .frame(maxWidth: .infinity)
                                .card()
                        }
                    }

                    if !settings.favorites.isEmpty {
                        section("Favoriler") {
                            ForEach(settings.favorites) { row($0, icon: "star.fill", color: Theme.gold) }
                        }
                    }

                    if !settings.recents.isEmpty {
                        section("Son Arananlar", trailing: {
                            Button("Temizle") { settings.recents.removeAll() }
                                .font(.caption.bold())
                        }) {
                            ForEach(settings.recents) { row($0, icon: "clock.arrow.circlepath", color: Theme.muted) }
                        }
                    }
                }
                .padding()
                .frame(width: UIScreen.main.bounds.width)
                .clipped()
            }
            .background(Theme.bg.ignoresSafeArea())
            .navigationDestination(for: RiotID.self) { id in
                ProfileView(riotID: id)
            }
            .navigationDestination(for: MatchLink.self) { link in
                MatchDetailView(match: link.match, focusPuuid: link.puuid)
            }
            .sheet(isPresented: $showSettings) {
                SettingsView().environmentObject(settings)
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button { showSettings = true } label: { Image(systemName: "gearshape.fill") }
                }
            }
        }
    }

    // MARK: Parçalar

    private var header: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("KURALSIZ")
                .font(.system(size: 34, weight: .black, design: .rounded))
                .foregroundStyle(
                    LinearGradient(colors: [Theme.accent, .orange], startPoint: .leading, endPoint: .trailing)
                )
            Text("Valorant Tracker")
                .font(.subheadline.weight(.semibold))
                .foregroundColor(Theme.muted)
        }
    }

    private var searchBox: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Image(systemName: "magnifyingglass").foregroundColor(Theme.muted)
                TextField("Oyuncu ara: İsim#Etiket", text: $query)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .submitLabel(.search)
                    .onSubmit(search)
                if !query.isEmpty {
                    Button(action: search) {
                        Image(systemName: "arrow.right.circle.fill").font(.title2)
                    }
                }
            }
            .padding(14)
            .background(Theme.cardHi)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

            if let inputError {
                Text(inputError).font(.caption).foregroundColor(Theme.loss)
            }
        }
    }

    private var keyWarning: some View {
        Button { showSettings = true } label: {
            HStack(spacing: 12) {
                Image(systemName: "key.fill").foregroundColor(Theme.gold)
                VStack(alignment: .leading) {
                    Text("API anahtarı gerekli").bold()
                    Text("Ayarlar'a dokun ve HenrikDev anahtarını yapıştır.")
                        .font(.caption).foregroundColor(Theme.muted)
                }
                Spacer()
                Image(systemName: "chevron.right").foregroundColor(Theme.muted)
            }
            .card()
        }
        .buttonStyle(.plain)
    }

    private func search() {
        guard let id = RiotID(query) else {
            inputError = "İsim#Etiket şeklinde yaz (örn. TenZ#0505)."
            return
        }
        inputError = nil
        query = ""
        settings.addRecent(id)
        path.append(id)
    }

    private func row(_ id: RiotID, icon: String, color: Color) -> some View {
        NavigationLink(value: id) {
            HStack(spacing: 12) {
                Image(systemName: icon).foregroundColor(color).frame(width: 24)
                Text(id.name).bold()
                Text("#\(id.tag)").foregroundColor(Theme.muted)
                Spacer()
                Image(systemName: "chevron.right").font(.caption).foregroundColor(Theme.muted)
            }
            .padding(.vertical, 12)
            .padding(.horizontal, 14)
            .background(Theme.card)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private func section<Content: View>(_ title: String,
                                         @ViewBuilder content: () -> Content) -> some View {
        section(title, trailing: { EmptyView() }, content: content)
    }

    private func section<Trailing: View, Content: View>(_ title: String,
                                                        @ViewBuilder trailing: () -> Trailing,
                                                        @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(title.uppercased())
                    .font(.caption.weight(.heavy))
                    .foregroundColor(Theme.muted)
                Spacer()
                trailing()
            }
            content()
        }
    }
}
