# MoneyLog

Aplikasi pencatat keuangan **pribadi (personal use)** yang dibangun ulang dari referensi struktur DuitKita dengan penyesuaian penuh:

- **100% Penyimpanan Lokal (SQLite / `sqflite`)** — tanpa Firebase, tanpa akun, tanpa server, dan tanpa bot WhatsApp.
- **Tema Ungu `#280155`** (menggantikan tema biru asli) dengan font **Inter**.
- **Menu & Laman `Profil`** menggantikan `Keluarga` (semua fitur kelola keluarga/anggota/adek/kode undangan dihapus).
- **Dana Simpan & Dompet Harian** — dua kantong saldo: Dana Simpan untuk pengeluaran besar/non-harian, Dompet Harian untuk makan, jajan, transport, dst. Total saldo = keduanya. Transaksi default dari Dompet Harian (bisa dipilih Dana Simpan), dan kedua saldo bisa disamarkan seperti mobile banking (default tersamar, ketuk ikon mata).
- **Wishlist** (submenu di Beranda) — catat target barang/impian, prioritas, target tanggal, progress bar, setor/tarik, dan tandai terwujud. Setoran wishlist diambil dari Dana Simpan sehingga mengurangi total saldo.
- **Tombol Tambah di tengah** navigasi bawah (Beranda, Riwayat, Tambah, Laporan, Profil), semua ikon ungu `#280155`, termasuk kategori Refreshing dan Tak terduga. Kategori "Lainnya" bisa dipakai, diubah, atau dijadikan kategori baru langsung dari form transaksi.
- **Laporan & Ekspor CSV** — perbandingan periode, rasio tabungan, rata-rata harian, pengeluaran terbesar, breakdown kategori/bulanan, dan share file CSV langsung di Android.
- **Backup & pulihkan antar perangkat** — di Profil > Pengaturan lanjutan: ekspor satu file backup JSON, lalu impor file itu di perangkat lain. Reset semua data juga disembunyikan di Pengaturan lanjutan.

## Struktur Folder
- `lib/core/` — tema (`#280155`), format Rupiah & tanggal Indonesia, ikon, kategori bawaan, logika analitik/saldo dua kantong, ekspor CSV, backup JSON.
- `lib/models/` — `profile_model`, `category_model`, `transaction_model` (dengan kantong `wallet`), `wishlist_model`, `protected_fund_model` (legacy, untuk migrasi).
- `lib/data/database_helper.dart` — skema & CRUD SQLite lokal (`moneylog.db`).
- `lib/providers/app_providers.dart` — state management Riverpod.
- `lib/screens/` — `onboarding`, `home` (Wishlist sebagai submenu), `transactions`, `wishlist`, `reports`, dan `profile` (`category_settings_screen`, `advanced_settings_screen`).
- `test/money_and_logic_test.dart` — unit test formatter Rupiah, kalkulasi Dana Simpan/Dompet Harian, ekspor CSV, dan backup JSON.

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
