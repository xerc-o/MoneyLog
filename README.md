# MoneyLog

Aplikasi pencatat keuangan **pribadi (personal use)** yang dibangun ulang dari referensi struktur DuitKita dengan penyesuaian penuh:

- **100% Penyimpanan Lokal (SQLite / `sqflite`)** — tanpa Firebase, tanpa akun, tanpa server, dan tanpa bot WhatsApp.
- **Tema Ungu `#280155`** (menggantikan tema biru asli) dengan font **Inter**.
- **Menu & Laman `Profil`** menggantikan `Keluarga` (semua fitur kelola keluarga/anggota/adek/kode undangan dihapus).
- **Dua dompet** — pisahkan **Dana Simpan** dan **Dompet Harian**; setiap transaksi bisa dicatat dari salah satu dompet.
- **Wishlist** — setor dari Dana Simpan, tarik kembali ke Dana Simpan, dan pantau target serta progresnya.
- **Privasi saldo** — Dana Simpan dan Dompet Harian dapat disamarkan secara terpisah.
- **Kategori yang dapat disesuaikan** — tambah, ubah ikon/warna, arsipkan, atau pulihkan kategori pemasukan dan pengeluaran.
- **Cadangan lokal lintas perangkat** — ekspor seluruh data sebagai JSON untuk dibagikan, lalu tempel isi berkas cadangan di perangkat lain untuk memulihkannya; CSV tetap tersedia untuk ekspor transaksi.
- **Laporan** — perbandingan periode, rasio tabungan, rata-rata harian, pengeluaran terbesar, dan breakdown kategori/bulanan.

## Struktur Folder
- `lib/core/` — tema (`#280155`), format Rupiah & tanggal Indonesia, ikon, kategori bawaan, logika dua dompet, ekspor CSV.
- `lib/models/` — `profile_model`, `category_model`, `transaction_model`, `wishlist_model`, `protected_fund_model`.
- `lib/data/database_helper.dart` — skema & CRUD SQLite lokal (`moneylog.db`).
- `lib/providers/app_providers.dart` — state management Riverpod.
- `lib/screens/` — `onboarding`, `home`, `transactions`, `wishlist`, `reports`, dan `profile` (`protected_funds_screen`, `category_settings_screen`).
- `test/money_and_logic_test.dart` — unit test formatter Rupiah, perhitungan dua dompet, dan ekspor CSV.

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
