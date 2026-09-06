# SiPenting App 📱✨

[![Flutter](https://img.shields.io/badge/Flutter-3.11.5+-02569B?style=flat&logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.11.5+-0175C2?style=flat&logo=dart&logoColor=white)](https://dart.dev)
[![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20iOS%20%7C%20Windows-lightgrey?style=flat)](#)
[![License](https://img.shields.io/badge/License-Proprietary-red?style=flat)](#)

**SiPenting** (Sistem Informasi Kesehatan Ibu dan Anak) adalah aplikasi mobile berbasis **Flutter** yang dikembangkan khusus untuk membantu pencegahan, pemantauan, dan penanganan stunting di wilayah Kabupaten Bondowoso. Aplikasi ini terhubung langsung dengan REST API resmi Dinas Kesehatan Kabupaten Bondowoso.

Aplikasi ini ditujukan bagi Ibu, Bidan, dan masyarakat umum untuk memantau tumbuh kembang anak, mendeteksi risiko stunting sejak dini, mendapatkan edukasi gizi, serta mengakses informasi posyandu secara real-time.

---

## 🌟 Fitur Utama

Aplikasi SiPenting dilengkapi dengan berbagai fitur interaktif untuk pencegahan stunting:

1. **🔐 Autentikasi & Registrasi Wilayah**
   - Registrasi mudah menggunakan NIK Ibu dan pemilihan wilayah administratif (Kecamatan dan Desa) di Kabupaten Bondowoso secara dinamis.
   - Login aman dengan sistem verifikasi NIK yang terintegrasi dengan backend.

2. **👩‍👦 Manajemen Profil Ibu & Anak**
   - Pembaruan informasi profil ibu (Berat Badan Pra-Hamil, Tinggi Badan, dll.).
   - Manajemen data anak/bayi secara multi-profile (tambah, edit, hapus data anak seperti nama, tanggal lahir, dan jenis kelamin).

3. **🥗 Kalkulator Status Gizi (Nutrition Calculator)**
   - Menghitung kecukupan gizi anak berdasarkan input makanan harian yang dikonsumsi.
   - Bekerja untuk **User Terdaftar** (menyimpan histori perkembangan gizi anak) maupun **Tamu/Guest** (akses instan tanpa login).

4. **⚠️ Deteksi Risiko Stunting**
   - **Kalkulator Stunting Ibu**: Mengukur risiko stunting ibu hamil melalui parameter LILA (Lingkar Lengan Atas), Hb (Hemoglobin), dan Berat Badan saat ini.
   - **Kalkulator Stunting Anak**: Mendeteksi status stunting anak berdasarkan perbandingan Tinggi Badan dengan Umur (sesuai standar deviasi pertumbuhan).

5. **📍 Informasi Posyandu & Jadwal**
   - Pencarian lokasi Posyandu terdekat berbasis kecamatan dan bidan penanggung jawab.
   - Notifikasi jadwal kegiatan posyandu dan deskripsi aktivitas di masing-masing lokasi.

6. **📚 Edukasi & Artikel Kesehatan**
   - Akses kumpulan artikel kesehatan tentang ASI eksklusif, gizi seimbang, dan pola asuh.
   - Didukung fitur **Offline Caching** sehingga artikel yang pernah dibuka tetap bisa dibaca tanpa koneksi internet.

---

## 🛠️ Tech Stack & Library

Berikut adalah teknologi utama yang digunakan dalam pengembangan SiPenting App:

* **Framework:** [Flutter SDK](https://flutter.dev/) `^3.11.5`
* **Bahasa Pemrograman:** [Dart](https://dart.dev/)
* **State & Session Management:** 
  - `shared_preferences` — Menyimpan preferensi pengguna dan artikel luring.
  - `flutter_secure_storage` — Penyimpanan aman token autentikasi (JWT Bearer Token).
* **Networking & API:**
  - `http` — Melakukan request ke server REST API.
  - `connectivity_plus` — Mendeteksi status koneksi internet untuk mengaktifkan mode luring.
* **UI/UX & Desain:**
  - `google_fonts` — Penerapan tipografi modern terstandar.
  - `cupertino_icons` — Library ikon gaya iOS.
  - `youtube_player_flutter` — Pemutaran video edukasi kesehatan langsung di aplikasi.
* **Storage & Utilities:**
  - `path_provider` — Mengatur penyimpanan berkas lokal di perangkat.
  - `flutter_launcher_icons` — Automasi pembuatan ikon peluncur aplikasi.

---

## 📂 Struktur Proyek

Struktur direktori di dalam folder `lib/` disusun secara modular dan clean agar mudah dipahami:

* [lib/main.dart](file:///e:/code%20code/Sipenting/Sipenting-App/lib/main.dart) - Entry point aplikasi & konfigurasi routing.
* **lib/screens/** - Halaman utama aplikasi (Screens):
  - [splash_screen.dart](file:///e:/code%20code/Sipenting/Sipenting-App/lib/screens/splash_screen.dart) - Halaman splash saat aplikasi dibuka.
  - [login_screen.dart](file:///e:/code%20code/Sipenting/Sipenting-App/lib/screens/login_screen.dart) - Halaman login menggunakan NIK.
  - [register_screen.dart](file:///e:/code%20code/Sipenting/Sipenting-App/lib/screens/register_screen.dart) - Halaman registrasi ibu dan wilayah domisili.
  - [dashboard_shell.dart](file:///e:/code%20code/Sipenting/Sipenting-App/lib/screens/dashboard_shell.dart) - Wrapper Bottom Navigation Bar.
  - [children_management_screen.dart](file:///e:/code%20code/Sipenting/Sipenting-App/lib/screens/children_management_screen.dart) - Manajemen CRUD data bayi/anak.
  - [calculator_input_screen.dart](file:///e:/code%20code/Sipenting/Sipenting-App/lib/screens/calculator_input_screen.dart) - Input kalkulator gizi & stunting.
  - [calculator_results_screen.dart](file:///e:/code%20code/Sipenting/Sipenting-App/lib/screens/calculator_results_screen.dart) - Halaman hasil analisis gizi & stunting.
  - [calculator_select_profile_screen.dart](file:///e:/code%20code/Sipenting/Sipenting-App/lib/screens/calculator_select_profile_screen.dart) - Pemilihan profile anak.
  - [article_detail_screen.dart](file:///e:/code%20code/Sipenting/Sipenting-App/lib/screens/article_detail_screen.dart) - Halaman detail artikel kesehatan.
  - **tabs/** - Tab menu di Dashboard Shell:
    - [tab_home.dart](file:///e:/code%20code/Sipenting/Sipenting-App/lib/screens/tabs/tab_home.dart) - Beranda dengan ringkasan & menu utama.
    - [tab_history.dart](file:///e:/code%20code/Sipenting/Sipenting-App/lib/screens/tabs/tab_history.dart) - Riwayat kalkulasi gizi & stunting.
    - [tab_education.dart](file:///e:/code%20code/Sipenting/Sipenting-App/lib/screens/tabs/tab_education.dart) - Edukasi, video, dan artikel kesehatan.
    - [tab_profile.dart](file:///e:/code%20code/Sipenting/Sipenting-App/lib/screens/tabs/tab_profile.dart) - Profil ibu dan pengaturan akun.
* **lib/services/** - Logika bisnis dan integrasi API:
  - [api_service.dart](file:///e:/code%20code/Sipenting/Sipenting-App/lib/services/api_service.dart) - Klien HTTP REST API (Koneksi Backend).
  - [offline_article_service.dart](file:///e:/code%20code/Sipenting/Sipenting-App/lib/services/offline_article_service.dart) - Sinkronisasi & manajemen artikel luring.
* **lib/theme/** - Konfigurasi gaya visual & UI:
  - [colors.dart](file:///e:/code%20code/Sipenting/Sipenting-App/lib/theme/colors.dart) - Definisi palet warna aplikasi (AppColors).
  - [typography.dart](file:///e:/code%20code/Sipenting/Sipenting-App/lib/theme/typography.dart) - Definisi text style dan font family.
* **lib/widgets/** - Komponen UI yang dapat digunakan kembali:
  - [article_thumbnail.dart](file:///e:/code%20code/Sipenting/Sipenting-App/lib/widgets/article_thumbnail.dart) - Widget card untuk list artikel.

---

## 🚀 Panduan Instalasi & Pengembangan

Ikuti langkah-langkah berikut untuk menjalankan proyek ini di mesin lokal Anda:

### 📋 Prasyarat
Sebelum memulai, pastikan perangkat Anda telah terpasang:
* **Flutter SDK** versi `3.11.5` atau yang lebih baru.
* **Dart SDK** yang sesuai.
* **Android Studio** (untuk emulator/build Android) atau **Xcode** (untuk iOS build).
* Koneksi internet aktif untuk mengunduh package.

### ⚙️ Cara Menjalankan Project

1. **Clone Repositori**
   ```bash
   git clone https://github.com/detitanbwi/Sipenting-App.git
   cd Sipenting-App
   ```

2. **Dapatkan Dependensi (Packages)**
   Unduh semua package yang dideklarasikan di `pubspec.yaml`:
   ```bash
   flutter pub get
   ```

3. **Hubungkan Perangkat Anda**
   Pastikan emulator Android/iOS aktif, atau sambungkan perangkat fisik melalui USB debugging. Anda dapat memeriksa daftar perangkat yang terhubung dengan perintah:
   ```bash
   flutter devices
   ```

4. **Jalankan Aplikasi**
   Jalankan perintah berikut untuk menjalankan aplikasi dalam mode debug:
   ```bash
   flutter run
   ```

### 📦 Build Produksi

Untuk melakukan build aplikasi ke berkas rilis final:

* **Android (APK):**
  ```bash
  flutter build apk --release
  ```
* **Android (App Bundle untuk Play Store):**
  ```bash
  flutter build appbundle --release
  ```
* **iOS (Xcode):**
  ```bash
  flutter build ipa --release
  ```

---

## 🔗 Integrasi Backend API

Aplikasi SiPenting berkomunikasi dengan server REST API resmi Pemerintah Kabupaten Bondowoso:
* **Base URL:** `https://sipenting.bondowosokab.go.id/api`
* **Format Request Body:** `multipart/form-data`
* **Autentikasi:** JWT Bearer Token (`Authorization: Bearer <token>`)

Untuk daftar lengkap endpoint, payload, dan respon API, silakan merujuk pada [Dokumentasi API Sipenting](file:///e:/code%20code/Sipenting/Sipenting-App/api-doc.md).

---

## 🎨 Konfigurasi Visual & Branding

- **Tema Warna:** Palet warna didefinisikan menggunakan Material 3 di [colors.dart](file:///e:/code%20code/Sipenting/Sipenting-App/lib/theme/colors.dart). Warna utamanya adalah *Teal Brand Colors* (`#006565`) yang melambangkan kebersihan, kesehatan, dan profesionalisme medis.
- **Ikon Aplikasi:** Menggunakan aset logo [logo_sipenting.png](file:///e:/code%20code/Sipenting/Sipenting-App/assets/images/logo_sipenting.png) yang di-generate otomatis untuk berbagai resolusi Android & iOS menggunakan perintah:
  ```bash
  flutter pub run flutter_launcher_icons
  ```
