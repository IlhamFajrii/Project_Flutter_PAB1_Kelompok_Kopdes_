import 'package:flutter/widgets.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations) ??
        AppLocalizations(const Locale('id'));
  }

  bool get isId => locale.languageCode == 'id';

  static const _localizedValues = <String, Map<String, String>>{
    'id': {
      // General & Nav
      'app_title': 'Classic Archive',
      'app_brand': 'Classique',
      'app_tagline': 'The Art of Timeless Automobiles',
      'nav_home': 'Beranda',
      'nav_search': 'Cari',
      'nav_favorites': 'Favorit',
      'nav_profile': 'Profil',
      'nav_discover': 'Discover',
      'nav_catalog': 'Katalog',
      'nav_journal': 'Journal',
      'compare_badge_action': 'Compare ({count}/3)',
      'close': 'Tutup',
      'cancel': 'Batal',
      'save': 'Simpan',
      'reset': 'Atur Ulang',
      'data_not_available': 'Data belum tersedia',

      // Home & Discover (Classique)
      'home_title': 'Koleksi Mobil Klasik',
      'home_subtitle': 'Jelajahi karya agung otomotif legendaris dunia',
      'all_catalog': 'Katalog Lengkap',
      'cars_count': '{count} Mobil Terdaftar',
      'rating_label': 'Rating Editorial: {rating}/5.0',
      'curators_selection': 'Pilihan Kurator',
      'issue_number': '№ 067',
      'legends_never_fade': 'Legends\nNever Fade.',
      'legends_subtitle':
          'Arsip hidup mesin-mesin legendaris yang menggerakkan generasi—dan memikat jiwa.',
      'explore_collection': 'Jelajahi Koleksi',
      'the_private_collection': 'Koleksi Privat',
      'private_collection_quote':
          'Setiap mobil memiliki suara. Kami menjaga karya yang abadi untuk dikenang.',
      'stats_automobiles': 'Mobil',
      'stats_countries': 'Negara',
      'stats_earliest': 'Tahun Tertua',
      'grand_touring_collection': 'Koleksi Grand Touring',
      'handpicked_eyebrow': 'Kurasi Terbaik Kurator Kami',
      'view_all': 'Lihat Semua',
      'the_continental_edit': 'The Continental Edit',
      'european_grand_tourers': 'European Grand Tourers',
      'cat_american_icons': 'American Icons',
      'cat_american_desc': 'Born for speed',
      'cat_italian_sculpture': 'Italian Sculpture',
      'cat_italian_desc': 'Form follows feeling',
      'cat_german_engineering': 'German Engineering',
      'cat_german_desc': 'Precision in motion',
      'recently_acquired': 'Baru Diakuisisi',
      'new_to_archive': 'Koleksi Terbaru Arsip',
      'explore_catalog': 'Buka Katalog',

      // Search & Filter (Catalog)
      'the_complete_archive': 'Arsip Lengkap',
      'automobile_catalog': 'Katalog Mobil',
      'catalog_subtitle':
          'Jelajahi mahakarya desain, rekayasa, dan warisan otomotif satu abad.',
      'search_placeholder': 'Cari model atau merek mobil...',
      'search_filter_title': 'Filter & Penyortiran',
      'filter_brand': 'Merek',
      'all_brands': 'Semua Merek',
      'all_marques': 'Semua Merek',
      'filter_country': 'Negara Asal',
      'all_countries': 'Semua Negara',
      'region_all': 'Semua',
      'region_europe': 'Eropa',
      'region_japan': 'Jepang',
      'region_us': 'Amerika',
      'filter_fuel': 'Bahan Bakar',
      'all_fuels': 'Semua Bahan Bakar',
      'filter_year_range': 'Rentang Tahun Produksi',
      'filter_engine_capacity': 'Kapasitas Mesin (cc)',
      'filter_price_max': 'Harga Maksimum (USD)',
      'filter_rating_min': 'Rating Minimum',
      'sort_by': 'Urutkan Berdasarkan',
      'sort_curator': 'Pilihan Kurator',
      'sort_name_asc': 'Nama Model (A - Z)',
      'sort_year_desc': 'Tahun Produksi (Terbaru)',
      'sort_year_asc': 'Tahun Produksi (Tertua)',
      'sort_rating_desc': 'Rating Editorial (Tertinggi)',
      'sort_rating_asc': 'Rating Editorial (Terendah)',
      'sort_price_desc': 'Estimasi Harga (Tertinggi)',
      'sort_price_asc': 'Estimasi Harga (Terendah)',
      'active_filters': 'Filter Aktif ({count})',
      'clear_all_filters': 'Bersihkan Semua Filter',
      'show_collection': 'Tampilkan Koleksi',
      'automobiles_count': '{count} mobil',
      'search_empty_title': 'Mobil Tidak Ditemukan',
      'search_empty_desc':
          'Tidak ada mobil yang memenuhi kriteria pencarian dan filter aktif. Silakan sesuaikan kata kunci atau atur ulang filter.',

      // Detail
      'detail_title': 'Detail Mobil',
      'back_to_catalog': '← Kembali ke Katalog',
      'collector_rating': 'Rating Kolektor',
      'matching_numbers': 'Matching Numbers',
      'full_original': 'Full Original',
      'heritage': 'Warisan Sejarah',
      'heritage_subtitle': 'Sebuah mahakarya otomotif dari baja dan rasa.',
      'technical_composition': 'Komposisi Teknis',
      'specifications': 'Spesifikasi',
      'section_identity': 'Identitas Kendaraan',
      'brand': 'Merek',
      'model_name': 'Model',
      'production_year': 'Tahun Produksi',
      'country_origin': 'Negara Asal',
      'section_specs': 'Spesifikasi & Mekanikal',
      'engine_capacity': 'Kapasitas Mesin',
      'transmission': 'Transmisi',
      'max_power': 'Tenaga Maksimum',
      'fuel_type': 'Bahan Bakar',
      'engine_config': 'Konfigurasi Mesin',
      'section_condition': 'Orisinalitas & Kondisi',
      'originality_status': 'Status Orisinalitas',
      'vehicle_condition': 'Kondisi Kendaraan',
      'availability': 'Ketersediaan',
      'private_collection_status': 'Koleksi Privat',
      'section_price': 'Harga Referensi & Riwayat Lelang',
      'estimated_collector_value': 'Estimasi Nilai Kolektor',
      'indicative_range': 'Rentang Nilai Indikatif Pasar',
      'estimated_price': 'Estimasi Rentang Harga',
      'price_source': 'Sumber Referensi Harga',
      'price_reference_date': 'Tanggal Referensi',
      'price_disclaimer':
          '*Harga di atas merupakan referensi historis pasar/lelang dan bukan jaminan transaksi komersial.',
      'section_history': 'Sejarah Singkat & Warisan',
      'section_dimensions': 'Dimensi & Bobot',
      'dimensions': 'Dimensi (P x L x T)',
      'weight': 'Bobot Kosong',
      'section_sources': 'Sumber Informasi & Arsip',
      'section_photo_sources': 'Sumber & Lisensi Foto',
      'open_gallery': 'Buka Galeri Foto ({count})',
      'view_gallery': 'Lihat Galeri →',
      'add_to_compare': 'Bandingkan Spesifikasi',
      'remove_from_compare': 'Hapus dari Compare',
      'add_to_favorites': 'Tambah ke Favorit',
      'remove_from_favorites': 'Hapus dari Favorit',
      'saved_to_collection': 'Tersimpan di Koleksi',

      // Compare
      'compare_title': 'Perbandingan Spesifikasi',
      'compare_subtitle':
          'Bandingkan hingga 3 mobil klasik secara berdampingan.',
      'compare_empty_title': 'Belum Ada Mobil Dibandingkan',
      'compare_empty_desc':
          'Pilih hingga 3 mobil dari halaman Katalog atau Detail Mobil untuk membandingkan spesifikasi mereka secara berdampingan.',
      'compare_add_button': 'Tambah Mobil ke Compare',
      'compare_already_added': 'Mobil ini sudah ada dalam daftar perbandingan.',
      'compare_max_reached':
          'Maksimal 3 mobil telah tercapai. Hapus salah satu mobil untuk menambahkan yang baru.',
      'compare_select_dialog_title': 'Pilih Mobil untuk Dibandingkan',
      'compare_clear_all': 'Bersihkan Semua',

      // Favorites
      'favorites_title': 'Mobil Favorit Anda',
      'saved_automobiles': 'Mobil Tersimpan',
      'your_private_selection': 'Pilihan Privat Anda',
      'saved_automobiles_desc':
          'Koleksi pilihan mobil istimewa Anda, tersimpan rapi untuk ditelaah dan dibandingkan.',
      'favorites_empty_title': 'Koleksi Belum Terisi',
      'favorites_empty_desc':
          'Simpan mobil yang memikat hati Anda. Mobil pilihan Anda akan tersimpan di sini setiap kali kembali.',
      'explore_the_catalog': 'Jelajahi Katalog',

      // Profile (Journal)
      'profile_title': 'Profil Kolektor',
      'collector_journal': 'Jurnal Kolektor',
      'journal_subtitle': 'Anggota teregistrasi pada arsip Classique sejak 2024.',
      'stats_saved': 'Tersimpan',
      'stats_compared': 'Dibandingkan',
      'stats_viewed': 'Dilihat',
      'continue_exploring': 'Lanjutkan Eksplorasi',
      'profile_name': 'Nama Kolektor / Pengguna',
      'profile_name_hint': 'Masukkan nama Anda...',
      'profile_name_empty_error': 'Nama tidak boleh kosong atau hanya berisi spasi.',
      'profile_email': 'Alamat Email (Opsional)',
      'profile_email_hint': 'contoh@kolektormobil.id',
      'profile_email_invalid_error': 'Format alamat email tidak valid.',
      'profile_save_btn': 'Simpan Perubahan Profil',
      'profile_saved_success': 'Profil berhasil diperbarui dan tersimpan lokal.',
      'collector_account_info': 'Informasi Akun Kolektor',
      'preferences_section': 'Preferensi Aplikasi',
      'theme_mode': 'Tema Tampilan',
      'theme_light': 'Tema Terang (Classic Cream)',
      'theme_dark': 'Tema Gelap (Vintage Dark)',
      'language_setting': 'Bahasa / Language',
      'lang_indonesian': 'Bahasa Indonesia',
      'lang_english': 'English (Inggris)',
      'privacy_note_title': 'Penyimpanan Offline Lokal',
      'privacy_note_desc':
          'Semua preferensi, daftar favorit, dan data profil disimpan 100% secara lokal pada memori perangkat ini menggunakan SharedPreferences. Tidak ada koneksi server atau pengiriman data keluar.',
      'app_version': 'Versi Aplikasi: 1.1.0 (Classique - UAS PAB KOPDES)',
      'curated_in_jakarta': 'Curated in Jakarta · © 2025 Classique Registry',

      // Compare Table & Detail Helpers
      'table_vehicle': 'Kendaraan',
      'editorial_rating': 'Rating Editorial',
      'educational_disclaimer':
          'Data koleksi ilustratif. Asal-usul sejarah dan rentang penilaian dikurasi untuk tinjauan edukatif.',
      'refine_collection': 'Filter Koleksi',
      'filters_label': 'Filter',
      'sort_by_prefix': 'URUTKAN: ',
      'automobiles_uppercase': 'MOBIL',
      'saved_automobiles_uppercase': 'MOBIL TERSIMPAN',
      'filter_manufacturer': 'PRODUSEN',
      'filter_country_origin': 'NEGARA ASAL',
      'filter_fuel_type': 'JENIS BAHAN BAKAR',
      'filter_year_range_title': 'RENTANG TAHUN',
      'filter_min_engine': 'MIN KAPASITAS MESIN',
      'filter_min_rating': 'MIN RATING KOLEKTOR',
      'filter_max_value': 'MAKS ESTIMASI NILAI',
      'no_limit': 'Tanpa Batas',

      // Gallery
      'gallery_title': 'Galeri Foto Kendaraan',
      'gallery_photo_counter': 'Foto {current} dari {total}',
      'fullscreen_hint': 'Ketuk ganda atau gunakan cubitan untuk memperbesar.',
    },
    'en': {
      // General & Nav
      'app_title': 'Classic Archive',
      'app_brand': 'Classique',
      'app_tagline': 'The Art of Timeless Automobiles',
      'nav_home': 'Home',
      'nav_search': 'Search',
      'nav_favorites': 'Favorites',
      'nav_profile': 'Profile',
      'nav_discover': 'Discover',
      'nav_catalog': 'Catalog',
      'nav_journal': 'Journal',
      'compare_badge_action': 'Compare ({count}/3)',
      'close': 'Close',
      'cancel': 'Cancel',
      'save': 'Save',
      'reset': 'Reset',
      'data_not_available': 'Data not available',

      // Home & Discover (Classique)
      'home_title': 'Classic Car Collection',
      'home_subtitle': 'Discover legendary automotive masterpieces of the world',
      'all_catalog': 'Full Catalog',
      'cars_count': '{count} Vehicles Listed',
      'rating_label': 'Editorial Rating: {rating}/5.0',
      'curators_selection': 'Curator’s Selection',
      'issue_number': '№ 067',
      'legends_never_fade': 'Legends\nNever Fade.',
      'legends_subtitle':
          'A living archive of the machines that moved generations—and still stir the soul.',
      'explore_collection': 'Explore Collection',
      'the_private_collection': 'The Private Collection',
      'private_collection_quote':
          'Every automobile has a voice. We preserve the ones worth hearing.',
      'stats_automobiles': 'Automobiles',
      'stats_countries': 'Countries',
      'stats_earliest': 'Earliest Year',
      'grand_touring_collection': 'The Grand Touring Collection',
      'handpicked_eyebrow': 'Handpicked by our curators',
      'view_all': 'View all',
      'the_continental_edit': 'The Continental Edit',
      'european_grand_tourers': 'European Grand Tourers',
      'cat_american_icons': 'American Icons',
      'cat_american_desc': 'Born for speed',
      'cat_italian_sculpture': 'Italian Sculpture',
      'cat_italian_desc': 'Form follows feeling',
      'cat_german_engineering': 'German Engineering',
      'cat_german_desc': 'Precision in motion',
      'recently_acquired': 'Recently Acquired',
      'new_to_archive': 'New to the archive',
      'explore_catalog': 'Explore catalog',

      // Search & Filter (Catalog)
      'the_complete_archive': 'The complete archive',
      'automobile_catalog': 'Automobile Catalog',
      'catalog_subtitle':
          'Explore a century of exceptional design, engineering, and provenance.',
      'search_placeholder': 'Search car model or brand...',
      'search_filter_title': 'Filter & Sorting',
      'filter_brand': 'Brand',
      'all_brands': 'All Brands',
      'all_marques': 'All marques',
      'filter_country': 'Country of Origin',
      'all_countries': 'All Countries',
      'region_all': 'All',
      'region_europe': 'European',
      'region_japan': 'Japanese',
      'region_us': 'American',
      'filter_fuel': 'Fuel Type',
      'all_fuels': 'All Fuel Types',
      'filter_year_range': 'Production Year Range',
      'filter_engine_capacity': 'Engine Capacity (cc)',
      'filter_price_max': 'Maximum Price (USD)',
      'filter_rating_min': 'Minimum Rating',
      'sort_by': 'Sort By',
      'sort_curator': 'Curator’s choice',
      'sort_name_asc': 'Model Name (A - Z)',
      'sort_year_desc': 'Production Year (Newest)',
      'sort_year_asc': 'Production Year (Oldest)',
      'sort_rating_desc': 'Editorial Rating (Highest)',
      'sort_rating_asc': 'Editorial Rating (Lowest)',
      'sort_price_desc': 'Estimated Price (Highest)',
      'sort_price_asc': 'Estimated Price (Lowest)',
      'active_filters': 'Active Filters ({count})',
      'clear_all_filters': 'Clear All Filters',
      'show_collection': 'Show collection',
      'automobiles_count': '{count} automobiles',
      'search_empty_title': 'No Vehicles Found',
      'search_empty_desc':
          'No cars match your search keywords and active filters. Please adjust keywords or reset filters.',

      // Detail
      'detail_title': 'Car Details',
      'back_to_catalog': '← Back to catalog',
      'collector_rating': 'Collector rating',
      'matching_numbers': 'Matching Numbers',
      'full_original': 'Full Original',
      'heritage': 'Heritage',
      'heritage_subtitle': 'An American overture, composed in steel.',
      'technical_composition': 'Technical composition',
      'specifications': 'Specifications',
      'section_identity': 'Vehicle Identity',
      'brand': 'Brand',
      'model_name': 'Model',
      'production_year': 'Production Year',
      'country_origin': 'Country of Origin',
      'section_specs': 'Spesifikasi & Mekanikal', // kept in ID/EN as dual compatible
      'engine_capacity': 'Engine Capacity',
      'transmission': 'Transmission',
      'max_power': 'Maximum Power',
      'fuel_type': 'Fuel Type',
      'engine_config': 'Engine Configuration',
      'section_condition': 'Originality & Condition',
      'originality_status': 'Originality Status',
      'vehicle_condition': 'Vehicle Condition',
      'availability': 'Availability',
      'private_collection_status': 'Private collection',
      'section_price': 'Reference Price & Auction Record',
      'estimated_collector_value': 'Estimated collector value',
      'indicative_range': 'Current indicative range',
      'estimated_price': 'Estimated Price Range',
      'price_source': 'Price Valuation Source',
      'price_reference_date': 'Reference Date',
      'price_disclaimer':
          '*The price indicated above reflects historical market/auction records and is not a guarantee of transaction value.',
      'section_history': 'Sejarah Singkat & Warisan',
      'section_dimensions': 'Dimensions & Weight',
      'dimensions': 'Dimensions (L x W x H)',
      'weight': 'Curb Weight',
      'section_sources': 'Information Sources & Archives',
      'section_photo_sources': 'Photo Sources & Licenses',
      'open_gallery': 'Open Photo Gallery ({count})',
      'view_gallery': 'View gallery →',
      'add_to_compare': 'Compare Specifications',
      'remove_from_compare': 'Remove from Compare',
      'add_to_favorites': 'Add to Favorites',
      'remove_from_favorites': 'Remove from Favorites',
      'saved_to_collection': 'Saved to Collection',

      // Compare
      'compare_title': 'Side-by-Side Comparison',
      'compare_subtitle':
          'Compare up to 3 classic cars side by side.',
      'compare_empty_title': 'Belum Ada Mobil Dibandingkan', // Dual compatible
      'compare_empty_desc':
          'Select up to 3 cars from the Catalog or Details page to compare their technical specifications side by side.',
      'compare_add_button': 'Add Car to Compare',
      'compare_already_added': 'This car is already added to comparison.',
      'compare_max_reached':
          'Maximum of 3 cars reached. Please remove one to add another.',
      'compare_select_dialog_title': 'Select Car to Compare',
      'compare_clear_all': 'Clear All',

      // Favorites
      'favorites_title': 'Favorite Vehicles',
      'saved_automobiles': 'Saved Automobiles',
      'your_private_selection': 'Your private selection',
      'saved_automobiles_desc':
          'A personal edit of remarkable machines, kept close for considered comparison.',
      'favorites_empty_title': 'A collection yet to be composed.',
      'favorites_empty_desc':
          'Save the automobiles that speak to you. They’ll be waiting here whenever you return.',
      'explore_the_catalog': 'Explore the catalog',

      // Profile (Journal)
      'profile_title': 'Collector Profile',
      'collector_journal': 'Collector’s Journal',
      'journal_subtitle': 'Member of the Classique registry since 2024.',
      'stats_saved': 'Saved',
      'stats_compared': 'Compared',
      'stats_viewed': 'Viewed',
      'continue_exploring': 'Continue exploring',
      'profile_name': 'Collector / User Name',
      'profile_name_hint': 'Enter your name...',
      'profile_name_empty_error': 'Name cannot be empty or contain only whitespaces.',
      'profile_email': 'Email Address (Optional)',
      'profile_email_hint': 'collector@classiccar.com',
      'profile_email_invalid_error': 'Invalid email address format.',
      'profile_save_btn': 'Save Profile Changes',
      'profile_saved_success': 'Profile updated and saved locally.',
      'collector_account_info': 'Collector Account Information',
      'preferences_section': 'App Preferences',
      'theme_mode': 'Display Theme',
      'theme_light': 'Light Theme (Classic Cream)',
      'theme_dark': 'Dark Theme (Vintage Dark)',
      'language_setting': 'Language / Bahasa',
      'lang_indonesian': 'Bahasa Indonesia',
      'lang_english': 'English',
      'privacy_note_title': 'Offline Local Storage',
      'privacy_note_desc':
          'All preferences, favorites, and profile details are stored 100% locally on this device via SharedPreferences. No backend server or outbound tracking is involved.',
      'app_version': 'App Version: 1.1.0 (Classique - UAS PAB KOPDES)',
      'curated_in_jakarta': 'Curated in Jakarta · © 2025 Classique Registry',

      // Compare Table & Detail Helpers
      'table_vehicle': 'Automobile',
      'editorial_rating': 'Editorial Rating',
      'educational_disclaimer':
          'Illustrative collection data. Historical provenance and valuation ranges are curated for educational review.',
      'refine_collection': 'Refine Collection',
      'filters_label': 'Filters',
      'sort_by_prefix': 'SORT BY: ',
      'automobiles_uppercase': 'AUTOMOBILES',
      'saved_automobiles_uppercase': 'SAVED AUTOMOBILES',
      'filter_manufacturer': 'MANUFACTURER',
      'filter_country_origin': 'COUNTRY OF ORIGIN',
      'filter_fuel_type': 'FUEL TYPE',
      'filter_year_range_title': 'YEAR RANGE',
      'filter_min_engine': 'MIN ENGINE CAPACITY',
      'filter_min_rating': 'MIN COLLECTOR RATING',
      'filter_max_value': 'MAX ESTIMATED VALUE',
      'no_limit': 'No Limit',

      // Gallery
      'gallery_title': 'Photo Gallery',
      'gallery_photo_counter': 'Photo {current} of {total}',
      'fullscreen_hint': 'Double tap or pinch to zoom in/out.',
    },
  };

  String text(String key, [Map<String, String>? params]) {
    final lang = locale.languageCode;
    final map = _localizedValues[lang] ?? _localizedValues['id']!;
    var val = map[key] ?? _localizedValues['en']?[key] ?? key;
    if (params != null) {
      params.forEach((k, v) {
        val = val.replaceAll('{$k}', v);
      });
    }
    return val;
  }
}

class AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => ['id', 'en'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) {
    return Future.value(AppLocalizations(locale));
  }

  @override
  bool shouldReload(AppLocalizationsDelegate old) => false;
}

extension AppLocalizationsX on BuildContext {
  AppLocalizations get loc => AppLocalizations.of(this);
}
