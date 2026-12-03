# KURALSIZ – Valorant Tracker 2.0

Tek arayüz, iki platform:

- `web/` – Uygulamanın kendisi (HTML/CSS/JS). İki platformda da aynı kod çalışır.
- `ios/` – iPhone kabuğu (Swift + WKWebView). GitHub Actions **iPhone IPA** iş akışı imzasız IPA üretir.
- `desktop/` – PC kabuğu (Electron). GitHub Actions **PC (Windows)** iş akışı kurulum ve portable EXE üretir.

## Kurulum
1. Actions sekmesinde son başarılı çalıştırmayı aç.
2. iPhone için `Kuralsiz-iPhone-IPA`, PC için `Kuralsiz-PC-Windows` dosyasını indir.
3. IPA'yı sertifikanla imzalayıp kur. PC'de `Kuralsiz-Kurulum-2.0.exe` (kurulumlu) ya da `Kuralsiz-Portable-2.0.exe` (kurulumsuz) çalıştır.
4. Uygulamada Ayarlar → HenrikDev API anahtarını yapıştır → Kaydet.

API anahtarı: https://api.henrikdev.xyz/dashboard → API Keys → Generate New Key (Valorant, Standard).

Veriler HenrikDev (resmi olmayan Valorant API) ve valorant-api.com'dan gelir. Riot Games ile bağlantılı değildir.
