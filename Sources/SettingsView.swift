import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var settings: AppSettings
    @Environment(\.dismiss) private var dismiss
    @State private var myText = ""
    @State private var keyText = ""
    @State private var error: String?

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("İsim#Etiket", text: $myText)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                } header: {
                    Text("Benim Riot ID'm")
                } footer: {
                    Text("Ana ekranda hızlı erişim için. Başka oyuncuları aramaya engel değil.")
                }

                Section {
                    SecureField("HDEV-xxxxxxxx-....", text: $keyText)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    Button("Panodan yapıştır") {
                        if let s = UIPasteboard.general.string { keyText = s.trimmingCharacters(in: .whitespacesAndNewlines) }
                    }
                } header: {
                    Text("HenrikDev API Anahtarı")
                } footer: {
                    Text("Ücretsiz: HenrikDev Discord sunucusuna gir → doğrulan → #get-a-key kanalında “VALORANT (Basic Key)” seç. Anahtar sadece bu telefonda saklanır.")
                }

                if let error {
                    Section { Text(error).foregroundColor(Theme.loss) }
                }

                Section {
                    Text("Sürüm \(Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "?")")
                        .font(.caption.bold())
                    Text("Veriler HenrikDev (resmi olmayan Valorant API) ve valorant-api.com üzerinden gelir. Riot Games ile bağlantılı değildir.")
                        .font(.caption)
                        .foregroundColor(Theme.muted)
                }
            }
            .scrollContentBackground(.hidden)
            .background(Theme.bg.ignoresSafeArea())
            .navigationTitle("Ayarlar")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Kapat") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) { Button("Kaydet", action: save).bold() }
            }
            .onAppear {
                myText = settings.myID?.display ?? ""
                keyText = settings.apiKey
            }
        }
    }

    private func save() {
        let trimmed = myText.trimmingCharacters(in: .whitespaces)
        if trimmed.isEmpty {
            settings.myID = nil
        } else if let id = RiotID(trimmed) {
            settings.myID = id
        } else {
            error = "Riot ID'yi İsim#Etiket şeklinde yaz."
            return
        }
        settings.apiKey = keyText.trimmingCharacters(in: .whitespacesAndNewlines)
        dismiss()
    }
}
