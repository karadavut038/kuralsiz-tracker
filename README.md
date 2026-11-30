# KURALSIZ – Valorant Tracker (iOS)

Kendi tasarımımız olan Valorant tracker. Herhangi bir oyuncuyu İsim#Etiket ile ara;
rank, RR, son 10 maç, K/D, HS%, ACS, ADR görünür. Maç detayında skor tablosundaki
oyunculara dokununca onların profili açılır. Favoriler ve son aramalar kaydedilir.

## 1) API anahtarı (ücretsiz, 2 dk)
1. HenrikDev Discord sunucusuna gir: https://discord.com/invite/X3GaVkX2YN
2. Doğrulamayı yap
3. `#get-a-key` kanalında listeden **VALORANT (Basic Key)** seç
4. Bot `HDEV-...` ile başlayan anahtarı verir. Uygulamada Ayarlar → yapıştır.

## 2) IPA oluşturma (GitHub Actions)
1. GitHub'da yeni bir repo aç (örn. `kuralsiz-tracker`)
2. Bu klasörün içindeki her şeyi (gizli `.github` klasörü dahil) repoya yükle
3. Actions sekmesi → **IPA Oluştur** → otomatik çalışır (ya da "Run workflow")
4. Bitince Artifacts kısmından `KuralsizTracker-IPA` indir, içinden `.ipa` çıkar

## 3) Telefona yükleme
İmzasız IPA'yı her zamanki gibi kendi sertifikanla imzalayıp yükle.

---
Veriler HenrikDev (resmi olmayan Valorant API) ve valorant-api.com'dan gelir.
Riot Games ile bağlantılı değildir.
