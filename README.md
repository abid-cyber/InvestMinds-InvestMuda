# InvestMuda (InvestMinds)

Aplikasi Inovasi Fintek Inklusi Keuangan berbasis **Auto Round-Up** (Tabungan Receh Transaksi Harian) dan **AI Financial Advisor** (Powered by Gemini AI 1.5 Flash).

## 🚀 Struktur Proyek

- **`investmuda/`**: Aplikasi Mobile Frontend berbasis **Flutter**.
- **`backend-laravel/`**: REST API Server Backend berbasis **Laravel** dengan Sanctum Auth.

## 🌟 Fitur Utama

1. **Auto Round-Up & Virtual Wallet**: Membulatkan sisa belanja transaksi e-wallet (GoPay, OVO, DANA, Livin' Mandiri, ShopeePay) dan menabungnya secara otomatis.
2. **AI Financial Advisor (Gemini AI)**: Asisten finansial pribadi yang menyesuaikan saran investasi berdasarkan profil risiko asli pengguna (`Conservative`, `Moderate`, `Aggressive`).
3. **Monitoring Reksa Dana & Portofolio**: Memantau perkembangan portofolio investasi dan alokasi produk reksa dana secara real-time.
4. **Gamifikasi & Target Impian**: Sistem Level, XP, Badge Pencapaian, dan Target Impian Investasi.
5. **Mitra Terdaftar & Regulasi**: Mendukung Inklusi Keuangan Bank Indonesia (BI) dan diawasi oleh OJK.

## 🛠️ Cara Menjalankan

### 1. Backend Laravel
```bash
cd backend-laravel
composer install
cp .env.example .env
php artisan key:generate
php artisan migrate --seed
php artisan serve
```

### 2. Frontend Flutter
```bash
cd investmuda
flutter pub get
flutter run
```
