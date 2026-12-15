# PRD — Classic Car Catalog

**Versi:** 1.1  
**Status:** Acuan implementasi proyek kuliah  
**Platform:** Android 10+ dan iOS 15+  
**Teknologi:** Flutter dan Dart

## 1. Tujuan

Classic Car Catalog adalah aplikasi katalog mobil klasik untuk penggemar dan kolektor. Aplikasi membantu pengguna melihat informasi mobil, mencari dan menyaring katalog, menyimpan favorit, serta membandingkan spesifikasi.

Aplikasi harus dapat digunakan secara offline. Tidak ada backend atau akun daring.

## 2. Pengguna dan ruang lingkup

**Pengguna utama:** penggemar mobil klasik, kolektor, dan pengguna yang ingin mengenal mobil klasik.

**Fitur yang dibuat:**
- Katalog lokal berisi minimal 20 mobil klasik.
- Home, Search, Favorites, Profile, dan halaman Detail Mobil.
- Galeri foto lokal.
- Pencarian, filter gabungan, dan sorting.
- Favorit yang tersimpan di perangkat.
- Perbandingan spesifikasi maksimal tiga mobil.
- Profil lokal sederhana yang dapat diedit.
- Bahasa Indonesia dan Inggris.
- Tema terang dan gelap yang dipilih manual.
- Sumber informasi dan foto yang dapat diperiksa.

**Di luar ruang lingkup:** backend, REST API, database server, login, sinkronisasi antarperangkat, panel admin, pembaruan harga otomatis, transaksi jual-beli, dan pengeditan katalog dari aplikasi. Katalog diperbarui melalui kode dan aset proyek.

## 3. Platform dan penyimpanan

- Gunakan Flutter stable dan dependensi yang kompatibel dengan Android 10+ serta iOS 15+.
- Gunakan Material Design dan layout yang menyesuaikan ukuran layar.
- Simpan data mobil dan gambar sebagai bagian dari aplikasi. Fitur katalog inti tidak boleh memerlukan internet.
- Gunakan `SharedPreferences` untuk ID favorit, profil sederhana, bahasa, dan tema.
- Jangan mengirim data profil ke server. Profil bukan akun terautentikasi.
- Catat versi Flutter dan dependensi yang dipakai.

## 4. Navigasi dan layar

Navigasi utama menggunakan Bottom Navigation Bar dengan empat tab: **Home, Search, Favorites, Profile**. Detail dibuka dari item katalog. Fitur Compare dapat diakses dengan jelas dari Home atau Detail.

### Home
Tampilkan katalog dalam daftar atau grid. Kartu menampilkan foto utama, nama model, merek, tahun, dan rating jika tersedia. Memilih kartu membuka detail mobil tersebut.

### Search
- Cari berdasarkan nama model atau merek; pencarian mendukung sebagian teks dan tidak peka huruf besar/kecil.
- Filter yang tersedia: merek, tahun/rentang tahun, negara asal, kapasitas mesin, bahan bakar, harga, dan rating.
- Filter boleh digabungkan; hasil harus memenuhi semua filter aktif (logika AND).
- Sediakan reset filter dan pesan ketika tidak ada hasil.
- Sorting: nama A–Z, tahun naik/turun, rating tinggi/rendah, serta harga naik/turun jika angka dan mata uang dapat dibandingkan dengan benar.
- Data kosong tidak dianggap cocok untuk filter atribut terkait. Jangan membandingkan harga lintas mata uang tanpa aturan konversi.

### Favorites
Tampilkan mobil yang disimpan sebagai favorit. Pengguna dapat membuka detail dan menghapus favorit. Tampilkan pesan yang jelas jika daftar kosong. Simpan ID mobil, bukan salinan seluruh objek.

### Detail Mobil
Tampilkan bagian berikut:
- Identitas: nama, merek, tahun produksi, negara asal.
- Spesifikasi: kapasitas mesin (cc), transmisi, tenaga maksimum, dan bahan bakar.
- Orisinalitas dan kondisi jika informasinya tersedia.
- Harga referensi, mata uang, tanggal, dan sumber jika tersedia.
- Sejarah singkat, dimensi, bobot, dan konfigurasi mesin jika tersedia.
- Sumber informasi dan foto.

Sediakan aksi favorit, buka galeri, dan tambah/hapus dari Compare. Jangan menebak data yang tidak tersedia.

### Galeri
Sediakan swipe antarfoto, thumbnail, indikator foto, dan tampilan layar penuh. Zoom boleh diterapkan jika stabil dan sesuai. Semua foto katalog harus berupa aset lokal. Gunakan placeholder jika foto tidak tersedia atau izin penggunaannya tidak jelas.

### Compare
Bandingkan satu sampai tiga mobil dalam tabel berdampingan. Baris memuat nama, merek, tahun, negara asal, kapasitas mesin, transmisi, tenaga, bahan bakar, orisinalitas, harga, dan rating jika tersedia. Tabel dapat digulir horizontal pada layar kecil. Tolak mobil keempat dengan pesan yang jelas. Pilihan Compare tidak wajib disimpan setelah aplikasi ditutup.

### Profile
Sediakan nama pengguna yang dapat diedit, email opsional, bahasa, dan tema. Foto profil opsional dan hanya dibuat jika penyimpanan lokalnya dapat diandalkan. Nama tidak boleh kosong atau hanya berisi spasi; email divalidasi jika diisi. Simpan perubahan secara lokal.

## 5. Data mobil

Setiap mobil memiliki ID unik dan stabil. Model `Car` dapat menggunakan field berikut:

| Field | Tipe | Catatan |
|---|---|---|
| `id` | `String` | ID unik |
| `name`, `brand` | `String` | Nama model dan merek |
| `productionYear` | `int?` | Tahun produksi |
| `countryOfOrigin` | `String?` | Negara asal |
| `mainImagePath` | `String?` | Aset foto utama |
| `galleryImagePaths` | `List<String>` | Aset galeri |
| `engineCapacityCc` | `int?` | Kapasitas mesin |
| `transmission`, `fuelType` | `String?` | Transmisi dan bahan bakar |
| `maxHorsepower` | `String?` | Nilai beserta satuan |
| `collectorRating` | `double?` | Rating editorial 0–5 |
| `ratingRationale` | `String?` | Dasar penilaian |
| `originalityStatus`, `vehicleCondition` | `String?` | Jika ada sumber yang mendukung |
| `estimatedPriceDisplay` | `String?` | Teks harga untuk UI |
| `priceMin`, `priceMax` | `num?` | Angka untuk filter/sorting |
| `currencyCode` | `String?` | Contoh IDR atau USD |
| `priceReferenceDate` | `String?` | Format `YYYY-MM-DD` |
| `priceSource` | `String?` | Sumber harga |
| `shortHistory` | `String?` | Sejarah singkat |
| `dimensions`, `weight`, `engineConfiguration` | `String?` | Jika tersedia |
| `informationSources` | `List<SourceReference>` | Sumber informasi |
| `photoSources` | `List<SourceReference>` | Sumber dan izin foto |

`SourceReference` memuat judul, penerbit (opsional), URL (opsional), tanggal akses (opsional), dan lisensi/keterangan izin foto (jika relevan).

Gunakan nilai nullable untuk data yang tidak diketahui. UI menampilkan **“Data belum tersedia”** atau **“Data not available”**, bukan `null`. Simpan angka sebagai angka jika akan dipakai untuk filter atau sorting.

## 6. Aturan kualitas data

- Isi katalog dengan minimal 20 mobil. Nama, merek, tahun, spesifikasi, dan sejarah harus diperiksa melalui sumber yang dapat ditelusuri.
- Jangan mengarang spesifikasi, harga, kondisi, status orisinalitas, atau sumber.
- Gunakan foto yang memiliki lisensi atau izin penggunaan yang sesuai. Catat sumber dan lisensinya; jika tidak jelas, gunakan placeholder.
- Rating adalah penilaian editorial pengembang, bukan rating pengguna atau standar pasar. Jelaskan metode yang konsisten di dokumentasi. Jika dasar penilaian tidak cukup, kosongkan rating.
- Harga adalah referensi, bukan jaminan nilai transaksi. Cantumkan mata uang, sumber, dan tanggal jika tersedia.
- Optimalkan aset gambar agar ukuran aplikasi dan penggunaan memori tetap wajar.

## 7. Tampilan dan aksesibilitas

Gunakan gaya retro klasik yang rapi; foto kendaraan dan informasi harus menjadi fokus. Hindari dekorasi yang mengganggu keterbacaan. Tema terang dan gelap harus memiliki kontras memadai. Layout harus tetap dapat digunakan pada layar kecil dan saat ukuran teks sistem diperbesar. Beri label aksesibilitas pada kontrol penting dan deskripsi pada gambar yang menyampaikan informasi.

## 8. Persyaratan dan kriteria penerimaan

| ID | Kriteria yang harus dipenuhi |
|---|---|
| FR-01 | Katalog lokal memuat minimal 20 mobil dengan ID unik. |
| FR-02 | Item katalog membuka detail mobil yang benar. |
| FR-03 | Pencarian nama/merek mendukung teks sebagian dan variasi kapitalisasi. |
| FR-04 | Filter gabungan memakai logika AND dan dapat di-reset. |
| FR-05 | Sorting yang tersedia konsisten; harga lintas mata uang tidak dibandingkan langsung. |
| FR-06 | Favorit dapat ditambah/dihapus dan bertahan setelah aplikasi dibuka ulang. |
| FR-07 | Galeri mendukung swipe, thumbnail, dan layar penuh; zoom jika stabil. |
| FR-08 | Compare menampilkan 1–3 mobil dan menolak mobil keempat. |
| FR-09 | Profil lokal dapat diedit dan tersimpan. |
| FR-10 | Bahasa Indonesia/Inggris dan tema terang/gelap dapat dipilih serta tersimpan. |
| FR-11 | Data kosong ditampilkan dengan label sesuai bahasa aktif. |
| FR-12 | Sumber informasi dan foto dicatat; foto memiliki izin yang sesuai. |
| FR-13 | Fitur inti dapat digunakan offline setelah aplikasi terpasang. |
| FR-14 | UI dapat digunakan pada ukuran layar berbeda dan dengan teks diperbesar. |
| FR-15 | Alur utama berjalan tanpa crash pada pengujian yang dilakukan. |

## 9. Pengujian

**Unit test:** pencarian, filter tunggal/gabungan, sorting, batas Compare, ID favorit, dan penanganan data kosong.

**Pengujian manual:** buka katalog/detail; uji galeri; cari dan reset filter; ubah sorting; tambah/hapus favorit lalu restart; bandingkan 1–4 mobil; edit profil; ubah bahasa dan tema lalu restart; uji mode pesawat; periksa teks besar dan kedua tema.

Uji Android 10+ pada perangkat/emulator yang tersedia. Uji iOS 15+ jika perangkat atau lingkungan macOS/Xcode tersedia. Jangan mengklaim pengujian platform yang tidak dijalankan; catat keterbatasannya.

## 10. Struktur proyek yang disarankan

```text
lib/
  main.dart
  app/
  models/
    car.dart
    source_reference.dart
  data/
    car_catalog.dart
  services/
    local_storage_service.dart
  features/
    home/
    search/
    favorites/
    profile/
    car_detail/
    compare/
  shared/widgets/

assets/
  images/cars/
  images/placeholders/
```

Struktur boleh disesuaikan selama model, data, penyimpanan, fitur, dan widget bersama tetap mudah dipahami.

## 11. Hasil akhir proyek

- Source code Flutter dan aset lokal.
- Dataset minimal 20 mobil beserta sumber data/foto.
- `pubspec.yaml` yang benar.
- README berisi cara setup, menjalankan, dan memperbarui katalog.
- Catatan hasil pengujian dan keterbatasan.
- Laporan/presentasi sesuai ketentuan kuliah.
- ZIP source code setelah `flutter clean`, tanpa cache/build yang tidak diperlukan dan tanpa menghilangkan aset atau konfigurasi penting.

## 12. Asumsi implementasi

Batas nilai filter, cara menangani harga yang berbeda mata uang, dan package zoom diputuskan saat implementasi. Foto profil bersifat opsional. Pilihan Compare tidak perlu persisten. Keputusan tersebut tidak boleh menambah backend atau memperluas ruang lingkup utama.
