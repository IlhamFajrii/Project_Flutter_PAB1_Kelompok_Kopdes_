<div align="center">

<img src="assets/images/app_icon.png" alt="Classic Archive" width="96" />

# Classic Archive

Katalog mobil klasik offline untuk penggemar dan kolektor otomotif.

[![Flutter](https://img.shields.io/badge/Flutter-stable-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-%5E3.13.4-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Material 3](https://img.shields.io/badge/Material-Design-757575?logo=materialdesign&logoColor=white)](https://m3.material.io)
[![SharedPreferences](https://img.shields.io/badge/shared__preferences-2.5.6-4CAF50)](https://pub.dev/packages/shared_preferences)
[![Android](https://img.shields.io/badge/Android-10%2B%20(API%2029)-3DDC84?logo=android&logoColor=white)](https://developer.android.com)
[![iOS](https://img.shields.io/badge/iOS-15%2B-000000?logo=apple&logoColor=white)](https://developer.apple.com/ios/)
[![Windows](https://img.shields.io/badge/Windows-desktop-0078D6?logo=windows&logoColor=white)](https://learn.microsoft.com/windows/)
[![Lints](https://img.shields.io/badge/lints-flutter__lints%206.0-blue)](https://pub.dev/packages/flutter_lints)
[![Offline](https://img.shields.io/badge/mode-100%25%20offline-542D32)](#)

</div>

Classic Archive (sebelumnya *Classic Car Catalog*) dibuat dengan Flutter dan Dart. Aplikasi ini tidak memakai backend atau akun daring. Data mobil dan semua foto dibundel di dalam aplikasi, sedangkan favorit, profil, tema, dan bahasa disimpan di perangkat lewat `SharedPreferences`.

## Daftar isi

- [Fitur](#fitur)
- [Animasi dan interaksi](#animasi-dan-interaksi)
- [Tech stack](#tech-stack)
- [Memulai](#memulai)
- [Struktur proyek](#struktur-proyek)
- [Data dan variabel](#data-dan-variabel)
- [Inventaris 22 mobil](#inventaris-22-mobil)
- [Mengganti foto mobil](#mengganti-foto-mobil)
- [Menambah mobil ke katalog](#menambah-mobil-ke-katalog)
- [Sumber data, lisensi, dan rating](#sumber-data-lisensi-dan-rating)
- [Pengujian](#pengujian)
- [Dokumentasi](#dokumentasi)

## Fitur

**Katalog.** Ada 22 mobil klasik dari tahun 1954 sampai 1978. Setiap kartu menampilkan foto utama, model, merek, tahun produksi, rating editorial, dan spesifikasi ringkas. Di bagian atas Beranda tersedia filter cepat per merek.

**Pencarian, filter, dan sorting.**
- Pencarian teks sebagian (case-insensitive) pada nama model dan merek.
- Filter gabungan dengan logika AND untuk merek, negara asal, bahan bakar, rentang tahun (slider), kapasitas mesin, rating minimum, dan harga maksimum.
- Setiap filter aktif tampil sebagai chip yang bisa dihapus satu per satu, dan semua filter bisa direset sekaligus.
- Tujuh opsi urutan: nama (A–Z), tahun terbaru/tertua, rating tertinggi/terendah, dan harga tertinggi/terendah.
- Mobil yang tidak punya data pada atribut tertentu tidak ikut lolos filter atribut tersebut.

**Detail mobil.** Halaman detail memuat identitas kendaraan, spesifikasi dan konfigurasi mesin, orisinalitas dan kondisi, harga referensi lelang, sejarah singkat, dimensi dan bobot, serta sumber informasi dan lisensi foto. Nilai yang kosong ditampilkan sebagai "Data belum tersedia" / "Data not available", tidak pernah sebagai `null`.

**Galeri foto.** Galeri mendukung swipe antarfoto, thumbnail, indikator titik, mode layar penuh, serta zoom dengan pinch atau double tap (`InteractiveViewer`).

**Perbandingan.** Satu sampai tiga mobil bisa dibandingkan dalam satu tabel. Mobil yang sama tidak bisa ditambahkan dua kali, dan mobil keempat ditolak dengan pesan peringatan. Di layar sempit, tabel bisa digulir ke samping.

**Favorit.** ID mobil favorit disimpan di perangkat, dan statusnya sama di Beranda, Pencarian, Detail, dan tab Favorit.

**Profil dan pengaturan.** Profil kolektor bersifat lokal: nama wajib diisi, email opsional tetapi formatnya divalidasi. Bahasa bisa dipilih antara Indonesia dan English. Tema bisa dipilih antara Classic Cream (terang) dan Vintage Dark (gelap).

## Animasi dan interaksi

Setiap layar punya animasi yang hidup, dengan gerakan yang melambat panjang lalu berhenti lembut dan pantulan kecil pada umpan balik sentuhan. Kurva dan durasinya diambil dari satu tempat, `lib/shared/widgets/motion.dart` (kelas `Motion`), jadi gerakan di semua layar konsisten.

| Bagian | Animasi |
|---|---|
| Layar pembuka | Siluet mobil meluncur masuk, lampu depan menyala, lalu wordmark muncul dari blur ke tajam. Peralihan ke aplikasi memakai efek zoom: layar pembuka membesar dan memudar, aplikasi muncul dari skala 94%. |
| Perpindahan halaman | Halaman baru meluncur dari kanan. Halaman di bawahnya bergeser sedikit, mengecil ke 96%, dan meredup. |
| Kartu ke detail | Foto mobil berpindah dari kartu ke header detail dengan `Hero`. |
| Navigasi bawah | Isi tab berganti dengan geser dan zoom halus. Ikon yang dipilih memantul, dan angka badge berganti dengan efek pop. |
| Beranda | Foto utama membesar pelan secara berulang (efek Ken Burns) dan bergerak lebih lambat dari scroll (parallax). Judul besar muncul bertahap dari blur ke fokus, dan angka statistik menghitung naik. |
| Kartu mobil | Foto bergerak parallax saat scroll. Kartu mengecil saat ditekan dan memantul saat dilepas. Menambah favorit memunculkan cincin kecil dan getar halus. Kartu muncul ulang bertahap saat filter berganti. |
| Detail | Header membesar dan sedikit blur saat ditarik ke bawah. Pergantian thumbnail memakai crossfade. Setiap bagian baru muncul saat masuk layar, dan sel spesifikasi menyusul satu per satu. |
| Pencarian dan favorit | Jumlah hasil bergulir naik atau turun saat berubah. Tombol region berganti warna secara halus. |
| Galeri | Foto bergeser dengan efek kedalaman saat di-swipe. Panel atas dan bawah meluncur keluar saat mode layar penuh. |
| Empty state dan profil | Elemen muncul bertahap, cincin emas di empty state berdenyut pelan, dan angka di profil menghitung naik. |

**Performa.** Animasi hanya mengubah transform dan opacity, tidak mengubah ukuran widget, sehingga tidak ada layout ulang di setiap frame. Foto yang bergerak (parallax dan efek Ken Burns) disimpan di layer sendiri dengan `RepaintBoundary`. Saat scroll, layer itu cukup digeser tanpa menggambar ulang fotonya. Struktur widget tetap sama sebelum dan sesudah animasi, jadi subtree tidak dibangun ulang dan isi form tidak hilang. Blur dipakai hanya pada judul besar dan layar pembuka. Untuk menilai kelancaran, jalankan aplikasi dengan `flutter run --profile`, karena mode debug selalu lebih lambat.

**Aksesibilitas.** Jika pengaturan sistem untuk mengurangi atau menghapus animasi aktif, animasi transisi dan animasi masuk dimatikan dan konten langsung tampil. Animasi latar yang berulang (kilau logo, efek Ken Burns, cincin di empty state) juga dimatikan saat widget test berjalan, supaya `pumpAndSettle` bisa selesai.

## Tech stack

| Komponen | Versi / nilai |
|---|---|
| Flutter SDK | channel stable (dikembangkan dengan 3.47.5) |
| Dart SDK | `^3.13.4` |
| Android | Android 10+ (`minSdk = 29`) |
| iOS | iOS 15+ (`IPHONEOS_DEPLOYMENT_TARGET = 15.0`) |
| Windows | Desktop, untuk pengembangan dan pengujian lokal |
| Penyimpanan lokal | `shared_preferences: ^2.5.6` |
| Lokalisasi | `flutter_localizations` (ID dan EN) |
| Ikon | `cupertino_icons: ^1.0.8`, Material Icons |
| Lint | `flutter_lints: ^6.0.0` |

## Memulai

Prasyarat: Flutter SDK sudah terpasang. Cek dengan `flutter doctor`.

```bash
flutter pub get     # ambil dependensi
flutter analyze     # analisis statis
flutter test        # jalankan semua test
flutter run         # jalankan di emulator, perangkat, atau Windows desktop
```

## Struktur proyek

```text
lib/
├── main.dart                        # Entry point & inisialisasi layanan lokal
├── app/
│   ├── app.dart                     # MaterialApp & bottom navigation
│   ├── localization.dart            # Kamus teks ID & EN
│   └── theme.dart                   # Tema terang & gelap
├── models/
│   ├── car.dart                     # Model Car (field nullable + helper)
│   └── source_reference.dart        # Model referensi sumber & lisensi foto
├── data/
│   └── car_catalog.dart             # Dataset lokal 22 mobil
├── services/
│   ├── local_storage_service.dart   # Persistensi SharedPreferences
│   └── compare_service.dart         # State perbandingan (maks. 3 mobil)
├── features/
│   ├── splash/splash_screen.dart    # Layar pembuka
│   ├── home/home_screen.dart        # Beranda, katalog, filter merek
│   ├── search/
│   │   ├── search_screen.dart       # Pencarian, modal filter, sorting
│   │   └── search_filter_state.dart # Logika murni search, filter AND, sort
│   ├── favorites/favorites_screen.dart
│   ├── car_detail/
│   │   ├── car_detail_screen.dart   # Detail lengkap mobil
│   │   └── gallery_screen.dart      # Galeri swipe, zoom, fullscreen
│   ├── compare/compare_screen.dart  # Tabel perbandingan
│   └── profile/profile_screen.dart  # Profil, tema, bahasa
└── shared/
    ├── transitions/page_transitions.dart  # Transisi halaman berlapis
    └── widgets/
        ├── car_card.dart
        ├── car_image_view.dart      # Gambar lokal + placeholder adaptif
        ├── dot_grid_background.dart # Tekstur latar dot grid
        ├── empty_state_view.dart
        ├── motion.dart              # Token gerak (Motion) & widget animasi
        ├── nullable_value_text.dart # Teks aman untuk nilai null
        └── wordmark.dart

assets/images/
├── app_icon.png                     # Ikon master 512×512
├── cars/                            # 88 foto mobil (4 per mobil)
└── placeholders/                    # Placeholder universal

test/
├── back_navigation_test.dart        # Navigasi kembali & state form
├── catalog_test.dart                # Integritas dataset
├── compare_service_test.dart        # Batas compare & duplikasi
├── flow_and_accessibility_test.dart # Alur navigasi, galeri, aksesibilitas
├── local_storage_service_test.dart  # Favorit, profil, tema, bahasa
├── search_filter_sort_test.dart     # Search, filter AND, sorting
├── splash_test.dart                 # Layar pembuka
└── widget_test.dart                 # Smoke test
```

## Data dan variabel

| Kategori | Jumlah | Sumber di kode |
|---|:---:|---|
| Entri mobil | 22 | `CarCatalog.cars` di `lib/data/car_catalog.dart` |
| Foto mobil | 88 | `main`, `front`, `side`, `interior` per mobil di `assets/images/cars/` |
| Ikon aplikasi | 1 | `assets/images/app_icon.png` |
| Placeholder foto | 1 | `assets/images/placeholders/car_placeholder.png` |
| Rujukan sumber | 44+ | Arsip pabrikan/museum dan panduan harga lelang |
| Bahasa | 2 | `id` dan `en` di `lib/app/localization.dart` |
| Variabel model data | 32 | 27 di `Car` + 5 di `SourceReference` |
| Variabel state aplikasi | 14 | 4 profil/preferensi + 1 favorit + 1 compare + 8 filter/sort |
| **Total variabel** | **46** | |

Ke-22 mobil berasal dari tujuh negara: AS, Jerman, Inggris, Italia, Jepang, Prancis, dan Swedia. Semua foto ada di dalam aplikasi, jadi tidak ada yang diunduh dari jaringan.

<details>
<summary><b>Model <code>Car</code>: 27 variabel</b> (<code>lib/models/car.dart</code>)</summary>

| No | Variabel | Tipe | Kategori | Keterangan |
|:--:|---|---|---|---|
| 1 | `id` | `String` | Wajib | ID unik, mis. `ford_mustang_1965` |
| 2 | `name` | `String` | Wajib | Nama model |
| 3 | `brand` | `String` | Wajib | Merek |
| 4 | `productionYear` | `int?` | Identitas | Tahun produksi (1900–2000) |
| 5 | `countryOfOrigin` | `String?` | Identitas | Negara asal, dipakai filter |
| 6 | `mainImagePath` | `String?` | Visual | Foto utama di kartu & thumbnail |
| 7 | `galleryImagePaths` | `List<String>` | Visual | Foto galeri (depan, samping, interior) |
| 8 | `engineCapacityCc` | `int?` | Mesin | Kapasitas mesin (cc) untuk filter |
| 9 | `transmission` | `String?` | Mesin | Tipe & jumlah gigi |
| 10 | `fuelType` | `String?` | Mesin | Jenis bahan bakar untuk filter |
| 11 | `maxHorsepower` | `String?` | Mesin | Mis. `200 hp @ 5500 rpm` |
| 12 | `engineConfiguration` | `String?` | Mesin | V8, Boxer-6, Rotary, dsb. |
| 13 | `dimensions` | `String?` | Dimensi | P × L × T (mm) |
| 14 | `weight` | `String?` | Dimensi | Bobot kosong |
| 15 | `originalityStatus` | `String?` | Kondisi | *Matching numbers*, restorasi |
| 16 | `vehicleCondition` | `String?` | Kondisi | Grade 1–4 |
| 17 | `collectorRating` | `double?` | Rating | 0.0–5.0 |
| 18 | `ratingRationale` | `String?` | Rating | Alasan nilai editorial |
| 19 | `estimatedPriceDisplay` | `String?` | Valuasi | Teks harga referensi |
| 20 | `priceMin` | `num?` | Valuasi | Batas bawah harga (USD) |
| 21 | `priceMax` | `num?` | Valuasi | Batas atas harga (USD) |
| 22 | `currencyCode` | `String?` | Valuasi | Kode mata uang (`USD`) |
| 23 | `priceReferenceDate` | `String?` | Valuasi | Tanggal referensi harga |
| 24 | `priceSource` | `String?` | Valuasi | Sumber lelang / price guide |
| 25 | `shortHistory` | `String?` | Sejarah | Sejarah singkat model |
| 26 | `informationSources` | `List<SourceReference>` | Rujukan | Sumber informasi |
| 27 | `photoSources` | `List<SourceReference>` | Rujukan | Sumber & lisensi foto |

</details>

<details>
<summary><b>Model <code>SourceReference</code>: 5 variabel</b> (<code>lib/models/source_reference.dart</code>)</summary>

| No | Variabel | Tipe | Keterangan |
|:--:|---|---|---|
| 28 | `title` | `String` | Judul dokumen atau foto |
| 29 | `publisher` | `String?` | Institusi, museum, atau penerbit |
| 30 | `url` | `String?` | Tautan rujukan |
| 31 | `accessDate` | `String?` | Tanggal akses (`YYYY-MM-DD`) |
| 32 | `license` | `String?` | Lisensi atau izin pakai |

</details>

<details>
<summary><b>State aplikasi: 14 variabel</b></summary>

`LocalStorageService` (`lib/services/local_storage_service.dart`)

| No | Variabel | Tipe | Keterangan |
|:--:|---|---|---|
| 33 | `userName` | `String` | Nama kolektor, wajib (default `'Arsiparis Koleksi'`) |
| 34 | `userEmail` | `String?` | Email opsional, divalidasi regex |
| 35 | `isDarkMode` | `bool` | `true` = Vintage Dark, `false` = Classic Cream |
| 36 | `localeCode` | `String` | `'id'` atau `'en'` |
| 37 | `_favoriteCarIds` | `Set<String>` | ID favorit, disimpan via `SharedPreferences` |

`CompareService` (`lib/services/compare_service.dart`)

| No | Variabel | Tipe | Keterangan |
|:--:|---|---|---|
| 38 | `_selectedCars` | `List<Car>` | Mobil yang dibandingkan (1–3) |

`SearchFilterState` (`lib/features/search/search_filter_state.dart`)

| No | Variabel | Tipe | Keterangan |
|:--:|---|---|---|
| 39 | `query` | `String` | Kata kunci pencarian |
| 40 | `selectedBrands` | `Set<String>` | Filter merek |
| 41 | `selectedCountries` | `Set<String>` | Filter negara asal |
| 42 | `selectedFuels` | `Set<String>` | Filter bahan bakar |
| 43 | `yearRange` | `RangeValues?` | Rentang tahun produksi |
| 44 | `minRating` | `double?` | Rating minimum (0.0–5.0) |
| 45 | `maxPriceUsd` | `double?` | Harga maksimum (USD) |
| 46 | `sortBy` | `SortByOption` | Urutan aktif (7 opsi) |

</details>

## Inventaris 22 mobil

Setiap mobil punya empat foto di `assets/images/cars/` dengan pola `<id>_main.png`, `<id>_front.png`, `<id>_side.png`, dan `<id>_interior.png`.

| No | ID | Merek & model | Tahun | Asal |
|:--:|---|---|:---:|:---:|
| 1 | `ford_mustang_1965` | Ford Mustang Fastback 2+2 | 1965 | AS |
| 2 | `porsche_911_carrera_rs_1973` | Porsche 911 Carrera RS 2.7 | 1973 | Jerman |
| 3 | `jaguar_e_type_1961` | Jaguar E-Type Series 1 3.8 Roadster | 1961 | Inggris |
| 4 | `chevrolet_corvette_c2_1963` | Chevrolet Corvette Sting Ray Split-Window | 1963 | AS |
| 5 | `mercedes_benz_300_sl_1954` | Mercedes-Benz 300 SL Gullwing Coupe | 1954 | Jerman |
| 6 | `aston_martin_db5_1964` | Aston Martin DB5 Grand Tourer | 1964 | Inggris |
| 7 | `toyota_2000gt_1967` | Toyota 2000GT Coupe | 1967 | Jepang |
| 8 | `ferrari_250_gto_1962` | Ferrari 250 GTO Competizione | 1962 | Italia |
| 9 | `bmw_2002_turbo_1974` | BMW 2002 Turbo | 1974 | Jerman |
| 10 | `alfa_romeo_giulia_sprint_gta_1965` | Alfa Romeo Giulia Sprint GTA | 1965 | Italia |
| 11 | `volkswagen_beetle_1967` | Volkswagen Beetle 1500 (Käfer) | 1967 | Jerman |
| 12 | `datsun_240z_1970` | Datsun 240Z (Fairlady Z) | 1970 | Jepang |
| 13 | `lamborghini_miura_p400_1968` | Lamborghini Miura P400 | 1968 | Italia |
| 14 | `dodge_charger_rt_1969` | Dodge Charger R/T 440 Magnum | 1969 | AS |
| 15 | `shelby_cobra_427_1965` | Shelby Cobra 427 S/C (CSX3000) | 1965 | AS |
| 16 | `citroen_ds19_1955` | Citroën DS 19 Pallas | 1955 | Prancis |
| 17 | `volvo_p1800_1961` | Volvo P1800 Coupe Jensen | 1961 | Swedia |
| 18 | `mazda_cosmo_sport_1967` | Mazda Cosmo Sport 110S Series I | 1967 | Jepang |
| 19 | `alpine_a110_1971` | Alpine A110 1600S Berlinette | 1971 | Prancis |
| 20 | `toyota_land_cruiser_fj40_1978` | Toyota Land Cruiser FJ40 Hardtop | 1978 | Jepang |
| 21 | `mini_cooper_s_1965` | Austin Mini Cooper S 1275 | 1965 | Inggris |
| 22 | `lancia_stratos_hf_1974` | Lancia Stratos HF Stradale | 1974 | Italia |

## Mengganti foto mobil

**Cara 1: timpa file aset.** Simpan gambar baru dengan nama file yang sama, misalnya `assets/images/cars/ford_mustang_1965_main.png`, lalu lakukan hot restart (`R` di terminal Flutter).

**Cara 2: ubah path di kode.** Taruh gambar di `assets/images/cars/` dengan nama apa saja, lalu ubah `mainImagePath` atau `galleryImagePaths` milik mobil tersebut di `lib/data/car_catalog.dart`:

```dart
mainImagePath: 'assets/images/cars/custom_mustang.png',
```

> [!TIP]
> Gunakan rasio 16:9 atau 4:3 dengan resolusi minimal 800 × 600 px. Format yang didukung: PNG, JPG/JPEG, dan WebP.

## Menambah mobil ke katalog

Tambahkan objek `Car` ke list `CarCatalog.cars` di `lib/data/car_catalog.dart`:

```dart
Car(
  id: 'nama_merek_model_tahun',           // huruf kecil + garis bawah, harus unik
  name: 'Nama Model Mobil',
  brand: 'Merek',
  productionYear: 1968,
  countryOfOrigin: 'Negara',
  mainImagePath: 'assets/images/cars/id_main.png',
  galleryImagePaths: [
    'assets/images/cars/id_front.png',
    'assets/images/cars/id_side.png',
    'assets/images/cars/id_interior.png',
  ],
  engineCapacityCc: 3000,
  transmission: 'Manual 4-speed',
  fuelType: 'Bensin (Gasoline)',
  maxHorsepower: '200 hp @ 5500 rpm',
  collectorRating: 4.7,                    // 0.0 - 5.0
  ratingRationale: 'Alasan penilaian editorial...',
  originalityStatus: 'Status orisinalitas...',
  vehicleCondition: 'Kondisi kendaraan...',
  estimatedPriceDisplay: '$50,000 - $80,000 USD',
  priceMin: 50000,                         // angka untuk filter/sorting
  priceMax: 80000,
  currencyCode: 'USD',
  priceReferenceDate: '2024-01-01',        // YYYY-MM-DD
  priceSource: 'Nama Sumber Lelang / Price Guide',
  shortHistory: 'Ulasan sejarah singkat...',
  dimensions: '4500 mm x 1700 mm x 1300 mm',
  weight: '1200 kg',
  engineConfiguration: 'Konfigurasi mesin...',
  informationSources: [
    SourceReference(
      title: 'Judul Dokumen / Arsip',
      publisher: 'Penerbit Resmi / Museum',
      url: 'https://...',
      accessDate: '2024-02-01',
    ),
  ],
  photoSources: [
    SourceReference(
      title: 'Judul Aset Foto',
      publisher: 'Arsip Kolektor / Studio',
      license: 'Lisensi Penggunaan',
    ),
  ],
),
```

Simpan fotonya di `assets/images/cars/`. Kalau foto belum ada, pakai `assets/images/placeholders/car_placeholder.png`. Setelah itu jalankan `flutter test`, karena `catalog_test.dart` memeriksa keunikan ID dan validitas atribut.

## Sumber data, lisensi, dan rating

**Spesifikasi dan sejarah** diambil dari arsip pabrikan dan museum: Ford Heritage Vault, Porsche Museum & Classic Archives, Jaguar Daimler Heritage Trust, GM Heritage Center, Mercedes-Benz Classic Archives, Aston Martin Heritage Trust, Toyota Automobile Museum, Land Cruiser Heritage Museum, Ferrari Classiche, BMW Group Classic, Museo Storico Alfa Romeo, Lamborghini Polo Storico, dan British Motor Museum Gaydon.

**Harga** adalah referensi historis dari Hagerty Price Guide, RM Sotheby's, Gooding & Company, Bonhams, Mecum Auctions, dan Bring a Trailer. Angka ini untuk edukasi, bukan patokan transaksi.

**Rating editorial (0.0–5.0)** ditentukan pengembang dengan empat pertimbangan:
- peran model dalam sejarah industri, balap, atau film;
- inovasi teknik pada masanya, misalnya injeksi mekanik Bosch pada 300 SL, suspensi hidropneumatik Citroën DS, mesin rotary Mazda Cosmo, dan spoiler ducktail Porsche RS;
- jumlah unit yang diproduksi;
- minat dan nilai koleksi di pasar internasional.

**Foto** disimpan lokal di dalam aplikasi, dengan lisensi Creative Commons (CC BY-SA / CC BY-NC) atau lisensi dokumenter non-komersial untuk keperluan akademik. Detail lisensi per foto ada di field `photoSources`.

## Pengujian

```bash
flutter test
```

| File | Cakupan |
|---|---|
| `catalog_test.dart` | Jumlah katalog (≥ 20), keunikan ID, atribut numerik, ketersediaan sumber |
| `compare_service_test.dart` | Tambah 1–3 mobil, tolak duplikat, tolak mobil ke-4, hapus/bersihkan |
| `search_filter_sort_test.dart` | Pencarian sebagian, filter tunggal & gabungan AND, reset, 7 sorting |
| `local_storage_service_test.dart` | Favorit, validasi profil, tema, bahasa |
| `flow_and_accessibility_test.dart` | `NullableValueText`, navigasi detail, galeri, tabel compare |
| `back_navigation_test.dart` | Navigasi kembali dan state form yang belum disimpan |
| `splash_test.dart` | Layar pembuka dan peralihannya ke aplikasi |
| `widget_test.dart` | Smoke test inisialisasi dan tab |

Status platform:
- **Android**: `minSdk = 29`, `targetSdk` mengikuti Flutter.
- **Windows**: diuji langsung di Windows 11.
- **iOS**: target iOS 15 sudah dikonfigurasi di Xcode Runner, tetapi belum di-build di simulator karena pengembangan dilakukan tanpa macOS.

Layout sudah dicek di layar 320–360 dp sampai tablet. Grid spesifikasi memakai `Expanded` dengan elipsis dua baris, thumbnail berukuran tetap 82 × 68 px, `CarImageView` menampilkan ikon tanpa teks pada ukuran di bawah 65 px, dan tabel perbandingan bisa digulir ke samping.

## Dokumentasi

- [`docs/prd.md`](docs/prd.md): product requirements document
- [`docs/TASKS.md`](docs/TASKS.md): daftar tugas implementasi
