# DapurKos

DapurKos adalah aplikasi mobile berbasis Flutter yang membantu mahasiswa dan anak kos mencari, melihat, menyimpan, serta mengelola resep makanan berdasarkan kebutuhan dan anggaran.

Aplikasi menggunakan Firebase untuk autentikasi dan penyimpanan data akun, SQLite untuk penyimpanan lokal, serta TheMealDB API untuk pencarian resep dari layanan eksternal.

## Versi Aplikasi

- Version: 1.0.0
- Build: 1
- Framework: Flutter
- Bahasa pemrograman: Dart

## Anggota Kelompok

| No | Nama | NIM | Pembagian Tugas |
|---|---|---|---|
| 1 | Muhammad Akmal Ahsan | 241011124 | Frontend |
| 2 | Muhammad Bintang | 241011083 | Backend |
| 3 | Dzul Kifly Rustam | 241011065 | Dokumentasi Proyek |

## Teknologi yang Digunakan

- Flutter dan Dart
- Firebase Authentication
- Cloud Firestore
- Firebase Cloud Messaging
- SQLite (sqflite)
- Provider
- HTTP
- TheMealDB API

## Daftar Fitur

- Registrasi dan login pengguna.
- Pemulihan sesi login.
- Menampilkan daftar resep.
- Pencarian resep.
- Filter kategori dan anggaran.
- Detail resep, bahan, dan langkah memasak.
- Menambahkan, mengubah, dan menghapus resep milik pengguna.
- Menambahkan dan menghapus resep favorit.
- Sinkronisasi favorit berdasarkan akun pengguna.
- Catatan resep.
- Riwayat pencarian.
- Pencarian resep melalui TheMealDB API.
- Cache data lokal menggunakan SQLite.
- Pengaturan tema terang dan gelap.
- Halaman profil dan logout.

## Struktur Folder

```text
Dapurkos/
├── android/
├── assets/
│   └── images/
├── integration_test/
├── lib/
│   ├── database/
│   ├── models/
│   ├── pages/
│   ├── services/
│   ├── state/
│   ├── theme/
│   ├── widgets/
│   └── main.dart
├── test/
├── ios/
├── pubspec.yaml
├── firebase.json
└── README.md
```

## Persyaratan Instalasi

Sebelum menjalankan aplikasi, pastikan perangkat sudah memiliki:

- Flutter SDK
- Dart SDK yang kompatibel dengan proyek
- Android Studio atau VS Code
- Android Emulator atau perangkat Android
- Koneksi internet untuk layanan Firebase dan API
- Konfigurasi Firebase proyek DapurKos

## Cara Menjalankan Aplikasi

### 1. Clone Repository

```bash
git clone https://github.com/amiakmal557442/Dapurkos.git
cd Dapurkos
```

### 2. Install Dependencies

```bash
flutter pub get
```

### 3. Periksa Perangkat

```bash
flutter devices
```

### 4. Jalankan Aplikasi

```bash
flutter run
```

### 5. Konfigurasi Firebase

Pastikan aplikasi telah terhubung dengan proyek Firebase yang sesuai dan layanan Authentication serta Cloud Firestore telah dikonfigurasi.

## Cara Menjalankan Test

### Static Analysis

```bash
flutter analyze
```

### Unit Test dan Widget Test

```bash
flutter test
```

### Integration Test

Hubungkan perangkat Android atau jalankan emulator terlebih dahulu.

```bash
flutter test integration_test
```

Untuk memilih perangkat tertentu:

```bash
flutter devices
flutter test integration_test -d DEVICE_ID
```

## Endpoint API

### TheMealDB API

Base URL:

```text
https://www.themealdb.com/api/json/v1/1
```

| Method | Endpoint | Fungsi |
|---|---|---|
| GET | `/search.php?s={keyword}` | Mencari resep berdasarkan kata kunci |
| GET | `/lookup.php?i={mealId}` | Mengambil detail resep berdasarkan ID |

Contoh:

```text
https://www.themealdb.com/api/json/v1/1/search.php?s=chicken
```

### Cloud Firestore REST API

Digunakan untuk mengelola data resep pengguna melalui HTTP dengan autentikasi Firebase.

```text
https://firestore.googleapis.com/v1/projects/{projectId}/databases/(default)/documents
```

Path data resep:

```text
/users/{uid}/recipes
```

Permintaan menggunakan token autentikasi pengguna.

## Struktur Data Cloud Firestore

Data pengguna disimpan berdasarkan UID dari Firebase Authentication.

```text
users/
└── {uid}/
    ├── recipes/
    │   └── {recipeId}
    ├── favorites/
    │   └── {recipeId}
    ├── notes/
    │   └── {recipeId}
    └── recent_searches/
        └── {searchId}
```

### Recipes

Menyimpan data resep milik pengguna.

| Data | Keterangan |
|---|---|
| name | Nama resep |
| category | Kategori resep |
| description | Deskripsi resep |
| ingredients | Daftar bahan |
| steps | Langkah memasak |
| image | Informasi gambar resep |
| prepMinutes | Waktu persiapan |
| estimatedCost | Perkiraan biaya |
| servings | Jumlah porsi |
| difficulty | Tingkat kesulitan |

### Favorites

| Field | Tipe Data |
|---|---|
| recipeId | String |
| createdAt | Timestamp |

### Notes

| Field | Tipe Data |
|---|---|
| recipeId | String |
| content | String |
| updatedAt | Timestamp |

### Recent Searches

| Field | Tipe Data |
|---|---|
| term | String |
| updatedAt | Timestamp |

## Struktur Database SQLite

Nama database: `dapurkos.db`

Versi database: 2

### Tabel recipes

| Kolom | Tipe Data |
|---|---|
| id | TEXT, Primary Key |
| name | TEXT |
| category | TEXT |
| description | TEXT |
| ingredients | TEXT |
| steps | TEXT |
| image_url | TEXT |
| emoji | TEXT |
| prep_minutes | INTEGER |
| estimated_cost | INTEGER |
| servings | INTEGER |
| difficulty | TEXT |
| accent_color_value | INTEGER |

### Tabel favorites

| Kolom | Tipe Data |
|---|---|
| id | INTEGER, Primary Key |
| user_id | TEXT |
| recipe_id | TEXT, Foreign Key |
| created_at | TEXT |

### Tabel recipe_notes

| Kolom | Tipe Data |
|---|---|
| id | INTEGER, Primary Key |
| user_id | TEXT |
| recipe_id | TEXT, Foreign Key |
| content | TEXT |
| updated_at | TEXT |

### Tabel recent_searches

| Kolom | Tipe Data |
|---|---|
| id | INTEGER, Primary Key |
| keyword | TEXT |
| searched_at | TEXT |

### Tabel cached_meals

| Kolom | Tipe Data |
|---|---|
| id | TEXT, Primary Key |
| data_json | TEXT |
| cached_at | TEXT |

## Sinkronisasi Data

Cloud Firestore digunakan untuk menyimpan data pengguna berdasarkan akun, sedangkan SQLite digunakan untuk penyimpanan dan cache lokal.

Data favorit dan catatan resep disimpan berdasarkan UID pengguna. Ketika pengguna login kembali menggunakan akun yang sama, aplikasi mengambil data dari Firestore dan menyinkronkannya ke penyimpanan lokal.

## Build Aplikasi

### APK Release

```bash
flutter build apk --release
```

### Android App Bundle (AAB)

```bash
flutter build appbundle --release
```

## Riwayat Pengembangan

## Riwayat Commit

| Tanggal | Pesan Commit |
|---|---|
| 24 Desember | Integration Testing |
| 24 Desember | Perbaikan Navigasi |
| 23 Desember | menambahkan fitur gambar |
| 23 Desember | Merge Dapurkos project |
| 23 Desember | Update Dapurkos |
| 23 Desember | mengubah habit_track jadi dapurkos |
| 22 Desember | menambahkan desain login, dashboard, dan beberapa menu lainnya |

## Release

Versi final: `v1.0.0`


## Repository

https://github.com/amiakmal557442/Dapurkos