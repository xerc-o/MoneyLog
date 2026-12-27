# MoneyLog

Aplikasi pencatat keuangan **pribadi (personal use)** yang dibangun ulang dari referensi struktur DuitKita dengan penyesuaian penuh:

- **100% Penyimpanan Lokal (SQLite / `sqflite`)** — tanpa Firebase, tanpa akun, tanpa server, dan tanpa bot WhatsApp.
- **Tema Ungu `#280155`** (menggantikan tema biru asli) dengan font **Inter**.
- **Menu & Laman `Profil`** menggantikan `Keluarga` (semua fitur kelola keluarga/anggota/adek/kode undangan dihapus).
- **Wishlist Motivasi Menabung** — catat target barang/impian, prioritas, target tanggal, progress bar, setor/tarik dana, dan tandai terwujud.
- **Pemetaan Dana Minimal Tabungan (Protected Savings)** — kunci beberapa pos tabungan yang tidak boleh dibelanjakan, pantau **Saldo Aman Dibelanjakan**, dan dapatkan peringatan otomatis saat mencatat pengeluaran yang menembus batas aman.
- **Laporan & Ekspor CSV** — perbandingan periode, rasio tabungan, rata-rata harian, pengeluaran terbesar, breakdown kategori/bulanan, dan share file CSV langsung di Android.

## Struktur Folder
- `lib/core/` — tema (`#280155`), format Rupiah & tanggal Indonesia, ikon, kategori bawaan, logika analitik/saldo aman, ekspor CSV.
- `lib/models/` — `profile_model`, `category_model`, `transaction_model`, `wishlist_model`, `protected_fund_model`.
- `lib/data/database_helper.dart` — skema & CRUD SQLite lokal (`moneylog.db`).
- `lib/providers/app_providers.dart` — state management Riverpod.
- `lib/screens/` — `onboarding`, `home`, `transactions`, `wishlist`, `reports`, dan `profile` (`protected_funds_screen`, `category_settings_screen`).
- `test/money_and_logic_test.dart` — unit test formatter Rupiah, kalkulasi saldo aman, dan ekspor CSV.

## Cara Build APK

### Opsi 1: Build via GitHub Actions (tanpa instal SDK di laptop)
1. Push folder `moneylog/` ini ke repository GitHub baru.
2. Buka tab **Actions** → workflow **Build MoneyLog APK**.
3. Workflow akan otomatis men-generate runner `android/` (`com.moneylog.moneylog`), menjalankan `flutter analyze`, `flutter test`, lalu build APK.
4. Download file APK dari bagian **Artifacts → `moneylog-release-apk`**.

### Opsi 2: Build Lokal di Komputer Ini
Pastikan **JDK 17**, **Flutter SDK (stable)**, dan **Android SDK** sudah terinstal di `PATH`, lalu jalankan:

```powershell
cd "d:\PROJECTS GUEH\Decompile\moneylog"
flutter create --org com.moneylog --project-name moneylog --platforms=android .
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

Setelah `flutter create ...` pertama kali, ubah `android:label="moneylog"` menjadi `android:label="MoneyLog"` di `android/app/src/main/AndroidManifest.xml`, lalu bangun ulang APK.

> **Catatan Signing:** Untuk rilis distribusi pribadi/Play Store, buat keystore release sendiri dan daftarkan di `android/key.properties` serta `signingConfigs.release` (jangan pernah commit keystore ke git).
