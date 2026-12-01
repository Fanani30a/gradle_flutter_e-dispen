# E-DISPEN Mobile (Flutter)

Aplikasi mobile **Flutter (Dart, Material 3)** untuk **E-DISPEN SMK Telkom Purwokerto** (`id.sch.smktelkompwt.edispen`), terhubung langsung ke backend live `https://e-dispen.vercel.app`.

## Lokasi Penting

- **Flutter SDK:** `D:\flutter` (`PUB_CACHE` di `D:\.pub-cache`)
- **Output APK & AAB:** `D:\E-Dispen-Flutter\Output-APK-AAB\`
  - `E-Dispen-Flutter-v1.0.0-arm64.apk` (~24,6 MB — paling ringan untuk mayoritas HP Android modern / Samsung Galaxy A15 5G)
  - `E-Dispen-Flutter-v1.0.0.apk` (~67,1 MB — APK universal untuk semua arsitektur Android)
  - `E-Dispen-Flutter-v1.0.0.aab` (~60,1 MB — Android App Bundle untuk Google Play Console setelah ditandatangani dengan keystore produksi)
- **Kode Sumber Dart:** `D:\E-Dispen-Flutter\lib\`

## Perintah Penting

```powershell
flutter analyze
flutter test
flutter build apk --release --split-per-abi
flutter build appbundle --release
```

*(Pengaturan `android\gradle.properties` sudah memakai `org.gradle.daemon=false` dan `-Xmx1536m` agar RAM laptop tetap ringan.)*
