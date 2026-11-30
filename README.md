# 🌫️ Air Quality App

Aplikasi Flutter untuk mengecek **kualitas udara (AQI)** sebuah kota.
Tugas mandiri Mata Kuliah Pemrograman Mobile – Universitas Hasanuddin.

**Nama:** Nayla Syafiqah
**NIM:** D121241025

## ✅ Kriteria tugas yang dipenuhi

| Kriteria | Implementasi | File |
|---|---|---|
| **1. REST API** | Mengambil AQI dari [WAQI API](https://aqicn.org/api/) dengan `http.get()`, lalu `jsonDecode()` → `AirQuality.fromJson()` | `lib/services/api_service.dart`, `lib/models/air_quality_model.dart` |
| **2. Asynchronous UI** | `FutureBuilder` menangani state **Loading** (spinner), **Success** (kartu AQI), dan **Error** (pesan + tombol coba lagi) | `lib/screens/home_screen.dart` |
| **3. Local Storage** | **SharedPreferences** menyimpan *kota terakhir yang dicari*, lalu otomatis dimuat saat aplikasi dibuka kembali | `lib/services/storage_service.dart` |

## 📁 Struktur folder

```
lib/
├── main.dart                     # Entry point aplikasi
├── models/
│   └── air_quality_model.dart    # Model + factory fromJson + kategori AQI
├── services/
│   ├── api_service.dart          # Request ke WAQI (REST API)
│   └── storage_service.dart      # SharedPreferences (kota terakhir)
├── screens/
│   └── home_screen.dart          # Halaman utama + FutureBuilder
└── widgets/
    └── aqi_card.dart             # Tampilan hasil AQI
test/
└── air_quality_model_test.dart   # Unit test untuk fromJson
```

## 🔄 Alur data

```
http.get() → await → response.body → jsonDecode() → AirQuality.fromJson() → objek AirQuality → FutureBuilder → UI
```

## 🎨 Skala AQI

| AQI | Kategori | Warna |
|---|---|---|
| 0–50 | Baik | 🟢 |
| 51–100 | Sedang | 🟡 |
| 101–150 | Tidak Sehat bagi Kelompok Sensitif | 🟠 |
| 151–200 | Tidak Sehat | 🔴 |
| 201–300 | Sangat Tidak Sehat | 🟣 |
| 300+ | Berbahaya | 🟤 |

## ▶️ Cara menjalankan

1. Daftar token gratis di https://aqicn.org/data-platform/token/
2. Install dependency:
   ```bash
   flutter pub get
   ```
3. Jalankan dengan token:
   ```bash
   flutter run --dart-define=WAQI_TOKEN=token_kamu
   ```
   Tanpa token, aplikasi memakai token `demo` yang **hanya bisa untuk kota `shanghai`**.
4. Jalankan unit test:
   ```bash
   flutter test
   ```

> Token sengaja tidak ditulis di kode agar tidak ikut ter-upload ke GitHub.

## Sumber data
Data kualitas udara disediakan oleh **World Air Quality Index Project** (waqi.info).
