# Finara 🪙

[![Flutter Version](https://img.shields.io/badge/Flutter-%3E%3D3.19.0-blue.svg)](https://flutter.dev)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Model](https://img.shields.io/badge/AI--Engine-Groq%20Llama%203.3-orange.svg)](https://groq.com)

**Finara** adalah aplikasi pelacak keuangan personal (Personal Finance Tracker) premium yang responsif, dinamis, dan terintegrasi dengan kecerdasan buatan (AI) dari **Groq (Llama 3.3-70b-versatile)**. Finara didesain dengan visual bertema gelap (Dark Mode) modern menggunakan gradasi warna estetik, glassmorphism, serta animasi mikro yang interaktif.

---

## ✨ Fitur Utama

### 1. 📊 Manajemen Transaksi & Keuangan
* **Ringkasan Finansial Real-time**: Dashboard pintar yang menampilkan total Pemasukan, Pengeluaran, dan Saldo Berjalan Anda secara langsung.
* **Filter Waktu Dinamis**: Filter riwayat transaksi berdasarkan rentang tanggal maupun bulan secara fleksibel tanpa merusak tata letak (layout) UI.
* **Kelola Akun & Kategori**: Manajemen multi-akun keuangan (Dompet, Kartu Bank, E-Wallet, Tunai, Tabungan, Bisnis, Investasi, Kripto) dan kategori pengeluaran/pemasukan kustom dengan grid ikon yang teratur.

### 🧠 2. Integrasi Kecerdasan Buatan (Groq AI Integration)
Seluruh fitur kecerdasan buatan pada Finara menggunakan Groq completions API dengan model performa tinggi `llama-3.3-70b-versatile` untuk memberikan analisis instan:
* **Monthly Insight AI**: Memberikan ringkasan analisis keuangan bulanan Anda, kategori pengeluaran terbesar, serta saran penghematan taktis yang bersahabat.
* **Smart Voice & Text Input**: Catat transaksi secara cepat hanya dengan mengetikkan atau mengucapkan kalimat (contoh: *"Beli kopi starbucks 50 ribu pakai cash"*). AI akan otomatis menganalisis dan mem-parsing data tersebut menjadi data transaksi JSON yang valid (Kategori, Akun, dan Jumlah).
* **Interactive What-If Simulation Chat**: Uji rencana keuangan masa depan Anda (simulasi pemasukan & pengeluaran) dan dapatkan analisis kelayakan saldo akhir langsung dari AI. Anda dapat melakukan **tanya jawab interaktif secara langsung** dengan AI di bottom sheet simulasi untuk mendiskusikan rencana anggaran Anda sampai puas.

### 🔔 3. Pengingat Harian (Daily Reminders)
* Notifikasi lokal harian terjadwal untuk mengingatkan Anda mencatat transaksi keuangan tepat waktu.
* Terintegrasi dengan izin alarm presisi (`SCHEDULE_EXACT_ALARM`) dan izin notifikasi runtime (`POST_NOTIFICATIONS`) untuk memastikan notifikasi muncul tepat pada jam yang ditentukan tanpa terkendala mode hemat baterai Android.

### 💾 4. Backup & Restore Lokal
* Ekspor database keuangan Anda menjadi file cadangan lokal secara instan.
* Impor/Restore data cadangan kapan saja untuk menjaga data Anda tetap aman saat berpindah perangkat.

---

## 🛠️ Tech Stack & Dependensi
Aplikasi ini dibangun menggunakan teknologi mutakhir:
* **Framework**: Flutter & Dart
* **State Management**: [Flutter Riverpod](https://pub.dev/packages/flutter_riverpod)
* **Database Lokal**: [sqflite](https://pub.dev/packages/sqflite) (SQLite)
* **API Client**: [http](https://pub.dev/packages/http) (untuk koneksi super cepat ke Groq completions API)
* **Notifikasi**: [flutter_local_notifications](https://pub.dev/packages/flutter_local_notifications) & [flutter_timezone](https://pub.dev/packages/flutter_timezone)
* **Penyimpanan Cache**: [shared_preferences](https://pub.dev/packages/shared_preferences)
* **Environment Variables**: [flutter_dotenv](https://pub.dev/packages/flutter_dotenv)

---

## 🚀 Panduan Instalasi & Setup

### Langkah 1: Kloning Repositori
```bash
git clone https://github.com/lewyinn/finara.git
cd finara
```

### Langkah 2: Instal Dependensi
```bash
flutter pub get
```

### Langkah 3: Setup File Environment (`.env`)
Buat file bernama `.env` di root direktori proyek Anda dan tambahkan Groq API Key Anda:
```env
GROQ_API_KEY=gsk_your_actual_groq_api_key_here
```
*(Catatan: Finara sudah dikonfigurasi untuk mengabaikan file `.env` di git untuk menjaga kerahasiaan API Key Anda).*

### Langkah 4: Jalankan Aplikasi
Hubungkan perangkat Android Anda via USB Debugging (atau buka Emulator) dan jalankan:
```bash
flutter run
```

Untuk membangun file APK rilis final:
```bash
flutter clean
flutter pub get
flutter build apk --release
```
*APK yang dihasilkan dapat ditemukan di folder `build/app/outputs/flutter-apk/app-release.apk`.*

---

## 📜 Lisensi (License)
Aplikasi ini dilisensikan di bawah **Lisensi MIT**. Detail lisensi dapat dibaca secara lengkap pada file [LICENSE](./LICENSE).

---

## 👥 Pengembang (Developer)
Dibuat dengan 💙 oleh **lewyinn (Ridho Kurniawan)**.
* **GitHub**: [@lewyinn](https://github.com/lewyinn)
* **Instagram**: [@ridhokurnwnn](https://instagram.com/ridhokurnwnn)

---
*© 2026 lewyinn. Hak Cipta Dilindungi.*
