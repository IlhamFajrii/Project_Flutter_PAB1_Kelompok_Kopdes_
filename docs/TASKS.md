# TASKS — Classic Car Catalog

Gunakan daftar ini bersama `prd.md`. Kerjakan berurutan, periksa proyek yang sudah ada sebelum mengubah file, dan tandai `[x]` hanya setelah pekerjaan benar-benar selesai dan diverifikasi. Jika suatu bagian tidak bisa diuji di lingkungan saat ini, biarkan belum selesai dan tulis alasannya.

## 0. Periksa lingkungan dan proyek

- [ ] Baca seluruh `prd.md` dan `TASKS.md`.
- [ ] Periksa isi folder proyek sebelum membuat atau menimpa file.
- [ ] Jalankan `flutter --version` dan `flutter doctor`.
- [ ] Periksa apakah proyek Flutter sudah ada. Jika sudah, pertahankan pekerjaan yang masih relevan.
- [ ] Catat masalah toolchain yang menghalangi build atau pengujian.

**Selesai jika:** kondisi awal proyek dan toolchain sudah diketahui.

## 1. Siapkan proyek Flutter

- [ ] Buat proyek Flutter hanya jika belum ada.
- [ ] Pastikan konfigurasi Android dan iOS sesuai target PRD.
- [ ] Buat struktur folder yang sederhana untuk model, data, fitur, layanan, dan widget bersama.
- [ ] Tambahkan aset gambar ke `pubspec.yaml`.
- [ ] Tambahkan `shared_preferences` dan dependensi lain hanya jika memang diperlukan.
- [ ] Jalankan `flutter pub get`, lalu jalankan aplikasi awal di target yang tersedia.

**Selesai jika:** aplikasi dasar dapat dijalankan dan dependensi terpasang.

## 2. Buat model dan dataset

- [ ] Buat model `Car` sesuai `prd.md`, dengan tipe nullable untuk data yang mungkin tidak tersedia.
- [ ] Buat model `SourceReference`.
- [ ] Buat dataset lokal berisi minimal 20 mobil klasik dengan ID unik dan stabil.
- [ ] Verifikasi informasi yang dicantumkan menggunakan sumber yang dapat diperiksa.
- [ ] Jangan mengarang spesifikasi, harga, kondisi, orisinalitas, rating, atau sumber.
- [ ] Tambahkan sumber informasi dan catatan lisensi/izin untuk setiap foto yang digunakan.
- [ ] Gunakan placeholder lokal jika izin foto tidak jelas atau foto yang layak tidak tersedia.
- [ ] Pastikan nilai numerik yang dipakai untuk filter/sorting disimpan sebagai angka.
- [ ] Buat test sederhana untuk jumlah katalog dan ID duplikat.

**Selesai jika:** tersedia minimal 20 entri, ID tidak duplikat, dan sumber/aset terdokumentasi.

## 3. Buat tema dan lokalisasi

- [ ] Buat tema retro klasik yang rapi dengan tema terang dan gelap.
- [ ] Pastikan teks dan kontrol terbaca pada kedua tema.
- [ ] Siapkan lokalisasi Bahasa Indonesia dan Inggris.
- [ ] Pusatkan teks UI, termasuk tombol, filter, validasi, pesan kosong, dan label data kosong.
- [ ] Buat widget bersama seperlunya untuk kartu mobil, tombol favorit, label data kosong, dan keadaan kosong.
- [ ] Pastikan teks besar tidak membuat konten utama terpotong.

**Selesai jika:** tema dan dua bahasa dapat digunakan pada seluruh layar yang sudah dibuat.

## 4. Buat navigasi dan Home

- [ ] Buat Bottom Navigation Bar dengan empat tab: Home, Search, Favorites, Profile.
- [ ] Buat kartu katalog yang menampilkan foto, nama, merek, tahun, dan rating jika tersedia.
- [ ] Buka detail saat kartu dipilih.
- [ ] Sediakan akses yang jelas ke Compare.
- [ ] Periksa navigasi kembali pada Android dan alur yang tersedia di iOS.

**Selesai jika:** tab utama berfungsi dan kartu membuka detail yang benar.

## 5. Buat Detail dan galeri

- [ ] Tampilkan identitas, spesifikasi, kondisi/orisinalitas jika tersedia, harga referensi, sejarah, dimensi, dan sumber.
- [ ] Tampilkan label data kosong sesuai bahasa aktif; jangan tampilkan teks `null`.
- [ ] Sediakan aksi favorit dan tambah/hapus dari Compare.
- [ ] Buat galeri swipe dengan thumbnail dan indikator foto.
- [ ] Tambahkan tampilan layar penuh.
- [ ] Tambahkan zoom hanya jika stabil dan kompatibel.
- [ ] Pastikan gambar dibaca dari aset lokal dan galeri tetap bekerja offline.

**Selesai jika:** detail menggunakan data mobil yang benar dan galeri berjalan tanpa internet.

## 6. Buat Search, filter, dan sorting

- [ ] Cari berdasarkan nama model dan merek; dukung teks sebagian dan variasi kapitalisasi.
- [ ] Tambahkan filter merek, tahun/rentang tahun, negara asal, kapasitas mesin, bahan bakar, harga, dan rating.
- [ ] Izinkan filter digabungkan dengan logika AND.
- [ ] Sediakan reset filter dan indikator filter aktif.
- [ ] Tambahkan sorting nama A–Z, tahun naik/turun, rating tinggi/rendah, dan harga naik/turun jika dapat dibandingkan dengan benar.
- [ ] Tentukan penanganan nilai kosong yang konsisten.
- [ ] Jangan membandingkan harga dengan mata uang berbeda tanpa konversi yang jelas.
- [ ] Tampilkan pesan saat hasil kosong.

**Selesai jika:** pencarian, filter tunggal/gabungan, reset, dan sorting bekerja pada dataset lokal.

## 7. Buat Favorites dan penyimpanan lokal

- [ ] Simpan ID favorit menggunakan `SharedPreferences`.
- [ ] Sinkronkan status favorit di Home, Search, Detail, dan Favorites.
- [ ] Buat aksi tambah/hapus favorit.
- [ ] Tampilkan keadaan kosong pada Favorites.
- [ ] Tangani ID favorit yang tidak ditemukan dalam dataset.
- [ ] Uji data favorit setelah aplikasi ditutup dan dibuka kembali.

**Selesai jika:** favorit konsisten dan persisten.

## 8. Buat Compare

- [ ] Izinkan pengguna memilih satu sampai tiga mobil.
- [ ] Cegah ID mobil yang sama ditambahkan dua kali.
- [ ] Tolak mobil keempat dan tampilkan pesan yang jelas.
- [ ] Tampilkan spesifikasi berdampingan dalam tabel.
- [ ] Gunakan label data kosong dan pastikan nilai berada di kolom mobil yang benar.
- [ ] Sediakan aksi menghapus mobil dari perbandingan.
- [ ] Pastikan tabel dapat digulir horizontal pada layar kecil.

**Selesai jika:** perbandingan 1–3 mobil benar dan batas maksimum sudah diuji.

## 9. Buat Profile, bahasa, dan tema

- [ ] Buat profil lokal dengan nama dan email opsional.
- [ ] Validasi nama agar tidak kosong atau hanya berisi spasi; validasi email jika diisi.
- [ ] Foto profil opsional; lewati jika penyimpanan lokal tidak dapat dibuat dengan andal.
- [ ] Simpan profil sederhana menggunakan `SharedPreferences`.
- [ ] Sediakan pilihan Bahasa Indonesia/English dan pulihkan saat aplikasi dibuka.
- [ ] Sediakan pilihan tema terang/gelap dan pulihkan saat aplikasi dibuka.
- [ ] Pastikan perubahan bahasa dan tema berlaku di seluruh layar.
- [ ] Jangan menambahkan login, backend, atau pengiriman data ke server.

**Selesai jika:** profil dan preferensi tetap tersimpan setelah aplikasi dibuka ulang.

## 10. Periksa aksesibilitas dan layout

- [ ] Periksa kontras pada tema terang dan gelap.
- [ ] Periksa tampilan pada layar kecil dan besar.
- [ ] Uji dengan ukuran teks sistem yang diperbesar.
- [ ] Beri semantic label pada navigasi, favorit, filter, dan kontrol penting.
- [ ] Beri deskripsi aksesibilitas pada gambar yang membawa informasi.
- [ ] Periksa overflow, teks terpotong, dan target sentuh.
- [ ] Pastikan tabel Compare tetap bisa digunakan di layar kecil.

**Selesai jika:** tidak ada masalah layout atau aksesibilitas kritis pada skenario yang diuji.

## 11. Uji aplikasi

- [ ] Buat unit test untuk pencarian, filter gabungan, sorting, batas Compare, pengelolaan ID favorit, dan data kosong.
- [ ] Jalankan `flutter analyze` dan perbaiki error serta warning yang relevan.
- [ ] Jalankan `flutter test` dan perbaiki kegagalan.
- [ ] Uji alur katalog → detail → favorit.
- [ ] Uji pencarian nama/merek, hasil kosong, filter gabungan, reset filter, dan sorting.
- [ ] Uji perbandingan satu, dua, tiga, lalu empat mobil.
- [ ] Uji profil, bahasa, dan tema setelah aplikasi direstart.
- [ ] Uji fitur inti dalam mode pesawat.
- [ ] Uji Android 10+ pada perangkat/emulator yang tersedia.
- [ ] Uji iOS 15+ jika lingkungan macOS/Xcode tersedia; jika tidak, tulis bahwa iOS belum diuji.
- [ ] Catat hasil pengujian sebenarnya; jangan mengklaim pengujian yang belum dilakukan.

**Selesai jika:** hasil analisis, unit test, dan pengujian manual tercatat dengan jujur.

## 12. Dokumentasi dan serah terima

- [ ] Buat atau perbarui `README.md` berisi ringkasan, prasyarat, cara menjalankan, dan struktur proyek.
- [ ] Dokumentasikan cara menambah mobil ke dataset lokal.
- [ ] Dokumentasikan sumber data, lisensi foto, harga referensi, dan metode rating editorial.
- [ ] Catat versi Flutter/dependensi, hasil pengujian, dan keterbatasan yang diketahui.
- [ ] Pastikan tidak ada kredensial atau file lokal sensitif dalam paket.
- [ ] Jalankan `flutter clean`.
- [ ] Verifikasi ulang resolusi dependensi bila diperlukan dengan `flutter pub get`.
- [ ] Buat ZIP source code tanpa cache/build yang tidak diperlukan, tetapi jangan hilangkan source, konfigurasi, atau aset wajib.
- [ ] Pastikan `prd.md`, `TASKS.md`, `README.md`, source code, dan aset penting masuk dalam paket penyerahan sesuai instruksi kuliah.
- [ ] Buka ZIP untuk memastikan strukturnya lengkap.

**Selesai jika:** dokumentasi dan ZIP dapat digunakan untuk melanjutkan atau memeriksa proyek.

## Definisi selesai

- [ ] Semua fitur utama PRD telah diimplementasikan atau keterbatasannya dicatat.
- [ ] Katalog memuat minimal 20 mobil dengan sumber yang dapat diperiksa.
- [ ] Foto memiliki izin yang sesuai atau diganti placeholder.
- [ ] Pencarian, filter, sorting, favorit, Compare, profil, bahasa, dan tema telah diuji.
- [ ] Fitur inti bekerja offline.
- [ ] `flutter analyze` dan `flutter test` sudah dijalankan dan hasilnya dicatat.
- [ ] Status pengujian Android/iOS dijelaskan dengan jujur.
- [ ] README dan ZIP source code tersedia.

## Instruksi untuk Google Antigravity

Baca `prd.md` dan seluruh `TASKS.md` sebelum mulai. Periksa proyek yang ada terlebih dahulu dan pertahankan kode yang masih relevan. Implementasikan tahap demi tahap. Jangan menambahkan backend atau fitur di luar PRD. Jangan memakai data atau foto yang sumber/izinnya tidak jelas. Jangan menandai task selesai sebelum diverifikasi. Jika ada keputusan yang belum ditentukan, pilih solusi paling sederhana yang sesuai PRD dan catat keputusan tersebut. Jalankan analisis dan test yang tersedia, lalu laporkan yang berhasil, gagal, belum diuji, dan alasan kendalanya.
