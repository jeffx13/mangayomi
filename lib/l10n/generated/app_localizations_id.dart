// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get library => 'Perpustakaan';

  @override
  String get updates => 'Pembaruan';

  @override
  String get history => 'Riwayat';

  @override
  String get browse => 'Jelajahi';

  @override
  String get more => 'Lainnya';

  @override
  String get show_more => 'Tampilkan lebih banyak';

  @override
  String get show_less => 'Tampilkan lebih sedikit';

  @override
  String get open_random_entry => 'Buka judul acak';

  @override
  String get import => 'Impor';

  @override
  String get open_video_files => 'Buka berkas video';

  @override
  String get filter => 'Filter';

  @override
  String get ignore_filters => 'Abaikan filter';

  @override
  String get downloaded => 'Telah Diunduh';

  @override
  String get unread => 'Belum Dibaca';

  @override
  String get unwatched => 'Belum ditonton';

  @override
  String get started => 'Dimulai';

  @override
  String get bookmarked => 'Ditandai';

  @override
  String get sort => 'Urutkan';

  @override
  String get alphabetically => 'Secara Abjad';

  @override
  String get last_read => 'Bacaan Terakhir';

  @override
  String get last_watched => 'Terakhir ditonton';

  @override
  String get last_update_check => 'Pemeriksaan Pembaruan Terakhir';

  @override
  String delete_last_entries_warning(
    num count,
    Object entryType,
    Object entryTypePlural,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Anda menghapus semua $count $entryTypePlural judul ini dari perpustakaan.',
      one:
          'Anda menghapus satu-satunya $entryType judul ini dari perpustakaan.',
    );
    return '$_temp0\nJudul ini juga akan dikeluarkan dari perpustakaan Anda.\n\nCatatan: file-filenya sendiri tidak akan dihapus.';
  }

  @override
  String get chapter => 'bab';

  @override
  String get episode => 'episode';

  @override
  String get unread_count => 'Jumlah Belum Dibaca';

  @override
  String get unwatched_count => 'Jumlah belum ditonton';

  @override
  String get latest_chapter => 'Bab Terbaru';

  @override
  String get latest_episode => 'Episode terbaru';

  @override
  String get date_added => 'Tanggal Ditambahkan';

  @override
  String get display => 'Tampilan';

  @override
  String get display_mode => 'Mode Tampilan';

  @override
  String get compact_grid => 'Grid Kompak';

  @override
  String get compression_level => 'Tingkat kompresi';

  @override
  String compression_info(Object level) {
    return 'Semakin tinggi kompresi, semakin sedikit ruang yang digunakan file backup, tetapi menggunakan lebih banyak CPU. Default: $level';
  }

  @override
  String get comfortable_grid => 'Grid Nyaman';

  @override
  String get cover_only_grid => 'Grid Hanya Sampul';

  @override
  String get list => 'Daftar';

  @override
  String get badges => 'Lencana';

  @override
  String get downloaded_chapters => 'Bab yang Diunduh';

  @override
  String get downloaded_episodes => 'Episode yang diunduh';

  @override
  String get language => 'Bahasa';

  @override
  String get tabs => 'Tab';

  @override
  String get show_category_tabs => 'Tampilkan Tab Kategori';

  @override
  String get show_numbers_of_items => 'Tampilkan Jumlah Item';

  @override
  String get other => 'Lainnya';

  @override
  String get show_continue_reading_buttons =>
      'Tampilkan Tombol Lanjutkan Membaca';

  @override
  String get show_continue_watching_buttons =>
      'Tampilkan tombol lanjut menonton';

  @override
  String get empty_library => 'Perpustakaan Kosong';

  @override
  String get search => 'Cari';

  @override
  String get no_recent_updates => 'Tidak Ada Pembaruan Terbaru';

  @override
  String get remove_everything => 'Hapus Semua';

  @override
  String get read_again => 'Baca lagi';

  @override
  String get watch_again => 'Tonton lagi';

  @override
  String remove_history_msg(String tab) {
    return 'Hapus riwayat tab $tab? Riwayat tab lain tetap ada.';
  }

  @override
  String remove_updates_msg(String tab) {
    return 'Hapus pembaruan tab $tab? Pembaruan tab lain tetap ada.';
  }

  @override
  String get ok => 'OK';

  @override
  String get done => 'Selesai';

  @override
  String get cancel => 'Batal';

  @override
  String get remove => 'Hapus';

  @override
  String get last_used => 'Terakhir Digunakan';

  @override
  String get pinned => 'Disematkan';

  @override
  String get sources => 'Sumber';

  @override
  String get install => 'Pasang';

  @override
  String get update => 'Perbarui';

  @override
  String update_named(String name) {
    return 'Perbarui $name';
  }

  @override
  String get latest => 'Terbaru';

  @override
  String get extensions => 'Ekstensi';

  @override
  String get no_extension_repositories => 'Belum ada repositori ekstensi';

  @override
  String get add_repository => 'Tambah repositori';

  @override
  String get no_extensions_listed => 'Tidak ada ekstensi untuk ditampilkan';

  @override
  String get manage_repositories => 'Repositori';

  @override
  String get migrate => 'Ganti sumber';

  @override
  String get mass_migration_title => 'Ganti sumber untuk semua';

  @override
  String get mass_migration_leave_title => 'Berhenti mengganti sumber?';

  @override
  String get mass_migration_leave_msg =>
      'Judul yang sudah diganti tetap begitu; sisanya tetap seperti semula.';

  @override
  String get mass_migration_preview_items => 'Pilih judul';

  @override
  String get mass_migration_destination_source => 'Sumber baru';

  @override
  String get mass_migration_no_library_items => 'Tidak ada judul di pustaka';

  @override
  String get mass_migration_no_destination_sources =>
      'Tidak ada sumber lain yang terpasang.';

  @override
  String get mass_migration_installed => 'Terpasang';

  @override
  String mass_migration_item_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count judul',
      one: '1 judul',
    );
    return '$_temp0';
  }

  @override
  String get mass_migration_select_destination_source => 'Pilih sumber baru';

  @override
  String mass_migration_finding_matches(Object source, Object language) {
    return 'Mencari kecocokan di $source · $language';
  }

  @override
  String mass_migration_processing_item(int current, int total) {
    return 'Judul $current dari $total';
  }

  @override
  String mass_migration_matched_so_far(int count) {
    return 'Cocok sejauh ini: $count';
  }

  @override
  String mass_migration_no_match_count(int count) {
    return 'Tidak ada kecocokan: $count';
  }

  @override
  String mass_migration_review_matches(Object source) {
    return 'Tinjau kecocokan untuk $source';
  }

  @override
  String mass_migration_found_matches(int count) {
    return 'Kecocokan ditemukan: $count';
  }

  @override
  String mass_migration_no_matches(int count) {
    return 'Tidak ada kecocokan: $count';
  }

  @override
  String mass_migration_selected_to_migrate(int count) {
    return 'Dipilih untuk diganti: $count';
  }

  @override
  String get mass_migration_finish_review => 'Selesai meninjau';

  @override
  String mass_migration_migrate_selected(int count) {
    return 'Ganti sumber $count';
  }

  @override
  String mass_migration_migrating_selected(Object source) {
    return 'Mengganti ke $source';
  }

  @override
  String get mass_migration_no_items_selected =>
      'Tidak ada judul yang dipilih.';

  @override
  String mass_migration_migrating_item(int current, int total) {
    return 'Mengganti judul $current dari $total';
  }

  @override
  String get mass_migration_complete => 'Sumber diganti';

  @override
  String get mass_migration_complete_success_message =>
      'Semua judul yang dipilih sudah punya sumber baru.';

  @override
  String get mass_migration_complete_partial_message =>
      'Selesai, tetapi beberapa judul masih perlu dicek.';

  @override
  String mass_migration_route_summary(Object source, Object destination) {
    return '$source → $destination';
  }

  @override
  String get mass_migration_processed => 'Diproses';

  @override
  String get mass_migration_matched => 'Cocok';

  @override
  String get mass_migration_migrated => 'Diganti';

  @override
  String get mass_migration_skipped => 'Dilompati';

  @override
  String get mass_migration_failed => 'Gagal';

  @override
  String get mass_migration_failed_items => 'Judul yang gagal';

  @override
  String get mass_migration_exit => 'Selesai';

  @override
  String get mass_migration_no_destination_match =>
      'Tidak ditemukan kecocokan tujuan';

  @override
  String get mass_migration_no_destination_chapters =>
      'Sumber baru tidak punya bab, jadi sumber judul ini tidak bisa diganti.';

  @override
  String get mass_migration_no_destination_episodes =>
      'Sumber baru tidak punya episode, jadi sumber judul ini tidak bisa diganti.';

  @override
  String mass_migration_query(Object query) {
    return 'Kueri: $query';
  }

  @override
  String get mass_migration_skip => 'Lompati';

  @override
  String get mass_migration_loading => 'Memuat...';

  @override
  String get loading => 'Memuat';

  @override
  String get mass_migration_choose_another_result => 'Pilih hasil lain';

  @override
  String mass_migration_and_more_chapters(int count) {
    return 'Dan $count lagi...';
  }

  @override
  String get mass_migration_unknown_title => 'Judul tidak dikenal';

  @override
  String get mass_migration_unknown_match => 'Kecocokan tidak dikenal';

  @override
  String get mass_migration_unknown_source => 'Sumber tidak dikenal';

  @override
  String get migrate_confirm => 'Ganti sumber?';

  @override
  String migrate_theirs(String chapters) {
    return '$chapters.';
  }

  @override
  String migrate_theirs_newest(String chapters, String date) {
    return '$chapters, terbaru $date.';
  }

  @override
  String migrate_yours(int count) {
    return 'Milik Anda: $count.';
  }

  @override
  String migrate_yours_read(int count, int place) {
    return 'Milik Anda: $count, dibaca sampai $place.';
  }

  @override
  String migrate_deletes_downloads(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mengganti sumber menghapus unduhan judul-judul lama.',
      one: 'Mengganti sumber menghapus unduhan judul lama.',
    );
    return '$_temp0';
  }

  @override
  String migrate_loses_marks(String chapters) {
    return 'Markah, sorotan, dan catatan dari $chapters yang tidak ada di sana akan hilang.';
  }

  @override
  String upcoming_episodes(int first, int last) {
    return 'Episode $first–$last';
  }

  @override
  String upcoming_chapters(int first, int last) {
    return 'Bab $first–$last';
  }

  @override
  String get clean_database => 'Bersihkan basis data';

  @override
  String cleaned_database(num x) {
    String _temp0 = intl.Intl.pluralLogic(
      x,
      locale: localeName,
      other: '$x entri',
      one: '1 entri',
    );
    return 'Basis data dibersihkan! $_temp0 dihapus';
  }

  @override
  String get clean_database_desc =>
      'Menghapus judul yang tidak ada di perpustakaan, beserta riwayatnya. File lokal tetap ada.';

  @override
  String get incognito_mode => 'Mode Incognito';

  @override
  String get incognito_mode_description => 'Menghentikan catatan bacaan';

  @override
  String mode_turned_off(String mode) {
    return '$mode dimatikan';
  }

  @override
  String get downloaded_only => 'Hanya yang diunduh';

  @override
  String get downloaded_only_description =>
      'Hanya tampilkan judul terunduh di perpustakaan';

  @override
  String get download_queue => 'Antrean Unduhan';

  @override
  String get categories => 'Kategori';

  @override
  String get statistics => 'Statistik';

  @override
  String get stats_days => 'Hari';

  @override
  String get stats_week => 'Minggu';

  @override
  String get stats_month => 'Bulan';

  @override
  String get stats_year => 'Tahun';

  @override
  String get stats_this_week => 'Minggu ini';

  @override
  String get stats_week_figure => 'minggu ini';

  @override
  String stats_day_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hari',
      one: '$count hari',
    );
    return '$_temp0';
  }

  @override
  String get stats_this_month => 'Bulan ini';

  @override
  String get stats_this_year => 'Tahun ini';

  @override
  String get stats_in_a_row => 'berturut-turut';

  @override
  String get stats_words_saved => 'kata disimpan';

  @override
  String get stats_minutes_a_day => 'Menit per hari';

  @override
  String get stats_hours_a_month => 'Jam per bulan';

  @override
  String stats_counted_since(String date) {
    return 'Dihitung sejak $date. Sebelum itu tidak diketahui.';
  }

  @override
  String get stats_nothing => 'Belum ada yang dibaca atau ditonton';

  @override
  String stats_characters(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString karakter',
      one: '$countString karakter',
    );
    return '$_temp0';
  }

  @override
  String stats_words(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString kata',
      one: '$countString kata',
    );
    return '$_temp0';
  }

  @override
  String get audiobook => 'Buku audio';

  @override
  String get settings => 'Pengaturan';

  @override
  String get about => 'Tentang';

  @override
  String get open_source_licenses => 'Lisensi open source';

  @override
  String get open_source_licenses_subtitle =>
      'Paket yang digunakan untuk membangun Tabiyomi beserta lisensinya';

  @override
  String get open_source_licenses_empty => 'Informasi lisensi tidak tersedia.';

  @override
  String get help => 'Bantuan';

  @override
  String get no_downloads => 'Tidak Ada Unduhan';

  @override
  String get edit_categories => 'Edit Kategori';

  @override
  String get add => 'Tambah';

  @override
  String get add_category => 'Tambah Kategori';

  @override
  String get update_these_titles => 'Perbarui judul-judul ini';

  @override
  String get show_in_the_library => 'Tampilkan di pustaka';

  @override
  String get all_categories => 'Semua kategori';

  @override
  String get all_categories_hint => 'Urutkan, tambah, hapus';

  @override
  String category_hidden(String name) {
    return '“$name” disembunyikan';
  }

  @override
  String get name => 'Nama';

  @override
  String label_value(Object label, Object value) {
    return '$label: $value';
  }

  @override
  String get url => 'URL';

  @override
  String get add_category_error_exist => 'Kategori dengan nama ini sudah ada!';

  @override
  String get delete_category => 'Hapus Kategori';

  @override
  String delete_category_msg(Object name) {
    return 'Apakah Anda ingin menghapus kategori $name?';
  }

  @override
  String get rename_category => 'Ubah Nama Kategori';

  @override
  String get general => 'Umum';

  @override
  String get app_language => 'Bahasa Aplikasi';

  @override
  String get default_subtitle_language => 'Bahasa subtitle default';

  @override
  String get appearance => 'Tampilan';

  @override
  String get theme => 'Tema';

  @override
  String get dark_mode => 'Mode Gelap';

  @override
  String get follow_system_theme => 'Ikuti perangkat';

  @override
  String get on => 'Aktif';

  @override
  String get off => 'Nonaktif';

  @override
  String get pure_black_dark_mode => 'Hitam pekat';

  @override
  String get tint_surfaces_with_palette => 'Warnai latar';

  @override
  String get tint_surfaces_with_palette_subtitle =>
      'Mewarnai latar, kartu, dan bilah juga, bukan hanya tombol';

  @override
  String get timestamp => 'Tanggal';

  @override
  String get relative_timestamp => 'Tanggal relatif';

  @override
  String get relative_timestamp_short => 'Singkat (Hari Ini, Kemarin)';

  @override
  String get relative_timestamp_long => 'Panjang (3 hari lalu)';

  @override
  String get date_format => 'Format Tanggal';

  @override
  String get reader => 'Pembaca';

  @override
  String get refresh => 'Segarkan';

  @override
  String get reader_subtitle => 'Tampilan, halaman, kontrol, bab';

  @override
  String get reading_mode_vertical => 'Vertikal';

  @override
  String get reading_mode_left_to_right => 'Dari Kiri ke Kanan';

  @override
  String get reading_mode_right_to_left => 'Dari Kanan ke Kiri';

  @override
  String get reading_mode_vertical_continuous => 'Vertikal berkelanjutan';

  @override
  String get reading_mode_webtoon => 'Webtoon';

  @override
  String get double_tap_animation_speed => 'Kecepatan Animasi Double Tap';

  @override
  String get double_tap => 'Ketuk dua kali';

  @override
  String get zoom => 'Perbesar';

  @override
  String get panel_by_panel => 'Panel demi panel';

  @override
  String get sharpen_pages => 'Pertajam halaman buram';

  @override
  String get normal => 'Normal';

  @override
  String get fast => 'Cepat';

  @override
  String get no_animation => 'Tanpa Animasi';

  @override
  String get animate_page_transitions => 'Animasikan Transisi Halaman';

  @override
  String get crop_borders => 'Potong Batas';

  @override
  String get downloads => 'Unduhan';

  @override
  String get download_location => 'Lokasi Unduhan';

  @override
  String get custom_location => 'Lokasi Khusus';

  @override
  String on_my_device(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'ipad': 'Di iPad Saya',
      'other': 'Di iPhone Saya',
    });
    return '$_temp0';
  }

  @override
  String get only_on_wifi => 'Hanya lewat Wi-Fi';

  @override
  String get save_as_cbz_archive => 'Simpan sebagai Arsip CBZ';

  @override
  String get delete_download_after_reading =>
      'Hapus unduhan setelah dibaca atau ditonton';

  @override
  String get delete_after_reading_slot => 'Bab atau episode yang dihapus';

  @override
  String get delete_after_reading_last => 'Yang baru saja dibaca atau ditonton';

  @override
  String delete_after_reading_nth(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n bab atau episode sebelumnya',
      one: '1 bab atau episode sebelumnya',
    );
    return '$_temp0';
  }

  @override
  String get delete_after_reading_slot_subtitle =>
      'Menyimpan beberapa bab atau episode yang sudah selesai memungkinkan Anda membukanya lagi secara offline.';

  @override
  String get delete_bookmarked_after_reading =>
      'Hapus juga bab dan episode yang diberi penanda';

  @override
  String get auto_download => 'Unduh otomatis';

  @override
  String get download_new_chapters => 'Unduh bab baru';

  @override
  String get download_new_chapters_subtitle =>
      'Setelah pembaruan perpustakaan, masukkan bab baru yang belum dibaca dari seri yang sudah ada di perpustakaan ke antrean';

  @override
  String get download_new_chapters_included => 'Hanya kategori ini';

  @override
  String get download_new_chapters_excluded => 'Kecuali kategori ini';

  @override
  String get download_new_chapters_all_categories => 'Semua kategori';

  @override
  String get download_ahead => 'Unduh lebih dulu saat membaca';

  @override
  String get download_ahead_subtitle =>
      'Saat membaca bab yang sudah diunduh dari seri di perpustakaan, unduh bab berikutnya yang belum dibaca.';

  @override
  String download_ahead_count(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n bab berikutnya',
      one: 'Bab berikutnya',
    );
    return '$_temp0';
  }

  @override
  String get download_ahead_watching => 'Unduh lebih dulu saat menonton';

  @override
  String get download_ahead_watching_subtitle =>
      'Saat menonton episode terunduh dari seri di perpustakaan, unduh episode berikutnya yang belum ditonton.';

  @override
  String download_ahead_episodes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n episode berikutnya',
      one: 'Episode berikutnya',
    );
    return '$_temp0';
  }

  @override
  String get concurrent_downloads => 'Unduhan bersamaan';

  @override
  String get only_include_pinned_sources =>
      'Hanya Sertakan Sumber yang Disematkan';

  @override
  String get nsfw_sources => 'Sumber NSFW (18+)';

  @override
  String get nsfw_sources_show => 'Tampilkan di Daftar Sumber dan Ekstensi';

  @override
  String get nsfw_sources_info =>
      'Ini tidak menghentikan ekstensi tidak resmi atau yang salah klasifikasi dari menampilkan konten NSFW (18+) dalam aplikasi';

  @override
  String get version => 'Versi';

  @override
  String get check_for_update => 'Periksa Pembaruan';

  @override
  String get release_notes => 'Catatan rilis';

  @override
  String get logs_on => 'Aktifkan pencatatan';

  @override
  String get share_app_logs => 'Bagikan log aplikasi';

  @override
  String get no_app_logs => 'Tidak ada logs.txt!';

  @override
  String get failed => 'Gagal!';

  @override
  String n_days_ago(Object days) {
    return '$days Hari yang Lalu';
  }

  @override
  String get today => 'Hari Ini';

  @override
  String get yesterday => 'Kemarin';

  @override
  String get a_week_ago => 'Seminggu yang Lalu';

  @override
  String get next_week => 'Minggu depan';

  @override
  String get add_to_library => 'Tambahkan ke Perpustakaan';

  @override
  String get completed => 'Selesai';

  @override
  String get ongoing => 'Berlangsung';

  @override
  String get on_hiatus => 'Ditunda';

  @override
  String get canceled => 'Dibatalkan';

  @override
  String get publishing_finished => 'Penerbitan selesai';

  @override
  String get unknown => 'Tidak diketahui';

  @override
  String get error => 'Kesalahan';

  @override
  String error_with_message(Object error) {
    return 'Kesalahan: $error';
  }

  @override
  String get no_pages_available => 'Kesalahan: tidak ada halaman tersedia';

  @override
  String get set_categories => 'Tetapkan kategori';

  @override
  String get edit => 'Edit';

  @override
  String get in_library => 'Di perpustakaan';

  @override
  String get filter_scanlator_groups => 'Saring grup scanlator';

  @override
  String get reset => 'Atur ulang';

  @override
  String get source_title => 'Judul sumber';

  @override
  String get create_extension => 'Buat Ekstensi';

  @override
  String get developer_mode => 'Mode pengembang';

  @override
  String get developer_mode_subtitle =>
      'Tampilkan alat pengembang ekstensi (buat ekstensi, edit kode)';

  @override
  String get choose_extension_language => 'Pilih bahasa ekstensi';

  @override
  String get lang => 'Bahasa';

  @override
  String get base_url => 'URL dasar';

  @override
  String get api_url_optional => 'URL API (opsional)';

  @override
  String get icon_url => 'URL ikon';

  @override
  String get source_icon_url => 'URL ikon sumber';

  @override
  String get notes => 'Catatan';

  @override
  String get extension_name_example => 'contoh: Animeku';

  @override
  String get language_code_example => 'contoh: id';

  @override
  String get base_url_example => 'contoh: https://contoh.com';

  @override
  String get api_url_example => 'contoh: https://api.contoh.com';

  @override
  String get extension_notes_example => 'contoh: ekstensi ini memerlukan login';

  @override
  String get type => 'Tipe';

  @override
  String get target => 'Target';

  @override
  String get source_type_single => 'Tunggal';

  @override
  String get source_type_multi => 'Multi';

  @override
  String get source_type_torrent => 'Torrent';

  @override
  String get source_language_dart => 'Dart';

  @override
  String get source_language_javascript => 'JavaScript';

  @override
  String get source_language_lnreader_compiled_js => 'JS terkompilasi LNReader';

  @override
  String get source_created_successfully => 'Sumber berhasil dibuat';

  @override
  String get source_updated_successfully => 'Sumber berhasil diperbarui';

  @override
  String get source_already_exists => 'Sumber sudah ada';

  @override
  String get error_when_creating_source => 'Kesalahan saat membuat sumber';

  @override
  String get error_when_updating_source => 'Gagal memperbarui sumber';

  @override
  String get cookies_deleted => 'Cookie dihapus!';

  @override
  String get delete_all_cookies => 'Hapus semua cookie';

  @override
  String get chapter_number => 'Nomor bab';

  @override
  String get episode_number => 'Nomor episode';

  @override
  String get share => 'Bagikan';

  @override
  String n_chapters(num n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n bab',
      one: '1 bab',
    );
    return '$_temp0';
  }

  @override
  String missing_chapters(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bab hilang',
      one: '1 bab hilang',
    );
    return '$_temp0';
  }

  @override
  String get no_description => 'Tidak ada deskripsi';

  @override
  String get resume => 'Lanjutkan';

  @override
  String get read => 'Baca';

  @override
  String get watch => 'Tonton';

  @override
  String get popular => 'Populer';

  @override
  String get open_in_browser => 'Buka di peramban';

  @override
  String get clear_cookie => 'Bersihkan cookie';

  @override
  String get show_page_number => 'Tampilkan nomor halaman';

  @override
  String get from_library => 'Dari perpustakaan';

  @override
  String get downloaded_chapter => 'Bab yang diunduh';

  @override
  String get all_pages => 'Semua halaman';

  @override
  String page(Object page) {
    return 'Halaman $page';
  }

  @override
  String get global_search => 'Cari di semua sumber';

  @override
  String get color_blend_level => 'Kekuatan warna';

  @override
  String get accent_from_covers => 'Warna dari sampul';

  @override
  String get accent_from_covers_subtitle =>
      'Tombol dan tautan sebuah judul mengikuti warna sampulnya';

  @override
  String get own_color => 'Warna sendiri';

  @override
  String get own_color_hue => 'Rona';

  @override
  String get own_color_lightness => 'Kecerahan';

  @override
  String get own_color_hex => 'Kode hex';

  @override
  String get own_color_hex_help => 'Enam karakter, 0-9 dan A-F.';

  @override
  String get own_color_use => 'Gunakan warna';

  @override
  String get app_icon => 'Ikon';

  @override
  String get app_icon_failed => 'Ikon tidak bisa diganti';

  @override
  String get color_persimmon => 'Kesemek';

  @override
  String get color_pine => 'Pinus';

  @override
  String current(Object char) {
    return 'Saat ini $char';
  }

  @override
  String finished(Object char) {
    return 'Selesai $char';
  }

  @override
  String next(Object char) {
    return 'Selanjutnya $char';
  }

  @override
  String previous(Object char) {
    return 'Sebelumnya $char';
  }

  @override
  String get no_result => 'Tidak ada hasil';

  @override
  String settings_search_none(String query) {
    return 'Tidak ada setelan untuk “$query”';
  }

  @override
  String get send => 'Kirim';

  @override
  String get delete => 'Hapus';

  @override
  String get start_downloading => 'Mulai mengunduh sekarang';

  @override
  String get retry => 'Coba lagi';

  @override
  String download_failed_for(String chapter, String reason) {
    return 'Tidak bisa mengunduh $chapter: $reason';
  }

  @override
  String downloads_done_and_failed(int done, int failed) {
    return '$done diunduh, $failed gagal';
  }

  @override
  String get waiting_for_wifi => 'Menunggu Wi-Fi';

  @override
  String get waiting_for_network => 'Menunggu jaringan';

  @override
  String get downloads_wait_for_network =>
      'Tidak ada koneksi. Unduhan dilanjutkan saat koneksi kembali.';

  @override
  String get download_no_video =>
      'Sumber tidak memberikan video yang bisa diunduh';

  @override
  String get download_source_timeout => 'Sumber tidak merespons tepat waktu';

  @override
  String get cancel_all_downloads => 'Batalkan semua unduhan';

  @override
  String get cancel_all_downloads_msg =>
      'Batalkan semua unduhan di antrean? Yang sudah tersimpan akan dihapus.';

  @override
  String get clear_failed_downloads => 'Hapus yang gagal';

  @override
  String get clear_failed_downloads_msg =>
      'Keluarkan unduhan yang gagal dari antrean?';

  @override
  String update_check_failed(String reason) {
    return 'Tidak bisa memeriksa pembaruan: $reason';
  }

  @override
  String get retry_failed => 'Coba lagi yang gagal';

  @override
  String get backup_created => 'Cadangan dibuat';

  @override
  String backup_failed(String reason) {
    return 'Pencadangan gagal: $reason';
  }

  @override
  String get backup_unrecognized =>
      'File ini bukan cadangan yang bisa dipulihkan aplikasi.';

  @override
  String restore_failed(String reason) {
    return 'Tidak bisa memulihkan: $reason';
  }

  @override
  String restore_sync_push_failed(String reason) {
    return 'Cadangan dipulihkan, tetapi belum disinkronkan: $reason\nSinkronisasi berikutnya akan mengirimnya.';
  }

  @override
  String get add_chapters => 'Tambahkan Bab';

  @override
  String get delete_chapters => 'Hapus dari perpustakaan?';

  @override
  String get local_chapters_files_stay =>
      'File-nya sendiri tidak dihapus, jadi pemindaian ulang bisa memunculkannya lagi.';

  @override
  String get default0 => 'Bawaan';

  @override
  String get total_chapters => 'Total Bab';

  @override
  String get total_episodes => 'Total episode';

  @override
  String get import_files => 'File';

  @override
  String get split_epub_chapters => 'Bagi menjadi bab';

  @override
  String get split_epub_chapters_description =>
      'Impor setiap bab EPUB sebagai entri terpisah';

  @override
  String get dont_split_epub_chapters => 'Jangan bagi';

  @override
  String get nothing_read_recently => 'Tidak ada yang dibaca baru-baru ini';

  @override
  String get nothing_watched_recently =>
      'Belum ada yang ditonton baru-baru ini';

  @override
  String get status => 'Status';

  @override
  String get not_started => 'Belum dimulai';

  @override
  String get score => 'Skor';

  @override
  String get start_date => 'Tanggal mulai';

  @override
  String get finish_date => 'Tanggal selesai';

  @override
  String get reading => 'Membaca';

  @override
  String get on_hold => 'Ditunda';

  @override
  String get dropped => 'Dihentikan';

  @override
  String get plan_to_read => 'Rencana untuk membaca';

  @override
  String get re_reading => 'Membaca ulang';

  @override
  String get chapters => 'Bab';

  @override
  String get add_tracker => 'Tambah pelacak';

  @override
  String get one_tracker => '1 pelacak';

  @override
  String n_tracker(Object n) {
    return '$n pelacak';
  }

  @override
  String get tracking => 'Pelacakan';

  @override
  String get syncing => 'Sinkronisasi';

  @override
  String get sync_starting => 'Memulai sinkronisasi...';

  @override
  String get sync_finished => 'Sinkronisasi selesai';

  @override
  String get sync_pair_anew => 'Pasangkan lagi';

  @override
  String get sync_unpaired => 'Tidak lagi dipasangkan';

  @override
  String get sync_away_help =>
      'Pastikan keduanya di jaringan yang sama atau di Tailscale.';

  @override
  String get sync_away => 'Host tidak terjangkau';

  @override
  String get sync_with_this_device => 'Dengan host perangkat ini';

  @override
  String sync_with_host(String server) {
    return 'Dengan host di $server';
  }

  @override
  String get sync_never => 'Belum disinkronkan';

  @override
  String sync_last(String when) {
    return 'Sinkronisasi terakhir: $when';
  }

  @override
  String sync_synced_at(String time) {
    return 'Disinkronkan pukul $time';
  }

  @override
  String get sync_failed => 'Sinkronisasi gagal';

  @override
  String get sync_restore_in_progress =>
      'Sinkronisasi dilewati — pemulihan sedang berlangsung';

  @override
  String sync_progress_percent(Object percent) {
    return 'Menyinkronkan… $percent%';
  }

  @override
  String get sync_progress_indeterminate => 'Menyinkronkan…';

  @override
  String get sync_button_sync => 'Sinkronkan sekarang';

  @override
  String get sync_button_upload => 'Hanya unggah';

  @override
  String sync_upload_what(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'komputer',
      'other': 'perangkat',
    });
    return 'Host mengambil alih pustaka $_temp0 ini';
  }

  @override
  String get sync_button_upload_info =>
      'Data perangkat ini akan menimpa data host untuk semua yang juga dimilikinya. Tidak ada yang dihapus di host.';

  @override
  String get sync_button_download => 'Hanya unduh';

  @override
  String sync_download_what(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'komputer',
      'other': 'perangkat',
    });
    return '$_temp0 ini mendapat semuanya dari host';
  }

  @override
  String get sync_button_download_info =>
      'Mengambil semuanya dari host. Tidak ada yang dihapus di perangkat ini.';

  @override
  String get sync_status_unauthorized => 'Pasangkan lagi dengan host.';

  @override
  String get sync_on => 'Sinkronkan sendiri';

  @override
  String get sync_auto => 'Juga selama aplikasi terbuka';

  @override
  String get sync_once => 'Sekali, satu arah';

  @override
  String get sync_devices => 'Perangkat';

  @override
  String get sync_when_info =>
      'Saat aplikasi dibuka, ditinggalkan, dan dibuka lagi';

  @override
  String get sync_auto_off => 'Mati';

  @override
  String get sync_auto_5_minutes => 'Setiap 5 menit';

  @override
  String get sync_auto_10_minutes => 'Setiap 10 menit';

  @override
  String get sync_auto_30_minutes => 'Setiap 30 menit';

  @override
  String get sync_auto_1_hour => 'Setiap 1 jam';

  @override
  String get sync_auto_3_hours => 'Setiap 3 jam';

  @override
  String get sync_auto_6_hours => 'Setiap 6 jam';

  @override
  String get sync_auto_12_hours => 'Setiap 12 jam';

  @override
  String get description => 'Deskripsi';

  @override
  String get reorder_navigation => 'Sesuaikan navigasi';

  @override
  String get reorder_navigation_description =>
      'Atur ulang dan sesuaikan setiap navigasi sesuai kebutuhan Anda';

  @override
  String get nav_always_shown => 'Selalu ditampilkan';

  @override
  String get nav_not_shown => 'Tidak ada di bilah';

  @override
  String nav_shown_as(String name) {
    return 'Di bilah sebagai $name';
  }

  @override
  String get nav_order_help =>
      'Seret untuk mengubah urutan. Pustaka dan Aktivitas memakai nama satu bagian jika hanya itu yang aktif.';

  @override
  String get tab_bar => 'Bilah tab';

  @override
  String get tab_bar_glass => 'Kaca';

  @override
  String get tab_bar_plain => 'Polos';

  @override
  String get tab_bar_small => 'Kecil';

  @override
  String get show_updates_badge => 'Tampilkan lencana untuk bab baru';

  @override
  String get show_updates_badge_description =>
      'Menghitung bab yang ditemukan sejak terakhir kali Anda membuka Pembaruan';

  @override
  String get full_screen_player => 'Gunakan Layar Penuh';

  @override
  String episode_progress(Object n) {
    return 'di $n';
  }

  @override
  String n_episodes(int n) {
    return '$n episode';
  }

  @override
  String missing_episodes(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count episode hilang',
      one: '1 episode hilang',
    );
    return '$_temp0';
  }

  @override
  String get manga_sources => 'Sumber Manga';

  @override
  String get anime_sources => 'Sumber Anime';

  @override
  String get novel_sources => 'Sumber Novel';

  @override
  String get anime_extensions => 'Ekstensi Anime';

  @override
  String get manga_extensions => 'Ekstensi Manga';

  @override
  String get novel_extensions => 'Ekstensi Novel';

  @override
  String get extension_settings => 'Pengaturan ekstensi';

  @override
  String get anime => 'Anime';

  @override
  String get manga => 'Manga';

  @override
  String get novel => 'Novel';

  @override
  String get library_no_category_exist => 'Anda belum memiliki kategori';

  @override
  String get watching => 'Menonton';

  @override
  String get plan_to_watch => 'Rencana untuk menonton';

  @override
  String get re_watching => 'Menonton ulang';

  @override
  String get episodes => 'Episode';

  @override
  String get download => 'Unduh';

  @override
  String get upload => 'Unggah';

  @override
  String get new_update_available => 'Pembaruan baru tersedia';

  @override
  String get searching_for_updates => 'Mencari pembaruan...';

  @override
  String get no_new_updates_available => 'Tidak ada pembaruan baru';

  @override
  String get uninstall => 'Copot pemasangan';

  @override
  String uninstall_extension(Object ext) {
    return 'Copot pemasangan ekstensi $ext?';
  }

  @override
  String double_tap_search_hint(Object type) {
    return 'Ketuk dua kali untuk mencari semua $type';
  }

  @override
  String get show_nav_double_tap_tooltip =>
      'Tampilkan petunjuk pencarian ketuk dua kali';

  @override
  String get show_nav_double_tap_tooltip_subtitle =>
      'Tampilkan petunjuk pada tab Perpustakaan yang menjelaskan bahwa mengetuk dua kali akan membuka Pencarian global';

  @override
  String already_in_library(Object source, Object title) {
    return '\"$title\" sudah ada di perpustakaan Anda melalui $source.';
  }

  @override
  String get add_anyway => 'Tetap Tambahkan';

  @override
  String get extension_detail => 'Detail ekstensi';

  @override
  String get scale_type => 'Tipe skala';

  @override
  String get scale_type_fit_screen => 'Sesuai layar';

  @override
  String get scale_type_stretch => 'Penuhi';

  @override
  String get scale_type_fit_width => 'Sesuai lebar';

  @override
  String get scale_type_fit_height => 'Sesuai tinggi';

  @override
  String get scale_type_original_size => 'Ukuran asli';

  @override
  String get page_preload_amount => 'Halaman yang dimuat lebih dulu';

  @override
  String get page_preload_amount_subtitle =>
      'Jumlah halaman yang akan dimuat sebelumnya saat membaca. Nilai yang lebih tinggi akan menghasilkan pengalaman membaca yang lebih lancar, dengan biaya penggunaan cache dan jaringan yang lebih tinggi.';

  @override
  String get image_loading_error => 'Gambar ini tidak dapat dimuat';

  @override
  String get page_error_no_connection => 'Tidak ada koneksi';

  @override
  String get page_error_busy => 'Server sedang sibuk';

  @override
  String get page_error_not_found => 'Halaman tidak ditemukan';

  @override
  String get add_episodes => 'Tambah Episode';

  @override
  String get video_quality => 'Kualitas';

  @override
  String get video_subtitle => 'Subtitle';

  @override
  String get check_for_extension_updates => 'Periksa pembaruan ekstensi';

  @override
  String get auto_extensions_updates => 'Pembaruan ekstensi otomatis';

  @override
  String get check_for_app_updates => 'Periksa pembaruan aplikasi saat mulai';

  @override
  String get reading_mode => 'Mode membaca';

  @override
  String get custom_filter => 'Filter khusus';

  @override
  String get background_from_page => 'Dari halaman';

  @override
  String get background_from_page_hint =>
      'Halaman mengambil warna tepinya sendiri; strip tetap hitam';

  @override
  String get background_color => 'Warna latar belakang';

  @override
  String get white => 'Putih';

  @override
  String get black => 'Hitam';

  @override
  String get grey => 'Abu-abu';

  @override
  String get automaic => 'Otomatis';

  @override
  String get load_more => 'Muat lebih banyak';

  @override
  String get cancel_all_for_this_series => 'Batalkan semua untuk judul ini';

  @override
  String get move_to_top => 'Pindahkan ke atas';

  @override
  String get move_series_to_top => 'Pindahkan judul ke atas';

  @override
  String get move_to_bottom => 'Pindahkan ke bawah';

  @override
  String get move_series_to_bottom => 'Pindahkan judul ke bawah';

  @override
  String get login => 'Masuk';

  @override
  String login_into(Object tracker) {
    return 'Masuk ke $tracker';
  }

  @override
  String get email_adress => 'Alamat Email';

  @override
  String get wrong_email_or_password => 'Email atau kata sandi salah';

  @override
  String get password => 'Kata Sandi';

  @override
  String log_out_from(Object tracker) {
    return 'Keluar dari $tracker?';
  }

  @override
  String get log_out => 'Keluar';

  @override
  String get update_pending => 'Pembaruan tertunda';

  @override
  String get update_all => 'Perbarui semua';

  @override
  String get backup_and_restore => 'Cadangan dan Pulihkan';

  @override
  String get create_backup => 'Buat cadangan';

  @override
  String get backup_now_without_keys => 'Semua kecuali kunci dan info masuk';

  @override
  String get backup_now_all => 'Semua, termasuk kunci dan info masuk';

  @override
  String get back_up_now => 'Cadangkan sekarang';

  @override
  String get restore_backup => 'Pulihkan cadangan';

  @override
  String get encrypt_backups => 'Enkripsi cadangan';

  @override
  String get encrypt_backups_info =>
      'Lindungi file cadangan dengan kata sandi menggunakan enkripsi AES';

  @override
  String get no_secure_storage => 'Penyimpanan aman tidak ditemukan';

  @override
  String get no_keyring_warning =>
      'Sistem ini tidak memiliki layanan keyring (misalnya gnome-keyring atau kwallet di Linux), jadi kata sandi tidak bisa disimpan dengan aman.\n\nSimpan tanpa enkripsi di database lokal aplikasi? Siapa pun yang bisa mengakses data aplikasi di perangkat ini akan dapat membacanya.';

  @override
  String get backup_store_unencrypted => 'Simpan tanpa enkripsi';

  @override
  String get enter_backup_password => 'Masukkan kata sandi cadangan';

  @override
  String get incorrect_password_try_again => 'Kata sandi salah, coba lagi.';

  @override
  String get set_backup_password => 'Atur kata sandi cadangan';

  @override
  String get confirm_password => 'Konfirmasi kata sandi';

  @override
  String get passwords_do_not_match => 'Kata sandi tidak cocok';

  @override
  String get password_required_to_restore =>
      'Kata sandi diperlukan untuk memulihkan cadangan ini.';

  @override
  String get backup_frequency => 'Frekuensi cadangan';

  @override
  String get backup_location => 'Lokasi cadangan';

  @override
  String get backup_and_restore_warning_info =>
      'Anda harus menyimpan salinan cadangan di tempat lain juga';

  @override
  String get every_6_hours => 'Setiap 6 jam';

  @override
  String get every_12_hours => 'Setiap 12 jam';

  @override
  String get daily => 'Setiap hari';

  @override
  String get every_2_days => 'Setiap 2 hari';

  @override
  String get weekly => 'Mingguan';

  @override
  String get restore_sync_question_title => 'Sinkronkan pemulihan ini?';

  @override
  String get restore_sync_question_message_replace =>
      'Perangkat ini disinkronkan dengan perangkat Anda yang lain. Unggah perpustakaan yang dipulihkan sekarang? Isi cadangan menggantikan yang ada di sana; judul yang tidak ada di cadangan tetap ada di sana. Jika tidak, tidak ada yang diunggah.';

  @override
  String get restore_sync_question_message_merge =>
      'Perangkat ini disinkronkan dengan perangkat Anda yang lain. Sinkronkan perubahan dari pemulihan ini sekarang? Data yang lebih baru di sana tetap dipertahankan. Jika tidak, perubahan dikirim pada sinkronisasi berikutnya.';

  @override
  String get restore_sync_question_skip => 'Jangan sekarang';

  @override
  String get restore_sync_question_confirm => 'Ya, sinkronkan';

  @override
  String get restore_sync_disabled_question_title =>
      'Sinkronisasi dinonaktifkan';

  @override
  String get restore_sync_disabled_question_message =>
      'Sinkronisasi mati. Aktifkan kembali dan unggah data yang dipulihkan?';

  @override
  String get restore_sync_question_reenable => 'Ya, aktifkan dan sinkronkan';

  @override
  String get restore_sync_question_keep_disabled => 'Biarkan dinonaktifkan';

  @override
  String get restore_sync_uploading => 'Menyinkronkan data yang dipulihkan…';

  @override
  String get restore_sync_upload_success =>
      'Data yang dipulihkan sudah disinkronkan';

  @override
  String get services => 'Layanan';

  @override
  String get tracking_warning_info =>
      'Yang Anda baca atau tonton dikirim ke situs-situs ini. Tautkan judul lewat Pelacakan di halamannya.';

  @override
  String get use_page_tap_zones => 'Ketuk sisi layar untuk membalik halaman';

  @override
  String get manage_trackers => 'Kelola pelacak';

  @override
  String get restore => 'Pulihkan';

  @override
  String get restore_here => 'Pulihkan di sini';

  @override
  String get save_as => 'Simpan sebagai';

  @override
  String get backups => 'Cadangan';

  @override
  String get by_name => 'Berdasarkan nama';

  @override
  String get chapter_order => 'Urutan bab';

  @override
  String get sort_in_order => 'Berurutan';

  @override
  String get sort_by_date => 'Menurut tanggal';

  @override
  String get sort_by_group => 'Menurut grup';

  @override
  String get sort_first_to_last => 'Pertama ke terakhir';

  @override
  String get sort_last_to_first => 'Terakhir ke pertama';

  @override
  String get sort_oldest_first => 'Terlama dulu';

  @override
  String get sort_newest_first => 'Terbaru dulu';

  @override
  String get sort_a_to_z => 'A ke Z';

  @override
  String get sort_z_to_a => 'Z ke A';

  @override
  String get use_for_all_manga => 'Pakai untuk semua manga';

  @override
  String get use_for_all_novels => 'Pakai untuk semua novel';

  @override
  String get use_for_all_anime => 'Pakai untuk semua anime';

  @override
  String get default_order_changed => 'Urutan default diubah';

  @override
  String get installed => 'Terpasang';

  @override
  String get auto_scroll => 'Gulir otomatis';

  @override
  String get auto_scroll_continuous_only =>
      'Hanya saat membaca dalam mode bersambung';

  @override
  String get video_audio => 'Audio';

  @override
  String get player => 'Pemutar';

  @override
  String get markEpisodeAsSeenSetting =>
      'Kapan episode ditandai sudah ditonton';

  @override
  String get mark_duplicate_chapters_read =>
      'Tandai nomor bab duplikat sebagai dibaca';

  @override
  String get skip_read_chapters => 'Lewati bab yang sudah dibaca';

  @override
  String get skip_read_chapters_subtitle =>
      'Bab berikutnya dan sebelumnya akan melewati bab yang sudah dibaca.';

  @override
  String get skip_filtered_chapters => 'Lewati bab yang difilter';

  @override
  String get skip_duplicate_chapters => 'Lewati bab duplikat';

  @override
  String get skip_duplicate_chapters_subtitle =>
      'Baca satu salinan untuk setiap nomor bab, dari scanlator yang sama jika ada.';

  @override
  String get default_playback_speed_length => 'Kecepatan pemutaran default';

  @override
  String get updateProgressAfterReading => 'Perbarui kemajuan setelah membaca';

  @override
  String get no_sources_installed => 'Tidak ada sumber yang terpasang!';

  @override
  String get show_extensions => 'Tampilkan ekstensi';

  @override
  String get skip_back_forward_by => 'Lompat mundur dan maju sebesar';

  @override
  String get skip_back_forward_by_info =>
      'Di pemutar, di layar terkunci, dan saat membaca keras';

  @override
  String get enable_auto_skip => 'Lewati otomatis';

  @override
  String get aniskip_button_timeout => 'Tombol lewati tampil selama';

  @override
  String get skip_opening => 'Lewati opening';

  @override
  String get skip_ending => 'Lewati ending';

  @override
  String get skip_recap => 'Lewati rekap';

  @override
  String get openings_endings => 'Opening dan ending';

  @override
  String get enable_auto_skip_info =>
      'Jika nonaktif, tombol Lewati yang ditampilkan';

  @override
  String get aniskip_about =>
      'Waktu yang ditandai penonton, untuk banyak anime';

  @override
  String get aniskip_searching => 'Mencari episode ini…';

  @override
  String get aniskip_no_times => 'Tidak ada waktu untuk episode ini';

  @override
  String get aniskip_no_show => 'Acara tidak ditemukan';

  @override
  String get aniskip_failed => 'AniSkip tidak bisa dijangkau';

  @override
  String get aniskip_show => 'Acara';

  @override
  String get own_skip_times => 'Waktu milik acara ini';

  @override
  String get own_skip_times_info => 'Dipakai jika AniSkip tidak punya.';

  @override
  String get skip_button_jumps => 'Tombol Lewati melompat';

  @override
  String get skip_part_opening => 'Opening';

  @override
  String get skip_part_ending => 'Ending';

  @override
  String get skip_part_recap => 'Rekap';

  @override
  String get skip_starts_at => 'Mulai pada';

  @override
  String get skip_ending_too_long =>
      'Tidak dilewati: ending harus lebih pendek dari setengah episode';

  @override
  String get skip_ending_too_long_file =>
      'Tidak dilewati: ending harus lebih pendek dari setengah file';

  @override
  String get opening_skipped => 'Opening dilewati';

  @override
  String get ending_skipped => 'Ending dilewati';

  @override
  String get recap_skipped => 'Rekap dilewati';

  @override
  String get fullscreen => 'Layar Penuh';

  @override
  String get fullscreen_wayland_info =>
      'Di Wayland, tidak diterapkan saat dibuka: mengubah jendela ke layar penuh dapat membuat aplikasi membeku (bug Flutter)';

  @override
  String get update_library => 'Perbarui perpustakaan';

  @override
  String get update_category => 'Perbarui kategori';

  @override
  String library_update_progress(Object cur, num failed, Object max) {
    String _temp0 = intl.Intl.pluralLogic(
      failed,
      locale: localeName,
      other: ' · $failed gagal',
      zero: '',
    );
    return '$cur / $max$_temp0';
  }

  @override
  String get library_update_running => 'Pembaruan perpustakaan sedang berjalan';

  @override
  String get next_chapter => 'Bab berikutnya';

  @override
  String get next_5_chapters => '5 bab berikutnya';

  @override
  String get next_10_chapters => '10 bab berikutnya';

  @override
  String get next_25_chapters => '25 bab berikutnya';

  @override
  String get all_chapters => 'Semua bab';

  @override
  String get next_episode => 'Episode berikutnya';

  @override
  String get next_5_episodes => '5 episode berikutnya';

  @override
  String get next_10_episodes => '10 episode berikutnya';

  @override
  String get next_25_episodes => '25 episode berikutnya';

  @override
  String get all_episodes => 'Semua episode';

  @override
  String get cover_saved => 'Sampul disimpan';

  @override
  String get cover_save_failed => 'Tidak bisa menyimpan sampul';

  @override
  String get cover_share_failed => 'Tidak bisa membagikan sampul';

  @override
  String get set_as_cover => 'Atur sebagai sampul';

  @override
  String get use_this_as_cover_art => 'Gunakan ini sebagai gambar sampul?';

  @override
  String get save => 'Simpan';

  @override
  String get picture_saved => 'Gambar disimpan';

  @override
  String get picture_saved_to_photos => 'Gambar disimpan ke Foto';

  @override
  String get cover_updated => 'Sampul diperbarui';

  @override
  String get cover_removed => 'Sampul dihapus';

  @override
  String cover_too_large(String size) {
    return 'Gambar sampul lebih besar dari 5 MB ($size MB), jadi dilewati.';
  }

  @override
  String get all => 'Semua';

  @override
  String tv_category_hidden(Object name) {
    return '“$name” disembunyikan · tahan OK pada “Semua” untuk menampilkannya';
  }

  @override
  String get tv_no_hidden_categories => 'Tidak ada kategori tersembunyi';

  @override
  String get include_subtitles => 'Sertakan subtitle';

  @override
  String get blend_mode_default => 'Standar';

  @override
  String get blend_mode_multiply => 'Kalikan';

  @override
  String get blend_mode_screen => 'Layar';

  @override
  String get blend_mode_overlay => 'Tumpang tindih';

  @override
  String get blend_mode_colorDodge => 'Color Dodge';

  @override
  String get blend_mode_lighten => 'Mencerahkan';

  @override
  String get blend_mode_colorBurn => 'Color Burn';

  @override
  String get blend_mode_darken => 'Menggelapkan';

  @override
  String get blend_mode_difference => 'Perbedaan';

  @override
  String get blend_mode_saturation => 'Saturasi';

  @override
  String get blend_mode_softLight => 'Cahaya lembut';

  @override
  String get blend_mode_plus => 'Tambah';

  @override
  String get blend_mode_exclusion => 'Pengecualian';

  @override
  String get custom_color_filter => 'Filter warna kustom';

  @override
  String get color_filter_blend_mode => 'Mode pencampuran filter warna';

  @override
  String get enable_all => 'Aktifkan semua';

  @override
  String get disable_all => 'Nonaktifkan semua';

  @override
  String get font => 'Jenis Huruf';

  @override
  String font_download_failed(String name) {
    return 'Tidak bisa mengunduh font $name';
  }

  @override
  String get color => 'Warna';

  @override
  String get font_size => 'Ukuran Huruf';

  @override
  String get text => 'Teks';

  @override
  String get border => 'Batas';

  @override
  String get background => 'Latar Belakang';

  @override
  String get no_subtite_warning_message =>
      'Tidak berpengaruh karena tidak ada trek subtitle dalam video ini';

  @override
  String get grid_size => 'Ukuran Grid';

  @override
  String n_per_row(Object n) {
    return '$n per baris';
  }

  @override
  String get horizontal_continious => 'Horizontal berkelanjutan';

  @override
  String get edit_code => 'Edit kode';

  @override
  String get subtitles_on_by_default => 'Aktifkan subtitle';

  @override
  String get subtitles_on_by_default_info =>
      'Jika nonaktif, episode dimulai tanpa subtitle sampai Anda memilih trek';

  @override
  String get use_libass => 'Subtitle bergaya (ASS)';

  @override
  String get use_libass_info =>
      'Menggambar subtitle dengan font, warna, dan posisinya sendiri. Jika nonaktif, semuanya teks biasa dengan gaya Anda.';

  @override
  String get override_ass_subtitles => 'Gunakan gaya subtitle saya';

  @override
  String get override_ass_subtitles_info =>
      'Menerapkan ukuran dan warna Anda ke semua subtitle, termasuk ASS. Jika nonaktif, subtitle memakai gaya bawaannya';

  @override
  String get torrent_stream => 'Aliran Torrent';

  @override
  String get add_torrent => 'Tambahkan torrent';

  @override
  String get enter_torrent_hint_text => 'Masukkan magnet atau URL file torrent';

  @override
  String get torrent_url => 'URL torrent';

  @override
  String get or => 'ATAU';

  @override
  String get advanced => 'Lanjutan';

  @override
  String n_hour_ago(Object hour) {
    return '$hour jam yang lalu';
  }

  @override
  String n_hours_ago(Object hours) {
    return '$hours jam yang lalu';
  }

  @override
  String n_minute_ago(Object minute) {
    return '$minute menit yang lalu';
  }

  @override
  String n_minutes_ago(Object minutes) {
    return '$minutes menit yang lalu';
  }

  @override
  String n_day_ago(Object day) {
    return '$day hari yang lalu';
  }

  @override
  String get now => 'sekarang';

  @override
  String get storage => 'Penyimpanan';

  @override
  String get cache_cleared => 'Cache dihapus';

  @override
  String get clear_cache => 'Bersihkan cache';

  @override
  String get backup_source_accounts_info =>
      'Akun yang diketik di pengaturan sumber hanya disimpan bila cadangan memiliki kata sandi';

  @override
  String get backup_keys_and_sign_ins => 'Kunci dan info masuk';

  @override
  String get backup_keys_and_sign_ins_info =>
      'Pelacak, cookie, serta kunci penerjemah, AI, dan suara';

  @override
  String get backup_keys_locked_note =>
      'File dikunci dengan kata sandi. Tanpa kata sandi itu, tidak ada yang bisa membukanya.';

  @override
  String get backup_lock_title => 'Kunci cadangan ini';

  @override
  String get backup_lock_info =>
      'Tanpa kata sandi ini, tidak ada yang bisa membuka file-nya, bahkan untuk mengembalikan perpustakaan Anda. Simpan di tempat yang aman.';

  @override
  String get backup_use_saved_password => 'Pakai kata sandi cadangan saya';

  @override
  String get backup_creating => 'Membuat cadangan…';

  @override
  String get backup_opening => 'Membuka cadangan…';

  @override
  String get backup_locked_keys_info =>
      'Cadangan ini berisi kunci dan info masuk. Masukkan kata sandi yang dipakai untuk menguncinya.';

  @override
  String get backup_damaged => 'File cadangan ini rusak atau tidak lengkap.';

  @override
  String get backup_holds => 'Cadangan ini berisi:';

  @override
  String backup_sign_ins_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count info masuk',
      one: '1 info masuk',
    );
    return '$_temp0';
  }

  @override
  String backup_keys_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kunci',
      one: '1 kunci',
    );
    return '$_temp0';
  }

  @override
  String backup_cookie_sites(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cookie untuk $count situs',
      one: 'Cookie untuk 1 situs',
    );
    return '$_temp0';
  }

  @override
  String backup_list_line(String what, String names) {
    return '$what: $names';
  }

  @override
  String backup_cookies_of_sites(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'cookie $count situs',
      one: 'cookie 1 situs',
    );
    return '$_temp0';
  }

  @override
  String backup_differs(String names) {
    return 'Perangkat ini punya yang lain untuk: $names.';
  }

  @override
  String get backup_keep_device => 'Pertahankan milik perangkat';

  @override
  String get backup_use_file => 'Pakai milik cadangan';

  @override
  String get backup_came_along => 'Dipulihkan:';

  @override
  String get backup_nothing_came =>
      'Tidak ada info masuk atau kunci yang diubah.';

  @override
  String get backup_by_hand =>
      'Masih perlu dilakukan sendiri: pasangkan lagi untuk sinkronisasi jika Anda memakainya; unduh atau impor lagi bab, episode, dan buku Anda; serta atur pembaca buku, yang pengaturannya disimpan masing-masing perangkat.';

  @override
  String get backup_keys_not_saved =>
      'Beberapa kunci atau info masuk tidak bisa disimpan di perangkat ini. Masukkan lagi di Pengaturan.';

  @override
  String get backup_password_missing =>
      'kata sandinya tidak ada di perangkat ini. Atur lagi di \"Cadangan dan sinkronisasi\".';

  @override
  String get create => 'Buat';

  @override
  String get downloads_are_limited_to_wifi =>
      'Unduhan dibatasi hanya untuk Wi-Fi';

  @override
  String get android_proxy_server =>
      'Server Proxy Android (M-Extension-Server)';

  @override
  String get get_sync_server => 'Dapatkan Server Sinkronisasi di sini';

  @override
  String get undefined => 'Tidak terdefinisi';

  @override
  String get remove_extensions_repo => 'Hapus URL repositori';

  @override
  String get url_cannot_be_empty => 'URL tidak boleh kosong';

  @override
  String get repo_url => 'Alamat repositori';

  @override
  String get invalid_url_format => 'Format URL tidak valid';

  @override
  String get repo_url_hint => 'Indeks repositori atau alamat situsnya';

  @override
  String get invalid_repo_source => 'Sumber tidak valid - hapus';

  @override
  String get clear_all_sources => 'Hapus semua sumber';

  @override
  String get clear_all_sources_msg =>
      'Menghapus semua sumber, termasuk ekstensi yang terpasang';

  @override
  String get clear_all_sources_confirm =>
      'Ini menghapus semua sumber, termasuk ekstensi terpasang dan yang Anda tulis di editor kode. Tindakan ini tidak bisa dibatalkan. Lanjutkan?';

  @override
  String get sources_cleared => 'Sumber dihapus!';

  @override
  String get repo_added => 'Repositori sumber ditambahkan!';

  @override
  String get repo_already_exists => 'Repositori sudah ada!';

  @override
  String get add_repo => 'Tambahkan repositori?';

  @override
  String get add_repo_sources_to_add =>
      'Daftar ekstensi yang akan ditambahkan:';

  @override
  String get add_repo_warning =>
      'Ekstensi dari repositori ini berjalan di dalam aplikasi. Tambahkan hanya repositori yang Anda percaya.';

  @override
  String get genre_search_library => 'Cari genre di perpustakaan';

  @override
  String get genre_search_source => 'Jelajahi di sumber';

  @override
  String get source_not_added => 'Sumber belum terpasang';

  @override
  String get chapter_has_no_text => 'Bab ini tidak berisi teks.';

  @override
  String get load_own_subtitles => 'Muat subtitle Anda sendiri...';

  @override
  String get search_subtitles => 'Cari subtitle online...';

  @override
  String get find_subtitles => 'Cari subtitle';

  @override
  String get subtitle_fits => 'Cocok dengan video ini';

  @override
  String get subtitle_hearing => 'untuk tunarungu';

  @override
  String get subtitle_on_page => 'opens the site\'s page';

  @override
  String get subtitle_first_line => 'Baris pertama';

  @override
  String get subtitle_second_line => 'Baris kedua';

  @override
  String get subtitle_by_itself => 'Cari otomatis subtitle episode berikutnya';

  @override
  String get subtitle_word_timeout => 'tidak ada jawaban';

  @override
  String get subtitle_word_limit => 'batas';

  @override
  String get subtitle_word_refused => 'ditolak';

  @override
  String get subtitle_word_unreachable => 'offline';

  @override
  String get subtitle_word_key => 'kunci ditolak';

  @override
  String get subtitle_switch_off => 'Matikan';

  @override
  String get subtitle_switch_on => 'Nyalakan';

  @override
  String get subtitle_add_key => 'Tambah kunci';

  @override
  String get subtitle_change_key => 'Ubah kunci';

  @override
  String get subtitle_keys => 'Kunci untuk sumber subtitle';

  @override
  String get subtitle_key_added => 'Sudah ditambahkan';

  @override
  String get subtitle_key_missing => 'Belum ditambahkan';

  @override
  String get subtitle_key_unchecked =>
      'Disimpan, tetapi belum bisa diperiksa sekarang';

  @override
  String get subtitle_key => 'Kunci';

  @override
  String get subtitle_second_delay => 'Jeda baris kedua';

  @override
  String get learning_line_back => 'Baris sebelumnya';

  @override
  String get learning_line_again => 'Ulangi';

  @override
  String get learning_line_next => 'Baris berikutnya';

  @override
  String get learning_hold_to_see => 'Tahan untuk melihat baris';

  @override
  String get learning_all_lines => 'Semua baris';

  @override
  String get learning_search_lines => 'Cari di baris';

  @override
  String get learning_timing => 'Waktu';

  @override
  String get learning_tap_heard => 'Ketuk baris yang Anda dengar';

  @override
  String get learning_tap_heard_info =>
      'Video tetap berjalan. Subtitle digeser agar baris ini muncul sekarang.';

  @override
  String learning_later(String seconds) {
    return 'Kini $seconds dtk lebih lambat dari berkas';
  }

  @override
  String learning_earlier(String seconds) {
    return 'Kini $seconds dtk lebih cepat dari berkas';
  }

  @override
  String get learning_lines_so_far =>
      'Subtitle ini ada di dalam berkas video, jadi barisnya muncul seiring diputar';

  @override
  String get learning_lines_pictures =>
      'Subtitle ini berupa gambar, jadi tidak bisa didaftar';

  @override
  String get learning_lines_none => 'Tidak ada subtitle yang aktif';

  @override
  String get learning_no_words => 'Tidak ada kata di situ';

  @override
  String get learning_read_failed => 'Gambar tidak dapat dibaca';

  @override
  String extension_notes(Object notes) {
    return 'Catatan: $notes';
  }

  @override
  String get unsupported_repo =>
      'Repositori ini bukan indeks ekstensi yang didukung.';

  @override
  String get adding_repo => 'Menambahkan repositori...';

  @override
  String get repo_unreachable =>
      'Tidak bisa menjangkau repositori. Periksa koneksi Anda.';

  @override
  String get end_of_chapter => 'Akhir bab';

  @override
  String get chapter_completed => 'Bab selesai';

  @override
  String get continue_to_next_chapter =>
      'Teruskan untuk membaca bab berikutnya';

  @override
  String get no_next_chapter => 'Tidak ada bab berikutnya';

  @override
  String get nothing_to_resume => 'Belum ada yang bisa dilanjutkan';

  @override
  String get you_have_finished_reading => 'Anda telah selesai membaca';

  @override
  String get return_to_the_list_of_chapters => 'Kembali ke daftar bab';

  @override
  String get read_next => 'Baca berikutnya';

  @override
  String get watch_next => 'Tonton berikutnya';

  @override
  String count_left(int count) {
    return 'Sisa $count';
  }

  @override
  String percent_left(int percent) {
    return 'Sisa $percent%';
  }

  @override
  String n_downloaded(int count) {
    return '$count diunduh';
  }

  @override
  String n_unread(int count) {
    return '$count belum dibaca';
  }

  @override
  String n_unwatched(int count) {
    return '$count belum ditonton';
  }

  @override
  String get hwdec => 'Dekoder perangkat keras';

  @override
  String get enable_hardware_accel => 'Akselerasi perangkat keras';

  @override
  String get enable_hardware_accel_info =>
      'Ubah jika video tersendat, tampil rusak, atau membuat aplikasi mogok';

  @override
  String get track_library_navigate => 'Tampilkan di perpustakaan';

  @override
  String get track_library_add_confirm =>
      'Tambahkan judul ini ke perpustakaan Anda?';

  @override
  String get tracker_not_signed_in =>
      'Belum masuk. Masuk di Pengaturan > Pelacakan.';

  @override
  String tracker_linked(String tracker) {
    return 'Ditautkan ke $tracker';
  }

  @override
  String mark_range_as_read(String range) {
    return 'Tandai $range sudah dibaca';
  }

  @override
  String mark_range_as_watched(String range) {
    return 'Tandai $range sudah ditonton';
  }

  @override
  String get tracker_unlink => 'Lepas tautan';

  @override
  String get tracker_not_on_list => 'Tidak ada di daftar Anda';

  @override
  String get tracker_checking => 'Memeriksa daftar Anda…';

  @override
  String get tracker_check_failed => 'Tidak bisa memeriksa daftar Anda';

  @override
  String tracker_add_as(String tracker) {
    return 'Tambahkan ke $tracker sebagai';
  }

  @override
  String tracker_at_episode(int number) {
    return 'Anda di episode $number';
  }

  @override
  String tracker_at_chapter(int number) {
    return 'Anda di bab $number';
  }

  @override
  String get tracker_is_this_it => 'Ini judulnya?';

  @override
  String get tracker_link_it => 'Ya, tautkan';

  @override
  String get tracker_search_another => 'Cari yang lain';

  @override
  String get tracker_finished => 'Selesai';

  @override
  String get format_ona => 'Serial web';

  @override
  String get format_movie => 'Film';

  @override
  String get format_tv => 'Serial TV';

  @override
  String get format_special => 'Spesial';

  @override
  String get format_music => 'Video musik';

  @override
  String get format_one_shot => 'One-shot';

  @override
  String get format_light_novel => 'Novel ringan';

  @override
  String get tracker_airing => 'Sedang tayang';

  @override
  String get tracker_not_out => 'Belum rilis';

  @override
  String tracker_aired_of(int aired, int count) {
    return '$aired dari $count episode';
  }

  @override
  String tracker_open_on(String tracker) {
    return 'Buka di $tracker';
  }

  @override
  String get tracker_stop_info => 'Daftar Anda di situs tidak berubah';

  @override
  String get tracker_remove_from_list => 'Hapus dari daftar saya';

  @override
  String get tracker_remove_info =>
      'Menghapus status, skor, dan tanggal di sana';

  @override
  String tracker_removed(String tracker) {
    return 'Dihapus dari daftar $tracker Anda';
  }

  @override
  String tracker_remove_failed(String tracker) {
    return 'Tidak bisa menghapus dari daftar $tracker Anda';
  }

  @override
  String tracker_stopped(String tracker) {
    return 'Berhenti melacak di $tracker';
  }

  @override
  String tracker_season_entry(int number, String tracker) {
    return 'Musim $number adalah entri tersendiri di $tracker';
  }

  @override
  String get tracker_link => 'Tautkan';

  @override
  String tracker_link_season(int number) {
    return 'Tautkan musim $number';
  }

  @override
  String get tracker_link_all => 'Ya, tautkan semua';

  @override
  String get tracker_link_all_seasons => 'Tautkan semua musim';

  @override
  String tracker_seasons_do_not_fit(String tracker) {
    return 'Musim di $tracker tidak cocok dengan episode di sini';
  }

  @override
  String tracker_seasons_not_loaded(String tracker) {
    return 'Musim di $tracker tidak termuat';
  }

  @override
  String tracker_season_entries(String tracker, int entries, int episodes) {
    return '$tracker · $entries entri, $episodes episode';
  }

  @override
  String tracker_your_number_of(
    String kind,
    int here,
    int number,
    String season,
  ) {
    return '$here Anda adalah nomor $number dari $season';
  }

  @override
  String tracker_your_number(String kind, int here, int number) {
    return '$here Anda adalah nomor $number';
  }

  @override
  String tracker_mark_before(int count) {
    return 'Tandai $count sebelumnya sebagai selesai';
  }

  @override
  String tracker_watched_up_to(int number) {
    return 'Anda sudah menonton sampai $number di sini';
  }

  @override
  String tracker_other_seasons(int count) {
    return '$count musim lainnya';
  }

  @override
  String tracker_episode_range(int first, int last) {
    return '$first sampai $last';
  }

  @override
  String tracker_begins_at(int number) {
    return 'Mulai di episode $number';
  }

  @override
  String get tracker_begins_title => 'Mulai di episode';

  @override
  String tracker_later_seasons(int count) {
    return '$count musim berikutnya';
  }

  @override
  String tracker_earlier_seasons(int count) {
    return '$count musim sebelumnya';
  }

  @override
  String get tracker_tab_series_movies => 'Serial dan film';

  @override
  String get track_library_switch => 'Beralih ke pelacak lain';

  @override
  String get go_back => 'Kembali';

  @override
  String get enable_discord_rpc => 'Aktifkan Discord RPC';

  @override
  String get hide_discord_rpc_incognito =>
      'Sembunyikan Discord RPC saat Inkognito';

  @override
  String get rpc_show_reading_watching_progress =>
      'Tampilkan bab saat ini di Discord (memerlukan restart)';

  @override
  String get rpc_show_title => 'Tampilkan judul saat ini di Discord';

  @override
  String get rpc_show_cover_image =>
      'Tampilkan gambar sampul saat ini di Discord';

  @override
  String get enable_mpv => 'Aktifkan shader / skrip mpv';

  @override
  String get custom_buttons_need_mpv =>
      'Tombol kustom hanya berjalan saat ini aktif. Ketuk untuk membuka Lanjutan.';

  @override
  String get mpv_info => 'Mendukung skrip .js di bawah mpv/scripts/';

  @override
  String get mpv_redownload => 'Pulihkan file mpv';

  @override
  String get mpv_redownload_info =>
      'Mengganti file konfigurasi lama dengan yang baru';

  @override
  String get mpv_download =>
      'mpv memerlukan file pengaturannya. Tambahkan sekarang?';

  @override
  String get mpv_reset_message =>
      'Ini mengganti mpv.conf, input.conf, shader, dan skrip dengan bawaan aplikasi. Perubahan Anda pada file tersebut akan hilang.';

  @override
  String get mpv_config_ready => 'File konfigurasi MPV sudah siap';

  @override
  String get mpv_config_folder_failed =>
      'Tidak bisa membuka folder mpv. Pastikan aplikasi boleh memakai penyimpanan.';

  @override
  String get custom_buttons => 'Tombol kustom';

  @override
  String get custom_buttons_info =>
      'Jalankan kode Lua dengan tombol kustom. Tambahkan hanya kode yang Anda percaya';

  @override
  String get custom_buttons_edit => 'Edit tombol kustom';

  @override
  String get custom_buttons_add => 'Tambah tombol kustom';

  @override
  String get custom_buttons_added => 'Tombol kustom ditambahkan!';

  @override
  String get custom_buttons_delete => 'Hapus tombol kustom';

  @override
  String get custom_buttons_text => 'Teks tombol';

  @override
  String get custom_buttons_text_req => 'Teks tombol diperlukan';

  @override
  String get custom_buttons_js_code => 'Kode Lua';

  @override
  String get custom_buttons_js_code_req => 'Kode Lua wajib diisi';

  @override
  String get custom_buttons_js_code_long => 'Kode Lua (saat ditekan lama)';

  @override
  String get custom_buttons_startup => 'Kode Lua (saat mulai)';

  @override
  String get custom_buttons_add_warning =>
      'Tombol ini menjalankan kode Lua di bawah dalam pemutar video, yang dapat mengakses file Anda dan menjalankan program. Tambahkan hanya jika Anda memercayai asal tautan ini.';

  @override
  String get enable_gpu_next => 'Aktifkan gpu-next (khusus Android)';

  @override
  String get enable_gpu_next_info => 'Mesin rendering video baru';

  @override
  String get debanding => 'Debanding';

  @override
  String get debanding_none => 'Tidak ada';

  @override
  String get use_yuv420p => 'Gunakan format piksel YUV420P';

  @override
  String get use_yuv420p_info =>
      'Dapat memperbaiki layar hitam pada beberapa codec video, juga dapat meningkatkan kinerja dengan mengorbankan kualitas';

  @override
  String get audio_preferred_languages => 'Bahasa pilihan';

  @override
  String get audio_languages_help =>
      'Video dengan beberapa trek audio dimulai dengan bahasa pertama dalam daftar ini yang dimilikinya.';

  @override
  String get enable_audio_pitch_correction => 'Aktifkan koreksi nada audio';

  @override
  String get enable_audio_pitch_correction_info =>
      'Mencegah audio menjadi bernada tinggi pada kecepatan lebih cepat dan bernada rendah pada kecepatan lebih lambat';

  @override
  String get audio_channels => 'Kanal audio';

  @override
  String get audio_channels_auto => 'Otomatis';

  @override
  String get audio_channels_auto_safe => 'Otomatis (aman)';

  @override
  String get audio_channels_mono => 'Mono';

  @override
  String get audio_channels_stereo => 'Stereo';

  @override
  String get audio_channels_reverse_stereo => 'Stereo terbalik';

  @override
  String get volume_boost_cap => 'Batas peningkatan volume';

  @override
  String get subtitle_delay => 'Penundaan';

  @override
  String get subtitle_timing => 'Sinkronisasi subtitle';

  @override
  String get timing => 'Sinkronisasi';

  @override
  String get audio_delay => 'Penundaan audio';

  @override
  String get audio_delay_subtitle =>
      'Memutar suara lebih lambat (positif) atau lebih cepat (negatif) dari gambar. Nilai ini dipertahankan dari satu episode ke episode berikutnya.';

  @override
  String get subtitle_speed => 'Kecepatan';

  @override
  String get tracks => 'Trek';

  @override
  String get playback_speed => 'Kecepatan pemutaran';

  @override
  String get shaders => 'Shader';

  @override
  String get stats_toggle => 'Tampilkan/sembunyikan statistik';

  @override
  String stats_page(int page) {
    return 'Halaman statistik $page';
  }

  @override
  String get clear_shaders => 'Lepas shader';

  @override
  String get video_fit => 'Kesesuaian';

  @override
  String get calendar_info =>
      'Tanggal berasal dari sumber, Bangumi, atau AniList. Jika tidak ada, tanggal diperkirakan dari rilis sebelumnya.';

  @override
  String in_n_day(Object days) {
    return 'dalam $days hari';
  }

  @override
  String in_n_days(Object days) {
    return 'dalam $days hari';
  }

  @override
  String get clear_library => 'Bersihkan perpustakaan';

  @override
  String get clear_library_desc =>
      'Pilih untuk menghapus semua entri manga, anime dan/atau novel';

  @override
  String watch_order_source_community_list(String name, String author) {
    return '$name oleh $author';
  }

  @override
  String watch_order_source_official_collection(String name) {
    return 'Koleksi resmi Trakt: $name';
  }

  @override
  String watch_order_source_trakt_collection(String name) {
    return 'Koleksi Trakt: $name';
  }

  @override
  String watch_order_source_seasons(String title) {
    return 'Musim $title';
  }

  @override
  String get watch_order_select_source => 'Sumber urutan';

  @override
  String get watch_order_incomplete => 'Sebagian judul mungkin tidak ada';

  @override
  String watch_order_season(int number) {
    return 'Musim $number';
  }

  @override
  String watch_order_episode(int number) {
    return 'Episode $number';
  }

  @override
  String get local_folder_structure => 'Struktur folder lokal';

  @override
  String get local_folder => 'Folder lokal';

  @override
  String get add_local_folder => 'Tambah folder lokal';

  @override
  String get rescan_local_folder => 'Pindai ulang semua folder lokal sekarang';

  @override
  String get clear_local_library => 'Bersihkan perpustakaan lokal';

  @override
  String get clear_local_library_desc =>
      'Hapus entri folder dan arsip lokal dari perpustakaan';

  @override
  String get clear_local_library_msg =>
      'Ini akan menghapus entri folder dan arsip lokal dari perpustakaan. Judul folder tetap menyimpan progres membacanya dan tidak ditambahkan lagi oleh pemindaian berikutnya. Judul yang diimpor dihapus beserta salinan filenya yang disimpan aplikasi; file di folder Anda tetap ada.';

  @override
  String get custom => 'Kustom';

  @override
  String failed_to_create_cbz(Object error) {
    return 'Gagal membuat CBZ: $error';
  }

  @override
  String error_reading_cover_image(Object error) {
    return 'Gagal membaca gambar sampul: $error';
  }

  @override
  String error_reading_metadata(Object error) {
    return 'Gagal membaca metadata: $error';
  }

  @override
  String error_reading_chapter_cover_image(Object error) {
    return 'Gagal membaca sampul bab: $error';
  }

  @override
  String error_reading_archive_cover_image(Object error) {
    return 'Gagal membaca sampul arsip: $error';
  }

  @override
  String error_getting_local_library(Object error) {
    return 'Gagal memuat perpustakaan lokal: $error';
  }

  @override
  String get export_metadata => 'Ekspor metadata';

  @override
  String get exported => 'Diekspor';

  @override
  String failed_to_export_metadata(Object error) {
    return 'Gagal mengekspor metadata: $error';
  }

  @override
  String get cloudflare_resolution_webview_server_start_failed =>
      'Gagal memulai server webview Cloudflare.';

  @override
  String get cloudflare_add_bypass_url =>
      'Pemeriksaan Cloudflare. Tambahkan URL bypass di Pengaturan > Sumber.';

  @override
  String tracker_token_expired(Object tracker) {
    return 'Token $tracker kedaluwarsa';
  }

  @override
  String get video_list_empty => 'Daftar video kosong';

  @override
  String get video_ended_early => 'Video berakhir terlalu cepat';

  @override
  String get show_controls => 'Tampilkan kontrol';

  @override
  String get hide_controls => 'Sembunyikan kontrol';

  @override
  String could_not_launch_url(Object url) {
    return 'Tidak dapat membuka $url';
  }

  @override
  String get text_align => 'Perataan Teks';

  @override
  String get text_align_left => 'Rata kiri';

  @override
  String get text_align_center => 'Rata tengah';

  @override
  String get text_align_right => 'Rata kanan';

  @override
  String get text_align_justify => 'Rata kiri-kanan';

  @override
  String get line_height => 'Tinggi Baris';

  @override
  String get show_scroll_percentage => 'Tampilkan Persentase Scroll';

  @override
  String get remove_extra_paragraph_spacing => 'Hapus Spasi Ekstra Paragraf';

  @override
  String select_label_color(Object label) {
    return 'Pilih Warna $label';
  }

  @override
  String get default_user_agent => 'Agen Pengguna Bawaan';

  @override
  String get forceLandscapeMode => 'Paksa Mode Lanskap';

  @override
  String get remember_player_volume => 'Ingat volume';

  @override
  String get picture_in_picture => 'Gambar dalam gambar';

  @override
  String get pip_on_leave => 'Gambar dalam gambar saat keluar dari aplikasi';

  @override
  String get pip_on_leave_info =>
      'Saat Anda ke layar utama, video tetap diputar di jendela kecil';

  @override
  String get keep_audio_in_background => 'Terus putar audio di latar belakang';

  @override
  String get keep_audio_in_background_info =>
      'Saat Anda mengunci ponsel atau keluar dari aplikasi tanpa gambar dalam gambar, suara terus berjalan dan bisa dikontrol dari layar terkunci. Jika nonaktif, video dijeda sampai Anda kembali.';

  @override
  String get remember_player_volume_subtitle =>
      'Mulai setiap episode pada volume terakhir yang digunakan di episode sebelumnya';

  @override
  String get remember_player_brightness => 'Ingat kecerahan';

  @override
  String get dns_over_https => 'DNS-over-HTTPS (DoH)';

  @override
  String get dns_provider => 'Penyedia DNS';

  @override
  String get tracked => 'Dilacak';

  @override
  String get auth_unlock_msg => 'Autentikasi untuk membuka kunci Tabiyomi';

  @override
  String get app_locked => 'Tabiyomi terkunci';

  @override
  String get authenticating => 'Mengautentikasi...';

  @override
  String get lock => 'Kunci';

  @override
  String get unlock => 'Buka';

  @override
  String get reader_locked_hint =>
      'Layar dikunci. Sentuh lama, lalu ketuk gembok untuk membuka.';

  @override
  String get security => 'Keamanan';

  @override
  String get auth_to_change_security_setting =>
      'Autentikasi untuk mengubah pengaturan keamanan';

  @override
  String get auth_locked_out =>
      'Terlalu banyak percobaan. Tunggu sebentar, atau buka kunci perangkat dengan kode sandinya dulu.';

  @override
  String get auth_failed =>
      'Tidak bisa memverifikasi bahwa ini Anda. Coba lagi.';

  @override
  String get app_lock => 'Kunci Aplikasi';

  @override
  String get app_lock_delay => 'Kunci setelah';

  @override
  String get app_lock_delay_immediately => 'Meninggalkan aplikasi';

  @override
  String app_lock_delay_minutes(int n) {
    return '$n menit tidak aktif';
  }

  @override
  String get app_lock_delay_launch_only => 'Hanya saat aplikasi dibuka';

  @override
  String get secure_screen => 'Layar aman';

  @override
  String get secure_screen_subtitle =>
      'Menyembunyikan aplikasi di pengalih aplikasi.';

  @override
  String get secure_screen_subtitle_android =>
      'Menyembunyikan aplikasi di pengalih aplikasi, tangkapan layar, dan rekaman layar.';

  @override
  String get secure_screen_never => 'Tidak pernah';

  @override
  String get secure_screen_incognito => 'Dalam mode incognito';

  @override
  String get secure_screen_always => 'Selalu';

  @override
  String get background_work => 'Pekerjaan latar belakang';

  @override
  String get background_work_in_progress => 'Sedang berjalan…';

  @override
  String get background_downloading => 'Mengunduh';

  @override
  String get background_updating_library => 'Memperbarui perpustakaan';

  @override
  String get background_restoring => 'Memulihkan cadangan';

  @override
  String get background_syncing => 'Menyinkronkan';

  @override
  String get background_casting => 'Mentransmisikan ke TV';

  @override
  String get background_cancel_downloads => 'Batalkan unduhan';

  @override
  String get background_stop_update => 'Hentikan pembaruan';

  @override
  String get hide_notification_content => 'Sembunyikan isi notifikasi';

  @override
  String get hide_notification_content_subtitle =>
      'Notifikasi menampilkan apa yang sedang dilakukan aplikasi tanpa menyebut nama seri atau bab';

  @override
  String get require_biometric_or_device_credential =>
      'Memerlukan autentikasi biometrik atau kredensial perangkat untuk membuka aplikasi';

  @override
  String get biometric_or_device_credential_not_available =>
      'Autentikasi biometrik tidak tersedia di perangkat ini';

  @override
  String get app_lock_description =>
      'Meminta Anda membuka kunci saat membuka aplikasi, dan saat kembali ke aplikasi setelah jeda yang Anda atur.';

  @override
  String get keep_screen_on => 'Jaga Layar Tetap Menyala';

  @override
  String get webtoon_side_padding => 'Padding Samping Webtoon';

  @override
  String get show_page_gaps => 'Tampilkan Celah Halaman';

  @override
  String get invert_colors => 'Balik Warna';

  @override
  String get grayscale => 'Skala Abu-abu';

  @override
  String get brightness => 'Kecerahan';

  @override
  String get video_filters => 'Filter video';

  @override
  String get video_filter_contrast => 'Kontras';

  @override
  String get video_filter_saturation => 'Saturasi';

  @override
  String get video_filter_gamma => 'Gamma';

  @override
  String get video_filter_hue => 'Rona';

  @override
  String get volume => 'Volume';

  @override
  String get contrast => 'Kontras';

  @override
  String get saturation => 'Saturasi';

  @override
  String get navigation_layout => 'Tata Letak Navigasi';

  @override
  String get nav_layout_default => 'Bawaan';

  @override
  String get nav_layout_l_shaped => 'Bentuk L';

  @override
  String get nav_layout_kindle => 'Kindle';

  @override
  String get nav_layout_edge => 'Tepi';

  @override
  String get nav_layout_right_and_left => 'Kanan dan Kiri';

  @override
  String get nav_layout_disabled => 'Dinonaktifkan';

  @override
  String get color_enhancements => 'Peningkatan Warna';

  @override
  String get total => 'Total';

  @override
  String get mean_per_title => 'Rerata per judul';

  @override
  String get completion_rate => 'Tingkat penyelesaian';

  @override
  String get watching_time => 'Waktu menonton';

  @override
  String get reading_time => 'Waktu membaca';

  @override
  String duration_days(int count) {
    return '$count hr';
  }

  @override
  String duration_hours(int count) {
    return '$count jam';
  }

  @override
  String duration_minutes(int count) {
    return '$count mnt';
  }

  @override
  String minutes_seconds(int minutes, int seconds) {
    return '$minutes mnt $seconds dtk';
  }

  @override
  String get read_percentage => 'Persentase baca';

  @override
  String get watched_percentage => 'Persentase tonton';

  @override
  String get entries => 'Judul';

  @override
  String get android_proxy_server_mihon => 'Server Proxy Android (Mihon)';

  @override
  String get android_proxy_server_mihon_description =>
      'Unduh dan konfigurasikan server proxy yang diperlukan untuk menggunakan ekstensi Mihon';

  @override
  String get mihon_proxy_server => 'Server proxy Mihon';

  @override
  String get extension_server_intro_with_jre =>
      'Unduh bundel server proxy sebelum menggunakan ekstensi Mihon. Bundel tersebut mencakup JRE dan JAR server ekstensi.';

  @override
  String get checking_files => 'Memeriksa file';

  @override
  String get files_installed => 'File terpasang';

  @override
  String get files_missing => 'File hilang';

  @override
  String get update_files => 'Perbarui file';

  @override
  String get up_to_date => 'Sudah terbaru';

  @override
  String get detect_files_in_selected_folder =>
      'Deteksi file di folder yang dipilih';

  @override
  String get preparing_download => 'Menyiapkan unduhan...';

  @override
  String get install_location => 'Lokasi pemasangan';

  @override
  String get jre_executable => 'Executable JRE';

  @override
  String get extension_server_jar => 'JAR server ekstensi';

  @override
  String get installed_version => 'Versi terpasang';

  @override
  String get latest_version => 'Versi terbaru';

  @override
  String get set_proxy_address => 'Atur alamat proxy';

  @override
  String get no_newer_proxy_server_release_available =>
      'Tidak ada versi server proxy baru yang tersedia.';

  @override
  String get could_not_check_proxy_server_updates =>
      'Tidak dapat memeriksa pembaruan server proxy.';

  @override
  String get downloaded_bundle_missing_expected_files =>
      'Bundel yang diunduh tidak berisi file yang diharapkan.';

  @override
  String get extension_server_files_ready => 'File server ekstensi sudah siap.';

  @override
  String get select_extension_server_folder => 'Pilih folder server ekstensi';

  @override
  String get selected_folder_does_not_exist => 'Folder yang dipilih tidak ada.';

  @override
  String get no_extension_server_files_found_in_selected_folder =>
      'Tidak ada file server ekstensi ditemukan di folder yang dipilih.';

  @override
  String get extension_server_files_linked =>
      'File server ekstensi telah ditautkan.';

  @override
  String get extension_server_action_failed =>
      'Tidak berhasil. Periksa koneksi Anda dan pastikan folder bisa ditulisi, lalu coba lagi.';

  @override
  String get proxy_server_ip_hint =>
      'IP Server (mis. 10.0.0.5 atau https://example.com)';

  @override
  String get not_configured => 'Belum dikonfigurasi';

  @override
  String get stop => 'Berhenti';

  @override
  String get webview => 'Tampilan Web';

  @override
  String get website => 'Situs web';

  @override
  String get sort_and_display => 'Urutan dan tampilan';

  @override
  String get groups => 'Grup';

  @override
  String go_to_number(String number) {
    return 'Buka nomor $number';
  }

  @override
  String get go_to_chapter => 'Ke bab';

  @override
  String get go_to_episode => 'Ke episode';

  @override
  String get number_word => 'Nomor';

  @override
  String get go => 'Buka';

  @override
  String get not_installed => 'belum terpasang';

  @override
  String get read_more => 'Selengkapnya';

  @override
  String get read_less => 'Ringkas';

  @override
  String get tts => 'Teks ke Suara';

  @override
  String get tts_speed => 'Kecepatan';

  @override
  String get tts_pitch => 'Nada';

  @override
  String get tts_read_on => 'Lanjut membaca ke bab berikutnya';

  @override
  String get tts_language => 'Bahasa';

  @override
  String get tts_stop => 'Hentikan';

  @override
  String get tts_play => 'Putar';

  @override
  String get tts_pause => 'Jeda';

  @override
  String get tts_previous => 'Kalimat sebelumnya';

  @override
  String get tts_next => 'Kalimat berikutnya';

  @override
  String tts_error(String message) {
    return 'Baca keras gagal: $message';
  }

  @override
  String book_gloss_download(String size) {
    return 'Unduh kamus untuk arti kata ($size)';
  }

  @override
  String get story_so_far => 'Cerita sejauh ini';

  @override
  String get bar_story => 'Cerita';

  @override
  String get story_who => 'Siapa ini?';

  @override
  String story_up_to_chapter(String chapter) {
    return 'Sampai bab $chapter';
  }

  @override
  String story_first_seen(String chapter) {
    return 'pertama muncul di bab $chapter';
  }

  @override
  String get story_up_to_page => 'Sampai halaman ini';

  @override
  String story_last_read(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: 'Terakhir dibaca $weeks minggu lalu',
      one: 'Terakhir dibaca 1 minggu lalu',
    );
    return '$_temp0';
  }

  @override
  String get story_all_places => 'Semua tempat';

  @override
  String get story_ask_more => 'Tanya lagi';

  @override
  String get story_longer => 'Lebih panjang';

  @override
  String get story_nothing => 'Tidak ada teks sebagai dasar sampai halaman ini';

  @override
  String story_sent(String service) {
    return '$service menerima bagian buku sampai halaman ini, judul dan penulisnya, serta pertanyaan Anda.';
  }

  @override
  String get story_sent_free =>
      'Google dapat memakai apa yang dikirim kunci gratis untuk menyempurnakan produknya.';

  @override
  String get tts_dialogue_voice => 'Suara untuk dialog';

  @override
  String get tts_dialogue_voice_info =>
      'Suara lain untuk yang ada di dalam tanda kutip';

  @override
  String get tts_dialogue_voice_off => 'Satu suara membaca semuanya';

  @override
  String tts_paragraph_progress(Object current, Object total) {
    return 'Paragraf $current dari $total';
  }

  @override
  String get tts_default => 'Bawaan';

  @override
  String get tts_azure => 'Suara Azure';

  @override
  String get tts_azure_about =>
      'Suara alami, seperti Ava, Andrew, 晓晓, dan 云希, dengan kunci gratis milik Anda';

  @override
  String get tts_azure_key => 'Kunci Speech';

  @override
  String get tts_azure_region => 'Wilayah';

  @override
  String get tts_azure_check => 'Periksa';

  @override
  String tts_azure_ok(int count) {
    return 'Kunci berfungsi: $count suara tersedia.';
  }

  @override
  String tts_azure_usage(String used) {
    return 'Bulan ini: $used dari 500.000 karakter gratis';
  }

  @override
  String get tts_azure_help =>
      'Buat resource Speech di portal Azure; paket gratis F0-nya mencakup 500.000 karakter per bulan.';

  @override
  String tts_azure_fallback(String message) {
    return 'Suara Azure tidak tersedia, jadi suara sistem yang melanjutkan membaca: $message';
  }

  @override
  String get azure_fail_key =>
      'Azure Speech menolak kunci. Periksa kunci dan wilayahnya.';

  @override
  String get azure_fail_refused =>
      'Azure Speech menolak permintaan: kunci, wilayah, atau karakter gratis bulan ini.';

  @override
  String get azure_fail_limit => 'Kuota atau batas laju Azure Speech tercapai.';

  @override
  String get azure_fail_voice =>
      'Azure Speech tidak menerima permintaan; pastikan suara tersebut ada di wilayah ini.';

  @override
  String get azure_fail_timeout => 'Waktu tunggu Azure Speech habis.';

  @override
  String get azure_fail_network =>
      'Tidak bisa menjangkau Azure Speech. Periksa koneksi dan wilayah.';

  @override
  String azure_fail_other(String reason) {
    return 'Azure Speech gagal: $reason';
  }

  @override
  String get azure_fail_list =>
      'Azure Speech mengirim daftar yang tidak terbaca.';

  @override
  String get azure_fail_no_audio => 'Azure Speech tidak mengirim audio.';

  @override
  String get azure_fail_key_removed => 'Kunci Azure Speech sudah dihapus.';

  @override
  String get tts_fail_refused => 'Sistem tidak menerima teksnya.';

  @override
  String get tts_fail_no_voice =>
      'Tidak ada suara yang terpasang di perangkat ini.';

  @override
  String tts_fail_keep_audio(String reason) {
    return 'Tidak bisa menyimpan audio: $reason';
  }

  @override
  String get tts_fail_read_audio => 'Audio tidak bisa dibaca.';

  @override
  String tts_fail_play_audio(String reason) {
    return 'Tidak bisa memutar audio: $reason';
  }

  @override
  String no_images_in_folder(String path) {
    return 'Tidak ada gambar di folder: $path';
  }

  @override
  String no_images_in_archive(String path) {
    return 'Tidak ada gambar di arsip: $path';
  }

  @override
  String get book_not_a_book => 'Bukan file buku';

  @override
  String get book_no_package => 'Dokumen paket tidak ada';

  @override
  String book_part_unreadable(String part) {
    return '$part tidak dapat dibaca';
  }

  @override
  String image_not_loaded(String name) {
    return 'Gambar tidak dimuat: $name';
  }

  @override
  String get webtoon_disable_zoom_out => 'Tanpa zoom out pada strip panjang';

  @override
  String get webtoon_double_tap_zoom_enabled =>
      'Ketuk ganda untuk zoom Webtoon';

  @override
  String get navigate_to_pan =>
      'Geser halaman yang diperbesar sebelum membalik';

  @override
  String get navigate_to_pan_subtitle =>
      'Membalik halaman lebih dulu menggeser halaman yang diperbesar';

  @override
  String get split_wide_pages => 'Bagi halaman ganda';

  @override
  String get dual_page_invert => 'Balikkan potongan setengah halaman';

  @override
  String get dual_page_rotate_to_fit => 'Putar agar pas';

  @override
  String get dual_page_rotate_to_fit_invert => 'Balikkan arah rotasi';

  @override
  String get double_page_single_first_page => 'Halaman pertama tunggal';

  @override
  String get double_page_single_first_page_subtitle =>
      'Tampilkan halaman pertama sendirian dalam mode halaman ganda';

  @override
  String get double_page_auto => 'Halaman ganda otomatis';

  @override
  String get double_page_auto_subtitle =>
      'Beralih ke mode halaman ganda secara otomatis saat lanskap';

  @override
  String get landscape_zoom => 'Zoom lanskap otomatis';

  @override
  String get zoom_start_position => 'Posisi awal zoom';

  @override
  String get zoom_start_left => 'Kiri';

  @override
  String get zoom_start_right => 'Kanan';

  @override
  String get zoom_start_center => 'Tengah';

  @override
  String get tapping_inversion => 'Inversi pengetukan';

  @override
  String get tapping_inversion_none => 'Tidak ada';

  @override
  String get tapping_inversion_horizontal => 'Horizontal';

  @override
  String get tapping_inversion_vertical => 'Vertikal';

  @override
  String get tapping_inversion_both => 'Keduanya';

  @override
  String get flash_on_page_change => 'Flash saat ganti halaman';

  @override
  String get flash_on_page_change_subtitle => 'Pembantu anti-retensi AMOLED';

  @override
  String get flash_color => 'Warna flash';

  @override
  String get flash_color_black => 'Hitam';

  @override
  String get flash_color_white => 'Putih';

  @override
  String get flash_color_white_black => 'Putih & Hitam';

  @override
  String get show_navigation_overlay_on_start =>
      'Tampilkan panduan navigasi saat mulai';

  @override
  String get reader_hide_threshold =>
      'Jarak gulir untuk menyembunyikan kontrol';

  @override
  String get reader_hide_threshold_highest => 'Terpendek (5 px)';

  @override
  String get reader_hide_threshold_high => 'Pendek (13 px)';

  @override
  String get reader_hide_threshold_low => 'Panjang (31 px)';

  @override
  String get reader_hide_threshold_lowest => 'Terpanjang (47 px)';

  @override
  String get error_no_pages_available =>
      'Kesalahan: tidak ada halaman tersedia';

  @override
  String get app_ui_scale => 'Ukuran teks';

  @override
  String get app_ui_scale_subtitle =>
      'Memperbesar atau memperkecil teks, tombol, dan ikon';

  @override
  String get allow_concurrent_downloads => 'Izinkan pengunduhan bersamaan';

  @override
  String get allow_concurrent_downloads_subtitle =>
      'Mengunduh dari beberapa sumber sekaligus. Tiap sumber tetap satu bab dalam satu waktu.';

  @override
  String get download_delay => 'Penundaan pengunduhan';

  @override
  String get download_delay_subtitle =>
      'Mati. Tambahkan penundaan dengan jitter acak antar bab agar lebih lembut di sumber.';

  @override
  String get save_search => 'Simpan pencarian';

  @override
  String get saved_searches => 'Pencarian tersimpan';

  @override
  String get enter_search_to_save_first =>
      'Masukkan pencarian untuk disimpan terlebih dahulu';

  @override
  String get no_saved_searches =>
      'Belum ada pencarian tersimpan untuk sumber ini.\nJalankan pencarian, lalu pilih \"Simpan pencarian\".';

  @override
  String get source => 'Sumber';

  @override
  String get something_went_wrong => 'Terjadi kesalahan';

  @override
  String get failed_offline => 'Tidak ada koneksi internet';

  @override
  String get failed_offline_advice =>
      'Ini akan dimuat sendiri begitu Anda terhubung lagi.';

  @override
  String failed_not_answering(String name) {
    return '$name tidak menjawab';
  }

  @override
  String get failed_not_answering_advice =>
      'Mungkin sedang gangguan sebentar. Tidak ada masalah di perangkat ini.';

  @override
  String get startup_failed => 'Tabiyomi gagal menyelesaikan peluncuran';

  @override
  String sources_with_no_results(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sumber tanpa hasil',
      one: '1 sumber tanpa hasil',
    );
    return '$_temp0';
  }

  @override
  String sources_not_loaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sumber tidak dimuat',
    );
    return '$_temp0';
  }

  @override
  String sources_answered(int done, int total) {
    return '$done dari $total sudah menjawab';
  }

  @override
  String get no_titles_match => 'Tidak ada judul yang cocok';

  @override
  String get search_by_hand => 'Cari sendiri';

  @override
  String get change_try_another_name => 'Coba nama lain';

  @override
  String change_other_titles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sumber menemukan judul lain',
      one: '1 sumber menemukan judul lain',
    );
    return '$_temp0';
  }

  @override
  String change_searching(String name, int count) {
    return '$name dan $count lagi masih mencari';
  }

  @override
  String change_searching_one(String name) {
    return '$name masih mencari';
  }

  @override
  String change_newest(String date) {
    return 'terbaru $date';
  }

  @override
  String change_and(String list, String last) {
    return '$list dan $last';
  }

  @override
  String change_only(String ranges) {
    return 'Hanya $ranges';
  }

  @override
  String change_lacks_episode(String number) {
    return 'Tidak ada episode $number';
  }

  @override
  String change_lacks_chapter(String number) {
    return 'Tidak ada bab $number';
  }

  @override
  String change_has_episode(String number) {
    return 'Ada episode $number Anda';
  }

  @override
  String change_has_chapter(String number) {
    return 'Ada bab $number Anda';
  }

  @override
  String change_at_episode(String number) {
    return 'Anda di episode $number';
  }

  @override
  String change_at_chapter(String number) {
    return 'Anda di bab $number';
  }

  @override
  String get import_mode_title => 'Bagaimana data diimpor?';

  @override
  String get import_mode_message =>
      'Pilih untuk menggabungkan cadangan ini dengan perpustakaan saat ini atau mengganti seluruhnya.';

  @override
  String get import_mode_keep_existing => 'Gabungkan';

  @override
  String get import_mode_keep_existing_subtitle =>
      'Menambahkan seri baru dan memperbarui yang cocok. Tidak ada yang dihapus dari perpustakaan saat ini, dan pengaturan serta ekstensi Anda tetap.';

  @override
  String get import_mode_replace => 'Ganti';

  @override
  String get import_mode_replace_subtitle =>
      'Menghapus seluruh perpustakaan saat ini dan menggantinya dengan cadangan ini';

  @override
  String get replace_summary_title => 'Siap mengganti perpustakaan';

  @override
  String replace_summary_message(Object currentCount, Object backupCount) {
    return 'Ini menghapus seluruh perpustakaan Anda saat ini ($currentCount seri) dan menggantinya dengan $backupCount seri dari cadangan ini. Hanya bisa dibatalkan dengan mengembalikan perubahan ini.';
  }

  @override
  String get replace_summary_confirm => 'Ganti';

  @override
  String replace_result_message(Object count) {
    return 'Perpustakaan diganti dengan $count seri dari cadangan.';
  }

  @override
  String get category_conflict_title => 'Kategori yang sudah ada ditemukan';

  @override
  String get category_conflict_message =>
      'Cadangan berisi kategori yang sudah Anda miliki. Yang dicentang menerima judul dari cadangan; judul dari kategori lain masuk tanpa kategori.';

  @override
  String get source_conflict_title => 'Sumber tidak ditemukan';

  @override
  String get source_conflict_message =>
      'Sumber cadangan ini tidak cocok dengan ekstensi yang terpasang. Pertahankan nama aslinya (diimpor tanpa sumber yang berfungsi), atau migrasikan ke ekstensi terpasang agar seri ini bisa diperbarui.';

  @override
  String get source_conflict_keep => 'Pertahankan nama asli';

  @override
  String get import_summary_title => 'Siap mengimpor';

  @override
  String import_summary_message(
    Object newSeries,
    Object updatedSeries,
    num newChapters,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      newChapters,
      locale: localeName,
      other: '$newChapters bab baru',
      one: '1 bab baru',
    );
    return '$newSeries seri baru, $updatedSeries seri yang ada akan diperbarui, dan $_temp0 akan ditambahkan. Tidak ada isi perpustakaan Anda yang dihapus.';
  }

  @override
  String get import_summary_confirm => 'Impor';

  @override
  String restore_preview_kinds(Object manga, Object anime, num novels) {
    String _temp0 = intl.Intl.pluralLogic(
      novels,
      locale: localeName,
      other: '$novels novel',
      one: '1 novel',
    );
    return 'Dalam cadangan ini: $manga manga, $anime anime, $_temp0.';
  }

  @override
  String restore_preview_local_books(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count buku lokal',
      one: '1 buku lokal',
    );
    return '$_temp0.';
  }

  @override
  String restore_preview_local_folders(num count, Object folders) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count buku lokal',
      one: '1 buku lokal',
    );
    return '$_temp0; folder yang belum diatur di sini: $folders.';
  }

  @override
  String import_result_message(
    Object newSeries,
    Object updatedSeries,
    num newChapters,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      newChapters,
      locale: localeName,
      other: '$newChapters bab baru',
      one: '1 bab baru',
    );
    return 'Mengimpor $newSeries seri baru, memperbarui $updatedSeries yang ada, menambahkan $_temp0.';
  }

  @override
  String get roll_back => 'Kembalikan';

  @override
  String get roll_back_confirm_message =>
      'Mengembalikan perpustakaan ke snapshot tepat sebelum perubahan ini, membatalkan semua yang baru dilakukan.';

  @override
  String get restore_without_safety_copy_title => 'Tidak ada salinan pengaman';

  @override
  String restore_without_safety_copy_message(String reason) {
    return 'Perpustakaan Anda saat ini tidak bisa disimpan ($reason), jadi pemulihan ini tidak bisa dibatalkan. Tetap pulihkan?';
  }

  @override
  String get restore_without_safety_copy_confirm => 'Tetap pulihkan';

  @override
  String get roll_back_done => 'Berhasil dikembalikan ke snapshot sebelumnya.';

  @override
  String get roll_back_undo_description => 'Sebelum dikembalikan';

  @override
  String get restoring_backup => 'Memulihkan perpustakaan…';

  @override
  String get roll_back_last_change => 'Kembalikan perubahan terakhir';

  @override
  String roll_back_last_change_subtitle(Object date, Object description) {
    return 'Snapshot: $date — $description';
  }

  @override
  String roll_back_available_count(Object count) {
    return '$count perubahan terbaru tersedia untuk dikembalikan';
  }

  @override
  String get delete_source_title => 'Hapus sumber beserta judulnya';

  @override
  String get delete_source_subtitle =>
      'Pilih sumber dan hapus semua judulnya dari perpustakaan, beserta bab, unduhan, riwayat, dan pelacakannya';

  @override
  String get delete_source_pick_title => 'Pilih sumber yang akan dihapus';

  @override
  String get delete_source_empty => 'Tidak ada sumber di perpustakaan Anda.';

  @override
  String delete_source_confirm_title(Object sourceName) {
    return 'Hapus $sourceName?';
  }

  @override
  String delete_source_confirm_message(
    Object mangaCount,
    num chapterCount,
    num historyCount,
    num updateCount,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      chapterCount,
      locale: localeName,
      other: '$chapterCount bab',
      one: '1 bab',
    );
    String _temp1 = intl.Intl.pluralLogic(
      historyCount,
      locale: localeName,
      other: '$historyCount entri riwayat',
      one: '1 entri riwayat',
    );
    String _temp2 = intl.Intl.pluralLogic(
      updateCount,
      locale: localeName,
      other: '$updateCount entri pembaruan',
      one: '1 entri pembaruan',
    );
    return 'Ini menghapus permanen $mangaCount judul, $_temp0, $_temp1, dan $_temp2. Tautan pelacakan dipertahankan. Hanya bisa dibatalkan dengan mengembalikan perubahan ini.';
  }

  @override
  String delete_source_confirm_message_episodes(
    Object mangaCount,
    num chapterCount,
    num historyCount,
    num updateCount,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      chapterCount,
      locale: localeName,
      other: '$chapterCount episode',
      one: '1 episode',
    );
    String _temp1 = intl.Intl.pluralLogic(
      historyCount,
      locale: localeName,
      other: '$historyCount entri riwayat',
      one: '1 entri riwayat',
    );
    String _temp2 = intl.Intl.pluralLogic(
      updateCount,
      locale: localeName,
      other: '$updateCount entri pembaruan',
      one: '1 entri pembaruan',
    );
    return 'Ini menghapus permanen $mangaCount judul, $_temp0, $_temp1, dan $_temp2. Tautan pelacakan dipertahankan. Hanya bisa dibatalkan dengan mengembalikan perubahan ini.';
  }

  @override
  String get delete_source_also_remove_extension =>
      'Hapus juga ekstensi yang terpasang';

  @override
  String get delete_source_keep_history => 'Pertahankan riwayat membaca';

  @override
  String get delete_source_keep_downloads => 'Pertahankan riwayat unduhan';

  @override
  String get delete_source_button => 'Hapus';

  @override
  String delete_source_result_message(Object mangaCount, Object sourceName) {
    return 'Menghapus $mangaCount judul dari $sourceName.';
  }

  @override
  String delete_source_failed(String reason) {
    return 'Tidak bisa menghapus sumber: $reason';
  }

  @override
  String get merge_manga_title => 'Gabungkan judul duplikat';

  @override
  String get merge_manga_subtitle =>
      'Mencari judul bernama sama di satu sumber, misalnya setelah menggabungkan dua sumber, dan melebur semuanya menjadi satu';

  @override
  String get merge_manga_none_found =>
      'Tidak ditemukan judul yang kemungkinan duplikat.';

  @override
  String get merge_manga_pick_title => 'Judul yang mungkin duplikat';

  @override
  String get merge_manga_choose_primary_title =>
      'Gabungkan ke entri yang mana?';

  @override
  String get merge_manga_choose_primary_message =>
      'Yang lain dilebur ke dalam yang Anda pilih.';

  @override
  String get merge_manga_button => 'Gabungkan';

  @override
  String merge_manga_result_message(num count, Object mangaName) {
    return 'Menggabungkan $count judul duplikat ke $mangaName.';
  }

  @override
  String merge_manga_failed(String reason) {
    return 'Tidak bisa menggabungkan judul: $reason';
  }

  @override
  String get merge_preview_title => 'Konfirmasi penggabungan';

  @override
  String merge_manga_preview_message(
    Object totalChapters,
    Object duplicateChapters,
    Object keptChapters,
    Object duplicateTracks,
  ) {
    return '$totalChapters bab ditemukan di entri lain. $duplicateChapters duplikat dan akan dibuang (salinan yang punya progres membaca dipertahankan); $keptChapters akan ditambahkan. $duplicateTracks tautan pelacakan duplikat juga akan dibuang.';
  }

  @override
  String merge_manga_preview_message_episodes(
    Object totalChapters,
    Object duplicateChapters,
    Object keptChapters,
    Object duplicateTracks,
  ) {
    return '$totalChapters episode ditemukan di entri lain. $duplicateChapters duplikat dan akan dibuang (salinan yang punya progres menonton dipertahankan); $keptChapters akan ditambahkan. $duplicateTracks tautan pelacakan duplikat juga akan dibuang.';
  }

  @override
  String get memory_overlay => 'Tampilkan penggunaan memori';

  @override
  String get memory_overlay_subtitle =>
      'Tampilan langsung memori yang digunakan aplikasi. Untuk mengukur langsung pada perangkat: pantau saat menggulir perpustakaan atau membaca bab.';

  @override
  String get error_reports => 'Laporan kesalahan';

  @override
  String get error_reports_subtitle =>
      'Kesalahan yang ditangkap aplikasi dan cara melaporkannya';

  @override
  String get error_reports_empty => 'Tidak ada masalah';

  @override
  String get error_reports_empty_hint =>
      'Kesalahan yang ditangkap aplikasi disimpan di sini agar bisa Anda laporkan.';

  @override
  String get error_reports_likely_cause => 'Kemungkinan penyebab';

  @override
  String get error_cause_browser_check =>
      'Sumber berada di balik Cloudflare dan pemeriksaan tidak lolos. Membuka sumber sekali di peramban bawaan biasanya mengatasinya.';

  @override
  String get error_cause_network =>
      'Aplikasi tidak bisa menjangkau jaringan, atau sumber tidak dapat dijangkau.';

  @override
  String get error_cause_timeout => 'Sebuah permintaan terlalu lama dijawab.';

  @override
  String get error_cause_certificate =>
      'Koneksi aman ke sumber tidak dapat dibuat.';

  @override
  String get error_cause_nested_write =>
      'Penulisan ke basis data berjalan di dalam penulisan lain. Ini bug aplikasi, bukan karena tindakan Anda.';

  @override
  String get error_cause_database => 'Basis data menolak sebuah operasi.';

  @override
  String get error_cause_file =>
      'File tidak dapat dibaca atau ditulis, sering kali karena izin penyimpanan.';

  @override
  String get error_cause_image =>
      'Gambar tidak dapat dimuat. Sumber mungkin memerlukan header yang tidak dikirim ekstensi, atau tautannya sudah kedaluwarsa.';

  @override
  String get error_cause_unsupported =>
      'Sesuatu yang diminta aplikasi belum diterapkan di platform ini.';

  @override
  String get error_cause_assumption =>
      'Aplikasi mengira sesuatu ada, ternyata tidak ada. Ini bug aplikasi.';

  @override
  String get error_reports_report => 'Laporkan di GitHub';

  @override
  String get error_reports_copy => 'Salin';

  @override
  String get error_reports_copied => 'Disalin ke papan klip';

  @override
  String get clear => 'Bersihkan';

  @override
  String get error_reports_extension_failure =>
      'Ini berasal dari ekstensi, bukan dari Tabiyomi. Ekstensi ditulis dan dikelola oleh pengelola repositori tempat Anda memasang sumber ini, jadi perbaikan harus dilakukan di sana. Nama sumber dan apa yang Anda buka adalah informasi yang berguna untuk diberikan.';

  @override
  String get error_reports_already_reported => 'Sudah dilaporkan';

  @override
  String get error_reports_expected_failure =>
      'Hal ini biasanya disebabkan oleh sumber atau jaringan dan bukan aplikasi: tautan kedaluwarsa, server mati, atau koneksi terputus. Hanya perlu dilaporkan jika terus terjadi pada sumber yang berfungsi di tempat lain.';

  @override
  String get share_unavailable_copied =>
      'Berbagi tidak tersedia, disalin ke papan klip.';

  @override
  String get onboarding_title => 'Selamat datang di Tabiyomi';

  @override
  String get onboarding_language_title => 'Pilih bahasa Anda';

  @override
  String get onboarding_language_body =>
      'Tabiyomi ditampilkan dalam bahasa ini. Anda bisa mengubahnya nanti di Tampilan.';

  @override
  String get onboarding_libraries_body =>
      'Pilih yang Anda baca dan tonton. Sisanya disembunyikan, dan bisa diubah nanti di Tampilan.';

  @override
  String get onboarding_next => 'Berikutnya';

  @override
  String get onboarding_restore => 'Pulihkan cadangan';

  @override
  String get onboarding_pair => 'Pasangkan dengan perangkat lain';

  @override
  String get onboarding_coming_from =>
      'Sudah memakai Tabiyomi, Mangayomi, atau Mihon?';

  @override
  String get onboarding_open_files => 'Buka file';

  @override
  String get onboarding_local_folder => 'Tambah folder';

  @override
  String onboarding_local_existing(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count folder sudah diatur',
      one: '1 folder sudah diatur',
    );
    return '$_temp0';
  }

  @override
  String get onboarding_local_any_type =>
      'Manga, anime, dan novel semuanya didukung. Tiap judul masuk ke perpustakaan yang sesuai berdasarkan isinya.';

  @override
  String get onboarding_local_scanning => 'Memindai folder';

  @override
  String onboarding_local_found(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count judul ditemukan',
      one: '1 judul ditemukan',
    );
    return '$_temp0';
  }

  @override
  String get onboarding_local_remove => 'Hapus folder';

  @override
  String get onboarding_local_in_downloads =>
      'Ini folder unduhan aplikasi. Menambahkannya membuat salinan lokal kedua dari perpustakaan yang sudah dikelola aplikasi.';

  @override
  String get onboarding_local_empty =>
      'Tidak ada yang ditemukan. Pilih folder yang berisi folder-folder manga Anda, bukan satu manga.';

  @override
  String get onboarding_repo_failed =>
      'Tidak bisa membaca repositori itu. Periksa alamat dan koneksi Anda.';

  @override
  String get onboarding_repo_title => 'Tambah sumber';

  @override
  String get onboarding_body =>
      'Tabiyomi tidak memiliki sumber sendiri. Tambahkan repositori lewat alamatnya, atau buka file yang Anda miliki.';

  @override
  String get onboarding_add => 'Tambah repositori';

  @override
  String get onboarding_skip => 'Lewati untuk sekarang';

  @override
  String get onboarding_continue => 'Lanjutkan';

  @override
  String get onboarding_later =>
      'Anda bisa menambahkannya nanti di Pengaturan, di bagian Sumber.';

  @override
  String get onboarding_replay => 'Tampilkan layar selamat datang';

  @override
  String get onboarding_replay_subtitle => 'Buka kembali layar pengaturan awal';

  @override
  String global_search_no_sources(String itemType) {
    return 'Tidak ada sumber $itemType yang terpasang.';
  }

  @override
  String get global_search_no_sources_hint =>
      'Tambahkan repositori di bagian Jelajahi, lalu pasang ekstensi untuk sumber tersebut.';

  @override
  String global_search_only_pinned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sumber',
    );
    return 'Anda memiliki $_temp0 untuk ini, namun hanya sumber yang disematkan yang dicari.';
  }

  @override
  String get global_search_only_pinned_hint =>
      'Sematkan salah satu, atau matikan \"Hanya Sertakan Sumber yang Disematkan\" di Pengaturan > Sumber.';

  @override
  String get global_search_all_nsfw =>
      'Semua sumber yang Anda miliki untuk ini ditandai NSFW dan disembunyikan.';

  @override
  String get global_search_all_nsfw_hint =>
      'Aktifkan sumber NSFW di Pengaturan > Sumber untuk mencarinya.';

  @override
  String get related_titles => 'Terkait';

  @override
  String get related_none =>
      'Tidak ada judul terkait yang ditemukan untuk karya ini.';

  @override
  String get related_in_order => 'Sesuai urutan';

  @override
  String get related_same_story => 'Cerita yang sama';

  @override
  String get related_if_you_like => 'Jika Anda suka ini';

  @override
  String get related_you_are_here => 'Anda di sini';

  @override
  String get related_in_your_library => 'di perpustakaan Anda';

  @override
  String get related_seen => 'sudah ditonton';

  @override
  String get related_read => 'sudah dibaca';

  @override
  String related_n_seen(int count) {
    return '$count ditonton';
  }

  @override
  String related_n_read(int count) {
    return '$count dibaca';
  }

  @override
  String get relation_sequel => 'Sekuel';

  @override
  String get relation_prequel => 'Prequel';

  @override
  String get relation_parent => 'Cerita utama';

  @override
  String get relation_side_story => 'Cerita sampingan';

  @override
  String get relation_spin_off => 'Spin-off';

  @override
  String get relation_alternative => 'Versi alternatif';

  @override
  String get auto_library_update => 'Pembaruan perpustakaan otomatis';

  @override
  String get auto_library_update_never => 'Jangan pernah';

  @override
  String get auto_library_update_12_hours => 'Setiap 12 jam';

  @override
  String get auto_library_update_daily => 'Harian';

  @override
  String get auto_library_update_2_days => 'Setiap 2 hari';

  @override
  String get auto_library_update_weekly => 'Mingguan';

  @override
  String get auto_library_update_wifi_only => 'Hanya lewat Wi-Fi';

  @override
  String get auto_library_update_wifi_only_subtitle =>
      'Pembaruan otomatis dan pemeriksaan latar belakang menunggu Wi-Fi';

  @override
  String get library_update_restrictions => 'Lewati saat memperbarui';

  @override
  String get library_update_skip_ended =>
      'Sudah tamat, dengan semua episode atau bab ada di sini';

  @override
  String get library_update_skip_unread => 'Seri dengan bab belum dibaca';

  @override
  String get library_update_skip_not_started => 'Seri yang belum dimulai';

  @override
  String get library_update_restrictions_subtitle =>
      'Berlaku untuk setiap pembaruan perpustakaan. Kategori yang diatur untuk dilewati saat pembaruan juga dikecualikan ketika seluruh perpustakaan diperbarui. Judul yang sudah tamat tetap diperiksa sebulan sekali.';

  @override
  String get library_update_restrictions_none => 'Tidak ada';

  @override
  String get padding => 'Padding';

  @override
  String get page_mode => 'Mode halaman';

  @override
  String get single_page => 'Halaman tunggal';

  @override
  String get double_page => 'Halaman ganda';

  @override
  String get speed => 'Kecepatan';

  @override
  String get speed_slider => 'Penggeser kecepatan';

  @override
  String get speed_step => 'Langkah';

  @override
  String get speed_slowest => 'Paling lambat';

  @override
  String get speed_fastest => 'Paling cepat';

  @override
  String get player_sleep => 'Tidur';

  @override
  String sound_chapter_of(int current, int total) {
    return 'bab $current dari $total';
  }

  @override
  String audio_left_of_total(String left, String total) {
    return 'Sisa $left dari $total';
  }

  @override
  String get sound_text_add => 'Tambahkan teksnya';

  @override
  String get sound_text_none => 'Belum ada teks';

  @override
  String get sound_text_none_hint =>
      'Berkas subtitle bernama sama di samping audio akan dipakai dengan sendirinya.';

  @override
  String get sound_text_back => 'Kembali ke suara';

  @override
  String get sound_text_bad => 'Tidak ada teks di berkas itu';

  @override
  String get sound_text_show => 'Tampilkan teks';

  @override
  String get sound_text_cover => 'Tampilkan sampul';

  @override
  String get sound_text_replace => 'Ganti teksnya';

  @override
  String get sound_text_remove => 'Hapus teksnya';

  @override
  String get sound_from_files => 'Dari File';

  @override
  String get sound_listen_elsewhere =>
      'iPhone atau Mac dengan versi 26 atau lebih baru dapat mendengarkan dengan EPUB atau TXT buku ini.';

  @override
  String get sound_listen_download => 'Unduh dulu audionya untuk didengarkan';

  @override
  String get sound_listening_this => 'Mendengarkan bab ini';

  @override
  String sound_listening(int percent) {
    return 'Mendengarkan · $percent%';
  }

  @override
  String sound_listen_model(int percent) {
    return 'Menyiapkan bahasa · $percent%';
  }

  @override
  String sound_listened(int percent) {
    return '$percent% didengarkan';
  }

  @override
  String get sound_listen_go_on => 'Lanjutkan mendengarkan';

  @override
  String get sound_listen_stop => 'Berhenti mendengarkan';

  @override
  String get sound_listen_no_match =>
      'Kata-kata buku tidak ditemukan dalam audio ini';

  @override
  String get sound_listen_system => 'Perangkat ini tidak dapat mendengarkan';

  @override
  String get sound_listen_language =>
      'Perangkat ini tidak dapat mendengarkan dalam bahasa buku';

  @override
  String get sound_listen_model_failed => 'Bahasa tidak dapat diambil';

  @override
  String get sound_listen_sound => 'Suara berkas ini tidak dapat dibaca';

  @override
  String get sound_listen_book_bad => 'Buku itu tidak dapat dibaca';

  @override
  String get sound_listen_no_books =>
      'Tidak ada buku EPUB atau TXT di pustaka atau folder lokal';

  @override
  String get background_listening => 'Mendengarkan buku';

  @override
  String get sound_position => 'Posisi';

  @override
  String sound_left_in_book(String time) {
    return 'Sisa $time di buku ini';
  }

  @override
  String sound_left_in_file(String time) {
    return 'Sisa $time di file ini';
  }

  @override
  String get more_settings => 'Pengaturan lainnya';

  @override
  String get player_skip => 'Lewati';

  @override
  String get player_full => 'Layar penuh';

  @override
  String get theme_dark => 'Gelap';

  @override
  String get theme_light => 'Terang';

  @override
  String get theme_black => 'Hitam';

  @override
  String get theme_sepia => 'Sepia';

  @override
  String get decrease => 'Kurangi';

  @override
  String get increase => 'Tambah';

  @override
  String get chapter_swipe_actions => 'Aksi usap bab';

  @override
  String get chapter_swipe_start => 'Usap ke kanan';

  @override
  String get chapter_swipe_end => 'Usap ke kiri';

  @override
  String get chapter_swipe_toggle_bookmark => 'Alihkan penanda';

  @override
  String get chapter_swipe_toggle_read => 'Alihkan status baca';

  @override
  String get chapter_swipe_download => 'Unduh';

  @override
  String get chapter_swipe_disabled => 'Dinonaktifkan';

  @override
  String get update_errors => 'Galat pembaruan';

  @override
  String get no_update_errors => 'Tidak ada galat pembaruan';

  @override
  String get clear_all => 'Hapus semua';

  @override
  String get dismiss => 'Tutup';

  @override
  String get previous_episode => 'Episode sebelumnya';

  @override
  String get clear_logs => 'Hapus log';

  @override
  String get bold => 'Tebal';

  @override
  String get italic => 'Miring';

  @override
  String get color_yellow => 'Kuning';

  @override
  String get color_cyan => 'Sian';

  @override
  String get color_green => 'Hijau';

  @override
  String get color_orange => 'Oranye';

  @override
  String get continue_watching => 'Lanjutkan menonton';

  @override
  String get search_your_anime => 'Cari anime Anda';

  @override
  String get category => 'Kategori';

  @override
  String get hidden_categories => 'Kategori tersembunyi';

  @override
  String get new_category => 'Kategori baru';

  @override
  String get local => 'Lokal';

  @override
  String get tv_home_rows => 'Baris';

  @override
  String get genre_rows => 'Baris genre';

  @override
  String get share_backup_file => 'Bagikan cadangan Tabiyomi';

  @override
  String get close => 'Tutup';

  @override
  String get cloudflare_bypass_proxy => 'Proksi pelewat Cloudflare';

  @override
  String get custom_doh_url => 'URL DoH khusus';

  @override
  String get custom_doh_url_helper =>
      'Alamat https server DNS-over-HTTPS, misalnya https://example.com/dns-query';

  @override
  String get anime_only_tv_layout => 'Tata letak TV khusus anime';

  @override
  String get anime_only_beta => 'Hanya anime (beta)';

  @override
  String get tv_home_beta => 'Beranda TV (beta)';

  @override
  String get tv_player_beta => 'Pemutar TV (beta)';

  @override
  String get mark_as_read => 'Tandai sudah dibaca';

  @override
  String get mark_as_unread => 'Tandai belum dibaca';

  @override
  String get mark_as_seen => 'Tandai sudah ditonton';

  @override
  String get mark_as_unseen => 'Tandai belum ditonton';

  @override
  String get mark_previous_as_seen => 'Tandai sebelumnya sudah ditonton';

  @override
  String get mark_all_as_seen => 'Tandai semua sudah ditonton';

  @override
  String get marked_as_unread => 'Ditandai belum dibaca';

  @override
  String get marked_as_seen => 'Ditandai sudah ditonton';

  @override
  String get marked_as_unseen => 'Ditandai belum ditonton';

  @override
  String titles_marked_seen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count judul ditandai sudah ditonton',
      one: '1 judul ditandai sudah ditonton',
    );
    return '$_temp0';
  }

  @override
  String titles_marked_unseen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count judul ditandai belum ditonton',
      one: '1 judul ditandai belum ditonton',
    );
    return '$_temp0';
  }

  @override
  String get bookmark => 'Penanda';

  @override
  String get remove_bookmark => 'Hapus penanda';

  @override
  String get previous_chapter => 'Bab sebelumnya';

  @override
  String get pin => 'Sematkan';

  @override
  String get unpin => 'Lepas sematan';

  @override
  String get go_forward => 'Maju';

  @override
  String get invert_selection => 'Balik pilihan';

  @override
  String get select_between => 'Pilih di antara';

  @override
  String get show_password => 'Tampilkan kata sandi';

  @override
  String get hide_password => 'Sembunyikan kata sandi';

  @override
  String get always_on_top => 'Selalu di atas';

  @override
  String get mute => 'Bisukan';

  @override
  String get unmute => 'Bunyikan';

  @override
  String get exit_fullscreen => 'Keluar dari layar penuh';

  @override
  String get play => 'Putar';

  @override
  String get pause => 'Jeda';

  @override
  String get switch_tracker => 'Ganti pelacak';

  @override
  String get rename => 'Ganti nama';

  @override
  String get show_category => 'Tampilkan kategori';

  @override
  String get hide_category => 'Sembunyikan kategori';

  @override
  String get skip_updates => 'Lewati saat memperbarui perpustakaan';

  @override
  String get show_repository => 'Tampilkan repositori';

  @override
  String get hide_repository => 'Sembunyikan repositori';

  @override
  String get repository_not_answering => 'tidak menjawab';

  @override
  String get repositories_note =>
      'Satu alamat sudah cukup: semua yang dimilikinya untuk manga, anime, dan novel muncul di Jelajahi';

  @override
  String n_updates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pembaruan',
    );
    return '$_temp0';
  }

  @override
  String get show => 'Tampilkan';

  @override
  String get set_as_default => 'Jadikan bawaan';

  @override
  String get change_display_mode => 'Ubah mode tampilan';

  @override
  String get activity => 'Aktivitas';

  @override
  String get continue_reading => 'Lanjutkan';

  @override
  String get show_continue_shelf => 'Tampilkan baris Lanjutkan';

  @override
  String get show_active_filters => 'Tampilkan filter aktif';

  @override
  String get excluded => 'Dikecualikan';

  @override
  String get remove_filter => 'Hapus filter';

  @override
  String get current_chapter => 'Bab saat ini';

  @override
  String get current_episode => 'Episode saat ini';

  @override
  String get series => 'Seri';

  @override
  String get chapters_read => 'Bab dibaca';

  @override
  String get read_or_seen => 'Dibaca atau ditonton';

  @override
  String get time_spent => 'Waktu yang dihabiskan';

  @override
  String get search_settings => 'Cari pengaturan';

  @override
  String get settings_changed_lately => 'Baru diubah';

  @override
  String reading_mode_for(String name) {
    return 'Mode baca untuk $name';
  }

  @override
  String get use_default => 'Gunakan bawaan';

  @override
  String default_manga_is(String name) {
    return 'Default untuk manga: $name';
  }

  @override
  String default_strip_is(String name) {
    return 'Default untuk strip panjang: $name';
  }

  @override
  String get set_default_manga => 'Jadikan default untuk manga';

  @override
  String get set_default_strip => 'Jadikan default untuk strip panjang';

  @override
  String get is_default_manga => 'Ini default untuk manga';

  @override
  String get is_default_strip => 'Ini default untuk strip panjang';

  @override
  String get reading_mode_manga => 'Mode baca manga';

  @override
  String get reading_mode_strips => 'Mode baca strip panjang';

  @override
  String get reading_mode_strips_info =>
      'Untuk webtoon, manhwa, dan lainnya yang halamannya sangat tinggi';

  @override
  String get page_options => 'Opsi halaman';

  @override
  String get page_layout => 'Tata letak halaman dan zoom';

  @override
  String get all_reader_settings => 'Semua pengaturan pembaca';

  @override
  String get undo => 'Urungkan';

  @override
  String history_lines_removed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dihapus dari riwayat',
      one: 'Dihapus dari riwayat',
    );
    return '$_temp0';
  }

  @override
  String get view => 'Lihat';

  @override
  String get page_color_white => 'Putih';

  @override
  String get page_color_black => 'Hitam';

  @override
  String get page_color_night => 'Malam';

  @override
  String get page_color_sepia => 'Sepia';

  @override
  String get page_color_coffee => 'Kopi';

  @override
  String get page_color_silver => 'Perak';

  @override
  String get page_color_graphite => 'Grafit';

  @override
  String get page_color_mist => 'Kabut';

  @override
  String get page_color_paper => 'Kertas';

  @override
  String get page_color_sky => 'Langit';

  @override
  String get page_color_mint => 'Mint';

  @override
  String get page_color_honey => 'Madu';

  @override
  String next_episode_in(int seconds) {
    return 'Episode berikutnya dalam $seconds dtk';
  }

  @override
  String get stay_on_this_episode => 'Tetap di episode ini';

  @override
  String get got_it => 'Mengerti';

  @override
  String get gesture_brightness =>
      'Geser naik atau turun di kiri untuk kecerahan';

  @override
  String get gesture_volume => 'Geser naik atau turun di kanan untuk volume';

  @override
  String get gesture_double_tap_skip =>
      'Ketuk dua kali satu sisi untuk mundur atau maju';

  @override
  String get gesture_drag_seek => 'Seret ke samping untuk menjelajahi video';

  @override
  String get gesture_long_press_speed => 'Tekan lama untuk mempercepat';

  @override
  String get tap_to_continue => 'Ketuk di mana saja untuk lanjut';

  @override
  String get empty_library_hint =>
      'Cari judul di Jelajahi dan tambahkan ke perpustakaan.';

  @override
  String get resume_all_downloads => 'Lanjutkan semua unduhan';

  @override
  String get download_failed => 'Gagal';

  @override
  String get download_subtitles_missing => 'Subtitle belum terunduh';

  @override
  String get download_danmaku_missing => 'Danmaku belum terunduh';

  @override
  String get download_extras_missing => 'Subtitle dan danmaku belum terunduh';

  @override
  String get download_all => 'Unduh semua';

  @override
  String n_chapters_queued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bab dalam antrean',
      one: '1 bab dalam antrean',
    );
    return '$_temp0';
  }

  @override
  String n_episodes_queued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count episode dalam antrean',
      one: '1 episode dalam antrean',
    );
    return '$_temp0';
  }

  @override
  String queued_of_titles(String chapters, int titles) {
    String _temp0 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titles judul',
    );
    return '$chapters dari $_temp0 masuk antrean';
  }

  @override
  String n_selected(int count) {
    return '$count dipilih';
  }

  @override
  String get settings_appearance_summary => 'Tema, palet, navigasi, huruf';

  @override
  String get settings_novel_reader_summary =>
      'Font, kontrol, baca keras, cari kata';

  @override
  String get learning => 'Belajar';

  @override
  String get settings_learning_summary => 'Kata di video, manga, dan buku';

  @override
  String get learning_videos => 'Video';

  @override
  String get learning_tap_word => 'Ketuk kata';

  @override
  String get learning_tap_word_info => 'Di subtitle; video menunggu sebentar';

  @override
  String get learning_line_buttons => 'Tombol kalimat';

  @override
  String get learning_line_buttons_info =>
      'Kalimat sebelumnya, ulangi, dan berikutnya, di bilah';

  @override
  String get learning_hidden_line => 'Kalimat tersembunyi';

  @override
  String get learning_hidden_line_info => 'Tertutup sampai ditahan';

  @override
  String get learning_second_subtitle => 'Subtitle kedua';

  @override
  String get learning_plain_subtitles => 'Hilangkan nama dan [suara]';

  @override
  String get learning_hold_bubble => 'Tahan balon kata';

  @override
  String get learning_hold_bubble_info => 'Membaca katanya dan membuka kartu';

  @override
  String get learning_hold_bubble_google =>
      'Google Lens membaca katanya, jadi halamannya dikirim ke sana';

  @override
  String get learning_picture_reader => 'Kata dibaca oleh';

  @override
  String get learning_picture_reader_info => 'Gambar dikirim ke Google Lens';

  @override
  String learning_this_device(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone ini',
      'ipad': 'iPad ini',
      'computer': 'Komputer ini',
      'other': 'Perangkat ini',
    });
    return '$_temp0';
  }

  @override
  String get learning_books => 'Buku';

  @override
  String get learning_hard_words => 'Arti di atas kata sulit';

  @override
  String get learning_hard_words_info =>
      'Untuk kata Inggris yang lebih jarang daripada yang kamu tahu';

  @override
  String learning_hard_words_beyond(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Di luar $countString kata paling umum';
  }

  @override
  String get learning_story => 'Siapa ini, cerita sejauh ini';

  @override
  String get learning_story_info =>
      'Bertanya ke AI kamu, hanya sampai halamanmu';

  @override
  String get learning_words => 'Kata';

  @override
  String get settings_player_summary => 'Pemutaran, subtitle, audio, Danmaku';

  @override
  String get settings_downloads_summary => 'Lokasi, folder lokal, penyimpanan';

  @override
  String get settings_tracking_summary =>
      'MyAnimeList, AniList, Kitsu, dan lainnya';

  @override
  String get settings_browse_summary => 'Ekstensi, repositori, jaringan';

  @override
  String get settings_security_summary => 'Kunci aplikasi, layar aman';

  @override
  String get settings_about_summary => 'Versi, pembaruan, laporan kesalahan';

  @override
  String minutes_left(int minutes) {
    return '≈ $minutes mnt lagi';
  }

  @override
  String downloads_not_loaded(String names) {
    return 'Belum dimuat: $names. Buka judul untuk memuatnya.';
  }

  @override
  String get group_playback => 'Pemutaran';

  @override
  String get group_subtitles => 'Subtitle';

  @override
  String get group_screen => 'Layar';

  @override
  String get aniskip => 'AniSkip';

  @override
  String seconds_short(num n) {
    return '$n dtk';
  }

  @override
  String get group_network => 'Jaringan';

  @override
  String get group_discord => 'Discord';

  @override
  String invalid_url(String scheme) {
    return 'Masukkan URL yang diawali $scheme';
  }

  @override
  String get group_cleanup => 'Pembersihan';

  @override
  String remove_entries_confirm(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Hapus $n judul beserta riwayatnya? Tidak bisa dibatalkan.',
      one: 'Hapus $n judul beserta riwayatnya? Tidak bisa dibatalkan.',
    );
    return '$_temp0';
  }

  @override
  String get group_library_maintenance => 'Perawatan perpustakaan';

  @override
  String get group_diagnostics => 'Diagnostik';

  @override
  String get update_no_notes => 'Tidak ada catatan rilis.';

  @override
  String update_download_failed(String error) {
    return 'Unduhan gagal: $error';
  }

  @override
  String get update_network_error => 'Galat jaringan saat mengunduh.';

  @override
  String get update_write_failed => 'Tidak dapat menulis file APK.';

  @override
  String get update_installed_version => 'Terpasang';

  @override
  String get update_new_version => 'Versi baru';

  @override
  String update_published(String date) {
    return 'Dirilis pada $date';
  }

  @override
  String get update_pre_release => 'Pra-rilis';

  @override
  String get update_notes_features => 'Baru';

  @override
  String get update_notes_fixes => 'Perbaikan';

  @override
  String get update_notes_other => 'Peningkatan';

  @override
  String get update_hint_install =>
      'Aplikasi mengunduh pembaruan, lalu Android meminta Anda mengonfirmasi pemasangan. Perpustakaan Anda tetap seperti semula.';

  @override
  String get update_hint_browser =>
      'Halaman rilis terbuka di peramban: unduh file untuk sistem Anda dari sana, lalu pasang.';

  @override
  String get update_hint_ios =>
      'Halaman rilis terbuka di peramban: unduh file .ipa dari sana, lalu tanda tangani dan pasang.';

  @override
  String get update_downloading => 'Mengunduh…';

  @override
  String get update_installing => 'Membuka pemasang…';

  @override
  String get update_install_failed => 'Tidak dapat membuka pemasang.';

  @override
  String get update_browser_failed => 'Tidak dapat membuka peramban.';

  @override
  String get deselect_all => 'Batalkan semua pilihan';

  @override
  String update_failed_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count judul tidak dapat diperbarui',
      one: '$count judul tidak dapat diperbarui',
    );
    return '$_temp0';
  }

  @override
  String get sort_ascending => 'Naik';

  @override
  String get sort_descending => 'Turun';

  @override
  String get not_downloaded => 'Belum diunduh';

  @override
  String n_tracked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count judul dilacak',
      one: '$count judul dilacak',
      zero: 'Belum ada yang dilacak',
    );
    return '$_temp0';
  }

  @override
  String get no_tracker_connected => 'Tidak ada pelacak yang terhubung';

  @override
  String get no_tracker_connected_message =>
      'Lihat daftar AniList, MyAnimeList, atau Kitsu Anda di sini.';

  @override
  String get edit_metadata => 'Edit metadata';

  @override
  String get group_app => 'Aplikasi';

  @override
  String n_sources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sumber',
      one: '1 sumber',
      zero: 'Tidak ada sumber',
    );
    return '$_temp0';
  }

  @override
  String get tv_player_beta_subtitle =>
      'Nyala: pemutar yang dibuat untuk remote TV. Mati: pemutar asli.';

  @override
  String get anime_only_beta_subtitle =>
      'Sembunyikan manga dan novel di seluruh aplikasi. Matikan untuk menampilkan semuanya.';

  @override
  String download_queue_start_failed(String error) {
    return 'Tidak dapat memulai antrean unduhan: $error';
  }

  @override
  String get group_interface => 'Antarmuka';

  @override
  String get group_navigation => 'Navigasi';

  @override
  String get tv_home_beta_subtitle =>
      'Beranda anime berbentuk baris (lanjutkan, episode baru, kategori) alih-alih kisi datar';

  @override
  String get cloudflare_bypass_proxy_hint =>
      'Alamat FlareSolverr atau Byparr opsional';

  @override
  String get cloudflare_bypass_proxy_message =>
      'Endpoint FlareSolverr atau Byparr. Kosongkan untuk mematikannya.';

  @override
  String get tap_zone_menu => 'Menu';

  @override
  String get tap_zone_previous => 'Sebelumnya';

  @override
  String get tap_zone_next => 'Berikutnya';

  @override
  String get back_to_series => 'Kembali ke seri';

  @override
  String get keyboard_shortcuts => 'Pintasan keyboard';

  @override
  String get shortcut_previous_page => 'Halaman sebelumnya';

  @override
  String get shortcut_next_page => 'Halaman berikutnya';

  @override
  String get shortcut_toggle_bars => 'Tampilkan atau sembunyikan bilah';

  @override
  String get shortcut_zoom_in => 'Perbesar';

  @override
  String get shortcut_zoom_out => 'Perkecil';

  @override
  String get shortcut_zoom_reset => 'Paskan halaman';

  @override
  String get shortcut_wheel_zoom => 'Perbesar dengan tetikus';

  @override
  String get mouse_wheel => 'Roda';

  @override
  String get shortcut_leave => 'Keluar dari pembaca';

  @override
  String get shortcut_show => 'Tampilkan pintasan ini';

  @override
  String get color_red => 'Merah';

  @override
  String get color_blue => 'Biru';

  @override
  String get color_opacity => 'Opasitas';

  @override
  String get volume_keys_paging => 'Balik halaman dengan tombol volume';

  @override
  String get volume_keys_paging_ios =>
      'Volume ditahan di tengah selama membaca agar kedua tombol berfungsi, dan kembali seperti semula saat Anda keluar.';

  @override
  String get volume_keys_inverted => 'Balik tombol volume';

  @override
  String get reader_orientation => 'Orientasi layar';

  @override
  String get orientation_free => 'Ikuti perangkat';

  @override
  String get orientation_portrait => 'Potret';

  @override
  String get orientation_landscape => 'Lanskap';

  @override
  String get screen_brightness => 'Kecerahan layar';

  @override
  String get screen_brightness_system => 'Mengikuti sistem';

  @override
  String get shortcut_play_pause => 'Putar atau jeda';

  @override
  String shortcut_seek_back(int n) {
    return 'Mundur $n dtk';
  }

  @override
  String shortcut_seek_forward(int n) {
    return 'Maju $n dtk';
  }

  @override
  String get shortcut_volume_up => 'Volume naik';

  @override
  String get shortcut_volume_down => 'Volume turun';

  @override
  String get shortcut_mute => 'Bisukan atau bunyikan';

  @override
  String shortcut_skip_intro(int n) {
    return 'Lewati intro ($n dtk)';
  }

  @override
  String get shortcut_previous_frame => 'Bingkai sebelumnya';

  @override
  String get shortcut_next_frame => 'Bingkai berikutnya';

  @override
  String get shortcut_shaders => 'Shader Anime4K';

  @override
  String get shortcut_shaders_off => 'Shader mati';

  @override
  String get autoplay_next => 'Putar episode berikutnya otomatis';

  @override
  String get autoplay_next_file => 'Putar file berikutnya otomatis';

  @override
  String get autoplay_next_file_info => 'Di buku audio';

  @override
  String get next_file => 'File berikutnya';

  @override
  String get previous_file => 'File sebelumnya';

  @override
  String next_file_in(int seconds) {
    return 'File berikutnya dalam $seconds dtk';
  }

  @override
  String get stay_on_this_file => 'Tetap di file ini';

  @override
  String get sleep_file_end => 'Akhir file';

  @override
  String get file_ended_early => 'File berakhir terlalu cepat';

  @override
  String get audio_track => 'Trek audio';

  @override
  String track_number(int number) {
    return 'Trek $number';
  }

  @override
  String skip_time(String time) {
    return 'Lewati $time';
  }

  @override
  String get back_and_forward => 'Mundur dan maju';

  @override
  String cast_unplayable_file(String device) {
    return '$device tidak bisa memutar file ini';
  }

  @override
  String cast_play_on(String device) {
    return 'Putar di $device';
  }

  @override
  String get subtitle_preview_sample => 'Perjalanan berlanjut.';

  @override
  String get text_style => 'Gaya';

  @override
  String get code_editor => 'Editor kode';

  @override
  String get code_view_code => 'Kode';

  @override
  String get code_view_test => 'Uji';

  @override
  String get code_view_console => 'Konsol';

  @override
  String get code_function => 'Fungsi';

  @override
  String get code_page => 'Halaman';

  @override
  String get code_query => 'Kueri';

  @override
  String get code_url => 'URL';

  @override
  String get code_html => 'HTML';

  @override
  String get code_execute => 'Jalankan';

  @override
  String get code_executing => 'Menjalankan…';

  @override
  String get code_no_result => 'Belum ada hasil';

  @override
  String get code_no_result_message =>
      'Jalankan fungsi untuk melihat apa yang dikembalikannya.';

  @override
  String get code_console => 'Konsol';

  @override
  String get code_no_logs => 'Belum ada log';

  @override
  String get tv_empty_anime_library => 'Perpustakaan anime Anda kosong';

  @override
  String get tv_empty_anime_library_hint =>
      'Tambahkan anime dari Jelajahi untuk mengisi beranda Anda';

  @override
  String get browse_anime => 'Jelajahi anime';

  @override
  String get no_episodes_yet => 'Belum ada episode';

  @override
  String get filler => 'Filler';

  @override
  String get trailer => 'Trailer';

  @override
  String get obsolete => 'Usang';

  @override
  String get group_reading => 'Membaca';

  @override
  String get group_reading_watching => 'Membaca dan menonton';

  @override
  String get novel_reader => 'Pembaca novel';

  @override
  String get all_languages => 'Semua bahasa';

  @override
  String get read_count => 'Dibaca';

  @override
  String get watched_count => 'Ditonton';

  @override
  String get heard_count => 'Didengar';

  @override
  String get unheard => 'Belum didengar';

  @override
  String get source_code_error_title => 'Kode sumber ini tidak berjalan';

  @override
  String source_code_error_failed(String what) {
    return '$what gagal: layar memakai nilai cadangan agar bisa terus dipakai';
  }

  @override
  String get copy_error => 'Salin';

  @override
  String get error_copied => 'Galat disalin';

  @override
  String get no_categories_yet => 'Belum ada kategori';

  @override
  String get no_categories_yet_message =>
      'Kelompokkan perpustakaan Anda ke dalam kategori yang Anda beri nama dan urutkan sendiri.';

  @override
  String get settings_keyboard_shortcuts_summary =>
      'Ubah tombol pembaca dan pemutar';

  @override
  String get shortcut_reset_all => 'Atur ulang semua pintasan';

  @override
  String get shortcut_press_key =>
      'Tekan tombol untuk mengganti yang sekarang…';

  @override
  String shortcut_key_in_use(String action) {
    return 'Sudah dipakai oleh: $action';
  }

  @override
  String get external_browser => 'Buka tautan eksternal dengan';

  @override
  String get system_default => 'Bawaan sistem';

  @override
  String get no_browsers_detected => 'Tidak ada peramban yang terdeteksi';

  @override
  String get on_this_device => 'Di perangkat ini';

  @override
  String get local_tracking => 'Lacak di perangkat ini';

  @override
  String get local_tracking_desc =>
      'Simpan status, progres, skor, dan tanggal setiap seri di sini, tanpa akun. Tidak ada yang dikirim. Menonaktifkannya tetap menyimpan datanya.';

  @override
  String get track_add_one => 'Tambah satu';

  @override
  String get track_change_match => 'Tautkan entri lain';

  @override
  String get track_remove => 'Berhenti melacak di sini';

  @override
  String get track_remove_local_msg =>
      'Status, progres, skor, dan tanggalnya dihapus dari perangkat ini';

  @override
  String update_from_repo(String repo) {
    return 'Dari $repo';
  }

  @override
  String get update_from_other_repo => 'Perbarui dari repositori lain?';

  @override
  String update_from_other_repo_msg(
    String name,
    String origin,
    String version,
    String other,
  ) {
    return '$name dipasang dari $origin. Versi $version berasal dari $other: setelah dipasang, $name menerima pembaruan dari $other. Lanjutkan hanya jika Anda memercayai repositori tersebut.';
  }

  @override
  String get update_all_foreign =>
      'Beberapa pembaruan berasal dari repositori lain';

  @override
  String get update_all_foreign_msg =>
      'Setelah diperbarui, ekstensi ini menerima pembaruan dari repositori baru. Sertakan hanya jika Anda memercayainya.';

  @override
  String get update_all_skip_foreign => 'Hanya dari repositorinya sendiri';

  @override
  String get device_sync => 'Sinkronisasi antar perangkat Anda';

  @override
  String get device_sync_host_section => 'Perangkat ini sebagai host';

  @override
  String get device_sync_host => 'Jadikan perangkat ini host sinkronisasi';

  @override
  String get device_sync_host_info =>
      'Perangkat Anda yang lain disinkronkan dengan perangkat ini melalui jaringan lokal atau Tailscale, terenkripsi, dan hanya setelah dipasangkan. Biarkan aplikasi tetap terbuka di perangkat ini agar mereka dapat disinkronkan.';

  @override
  String device_sync_host_running(String port) {
    return 'Mendengarkan di port $port';
  }

  @override
  String device_sync_host_elsewhere(String taken, String port) {
    return 'Port $taken sedang dipakai, jadi host untuk sementara mendengarkan di port $port. Perangkat yang dipasangkan akan menemukannya lagi setelah host kembali ke port $taken.';
  }

  @override
  String device_sync_host_failed(String error) {
    return 'Tidak dapat memulai host: $error';
  }

  @override
  String get device_sync_add_device => 'Tambahkan perangkat';

  @override
  String get device_sync_paired_devices => 'Perangkat yang dipasangkan';

  @override
  String get device_sync_no_paired => 'Belum ada perangkat yang dipasangkan';

  @override
  String device_sync_paired_on(String date) {
    return 'Dipasangkan pada $date';
  }

  @override
  String device_sync_forget_title(String name) {
    return 'Hapus $name?';
  }

  @override
  String get device_sync_forget_message =>
      'Perangkat ini langsung berhenti menerimanya. Perangkat itu dapat dipasangkan lagi nanti dengan kode QR baru.';

  @override
  String get device_sync_join_section => 'Bergabung ke host';

  @override
  String get device_sync_join_info =>
      'Pasangkan dengan perangkat yang menjadi host sinkronisasi, atau dengan server sinkronisasi Anda sendiri. Perangkat menampilkan kode QR-nya di Tambahkan perangkat.';

  @override
  String get device_sync_scan => 'Pindai kode QR host';

  @override
  String get device_sync_paste => 'Tempel tautan pemasangan';

  @override
  String get device_sync_link => 'Tautan pemasangan';

  @override
  String get device_sync_link_invalid => 'Ini bukan tautan pemasangan';

  @override
  String get device_sync_pair => 'Pasangkan';

  @override
  String get device_sync_link_title => 'Pasangkan dengan perangkat ini?';

  @override
  String device_sync_link_message(String host) {
    return 'Perpustakaan, riwayat, dan pengaturan Anda akan dibagikan dengan $host. Pasangkan hanya dengan perangkat milik Anda.';
  }

  @override
  String history_sync_trouble(String date) {
    return 'Sinkronisasi tidak berhasil sejak $date';
  }

  @override
  String history_line(String chapter, String progress) {
    return '$chapter, $progress';
  }

  @override
  String history_line_page(String chapter, int page) {
    return '$chapter, halaman $page';
  }

  @override
  String history_line_page_of(String chapter, int page, int total) {
    return '$chapter, halaman $page dari $total';
  }

  @override
  String history_line_read(String chapter) {
    return '$chapter, sudah dibaca';
  }

  @override
  String history_line_watched(String chapter) {
    return '$chapter, sudah ditonton';
  }

  @override
  String history_line_next(String chapter, String next) {
    return '$chapter, berikutnya: $next';
  }

  @override
  String n_new(int count) {
    return '$count baru';
  }

  @override
  String next_named(String name) {
    return 'berikutnya: $name';
  }

  @override
  String get upcoming => 'Mendatang';

  @override
  String get tomorrow => 'Besok';

  @override
  String get upcoming_episode => 'Episode baru';

  @override
  String get upcoming_chapter => 'Bab baru';

  @override
  String release_out_not_at(String source) {
    return 'Sudah rilis, belum ada di $source';
  }

  @override
  String get release_looking => 'Mencari…';

  @override
  String get release_not_there => 'Belum ada';

  @override
  String get release_there => 'Sudah ada';

  @override
  String get release_other_sources => 'Sumber lain';

  @override
  String get release_no_other_source => 'Tidak ada di sumber lain';

  @override
  String get nothing_upcoming => 'Belum ada yang diperkirakan';

  @override
  String get nothing_that_day => 'Tidak ada apa pun di tanggal ini';

  @override
  String get show_all_days => 'Tampilkan semua hari';

  @override
  String get no_fixed_day => 'Tanpa hari tetap';

  @override
  String get no_dates_known => 'Belum ada tanggal yang diketahui';

  @override
  String get around_this_day => 'sekitar tanggal ini';

  @override
  String last_on(String date) {
    return 'terakhir $date';
  }

  @override
  String with_comma(String first, String second) {
    return '$first, $second';
  }

  @override
  String with_and(String first, String second) {
    return '$first dan $second';
  }

  @override
  String about_every_n_days(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Kira-kira setiap $n hari',
      one: 'Kira-kira setiap hari',
    );
    return '$_temp0';
  }

  @override
  String about_every_n_weeks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Kira-kira setiap $n minggu',
      one: 'Kira-kira setiap minggu',
    );
    return '$_temp0';
  }

  @override
  String about_every_n_months(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Kira-kira setiap $n bulan',
      one: 'Kira-kira setiap bulan',
    );
    return '$_temp0';
  }

  @override
  String get when_new_episodes => 'Kapan episode baru terbit';

  @override
  String get when_new_chapters => 'Kapan bab baru terbit';

  @override
  String get release_worked_out => 'Dihitung oleh aplikasi';

  @override
  String release_weekly(String day) {
    return 'setiap $day';
  }

  @override
  String release_at_time(String days, String time) {
    return '$days pukul $time';
  }

  @override
  String release_from(String when, String source) {
    return '$when, dari $source.';
  }

  @override
  String release_from_only(String source) {
    return 'Dari $source.';
  }

  @override
  String release_calendar(String name) {
    return 'kalender $name';
  }

  @override
  String release_next(String list) {
    return 'Berikutnya: $list';
  }

  @override
  String release_number_on(int number, String date) {
    return '$number pada $date';
  }

  @override
  String release_guessed_episodes(String when, int kept, int count) {
    return '$when, diperkirakan dari $count episode terakhir. $kept di antaranya terbit pada hari itu';
  }

  @override
  String release_guessed_chapters(String when, int kept, int count) {
    return '$when, diperkirakan dari $count bab terakhir. $kept di antaranya terbit pada hari itu';
  }

  @override
  String get release_chosen => 'Pada hari pilihan saya';

  @override
  String get release_none => 'Tidak akan ada lagi';

  @override
  String get release_none_info => 'Keluar dari Mendatang dan tidak dicek lagi';

  @override
  String get release_time => 'Jam';

  @override
  String get release_any_time => 'Kapan saja';

  @override
  String get release_how_often => 'Seberapa sering';

  @override
  String every_n_weeks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Setiap $n minggu',
      one: 'Setiap minggu',
    );
    return '$_temp0';
  }

  @override
  String release_every_weeks(int n, String day) {
    return 'Setiap $n minggu pada hari $day';
  }

  @override
  String release_every_month(int n) {
    return 'Setiap bulan tanggal $n';
  }

  @override
  String release_about(String time) {
    return 'sekitar $time';
  }

  @override
  String get release_seems_over => 'Tidak ada lagi yang diperkirakan';

  @override
  String get device_sync_pairing => 'Memasangkan… terima perangkat ini di host';

  @override
  String get device_sync_paired => 'Terpasang dengan host';

  @override
  String get device_sync_wrong_code =>
      'Kode salah. Tampilkan kode QR baru di host lalu coba lagi.';

  @override
  String get device_sync_refused =>
      'Host menolak perangkat ini, atau kodenya kedaluwarsa.';

  @override
  String get device_sync_closed =>
      'Host sedang tidak menerima perangkat baru. Tampilkan kode QR baru di host lalu coba lagi.';

  @override
  String get device_sync_closed_by_codes =>
      'Pemasangan ditutup setelah lima kode salah.';

  @override
  String get device_sync_code_expired => 'Kode ini sudah kedaluwarsa.';

  @override
  String get device_sync_new_code => 'Kode baru';

  @override
  String get device_sync_unreachable =>
      'Tidak dapat menjangkau host. Kedua perangkat harus berada di jaringan yang sama.';

  @override
  String get device_sync_invite_info =>
      'Di perangkat lain, buka Pengaturan → Cadangan dan sinkronisasi → Sinkronisasi → Pasangkan dengan perangkat atau server lalu pindai kode ini, atau tempel tautannya. Berlaku sekali, selama 5 menit.';

  @override
  String get device_sync_copy_link => 'Salin tautan';

  @override
  String get device_sync_link_copied => 'Tautan disalin';

  @override
  String get device_sync_no_network =>
      'Perangkat ini tidak berada di jaringan lokal, jadi tidak ada perangkat lain yang dapat menjangkaunya.';

  @override
  String get device_sync_allow_title => 'Izinkan perangkat ini?';

  @override
  String device_sync_allow_message(String name) {
    return '\"$name\" ingin disinkronkan dengan perangkat ini. Izinkan hanya jika itu milik Anda.';
  }

  @override
  String get device_sync_allow => 'Izinkan';

  @override
  String get device_sync_deny => 'Tolak';

  @override
  String get device_sync_switch_title =>
      'Ubah tujuan sinkronisasi perangkat ini?';

  @override
  String device_sync_switch_message(String server) {
    return 'Perangkat ini berhenti disinkronkan dengan $server. Tidak ada yang dihapus, baik di sini maupun di sana.';
  }

  @override
  String device_sync_with_host(String server) {
    return 'Disinkronkan dengan host di $server';
  }

  @override
  String get device_sync_with_this_device =>
      'Disinkronkan dengan host perangkat ini';

  @override
  String get device_sync_leave => 'Berhenti sinkronisasi dengan host';

  @override
  String get stop_syncing => 'Hentikan sinkronisasi';

  @override
  String get device_sync_stop_host_title => 'Berhenti menjadi host?';

  @override
  String get stop_hosting => 'Berhenti jadi host';

  @override
  String get device_sync_stop_host_message =>
      'Perangkat Anda yang lain tidak dapat disinkronkan sampai host aktif kembali. Data yang disimpan host tetap ada di perangkat ini.';

  @override
  String get device_sync_scan_hint => 'Arahkan kamera ke kode QR di host';

  @override
  String get device_sync_no_camera => 'Kamera tidak bisa dipakai di sini';

  @override
  String get device_sync_camera_off => 'Akses kamera mati';

  @override
  String sync_refused(String what) {
    return 'Sinkronisasi ditolak karena $what. Perbarui Tabiyomi dan server sinkronisasi, lalu coba lagi.';
  }

  @override
  String sync_rows_not_sent(String items) {
    return 'Item ini terlalu panjang untuk disinkronkan dan dilewati: $items';
  }

  @override
  String get missing_chapters_title => 'Bab yang hilang';

  @override
  String get missing_episodes_title => 'Episode yang hilang';

  @override
  String get missing_chapters_info =>
      'Tidak ada bab dari seri ini yang memiliki nomor tersebut. Sumbernya mungkin tidak memilikinya, atau memberi nomor yang berbeda.';

  @override
  String get missing_episodes_info =>
      'Tidak ada episode dari seri ini yang memiliki nomor tersebut. Sumbernya mungkin tidak memilikinya, atau memberi nomor yang berbeda.';

  @override
  String missing_chapters_skipped(int count, String numbers) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bab $numbers hilang',
    );
    return '$_temp0';
  }

  @override
  String missing_chapters_skipped_message(String chapter) {
    return 'Bab berikutnya adalah $chapter.';
  }

  @override
  String get warn_missing_chapters => 'Peringatkan tentang bab yang hilang';

  @override
  String get warn_missing_chapters_subtitle =>
      'Sebelum pindah ke bab berikutnya, beri tahu nomor bab mana yang dilewati.';

  @override
  String get danmaku => 'Danmaku';

  @override
  String get danmaku_failed =>
      'Komentar gagal dimuat. Ketuk untuk mencoba lagi.';

  @override
  String get show_danmaku => 'Tampilkan danmaku';

  @override
  String get show_danmaku_subtitle =>
      'Komentar berjalan, dari sumber atau situs lain';

  @override
  String get danmaku_outline => 'Garis tepi';

  @override
  String get danmaku_outline_none => 'Tidak ada';

  @override
  String get danmaku_size => 'Ukuran';

  @override
  String get danmaku_area => 'Area';

  @override
  String get danmaku_density => 'Kepadatan';

  @override
  String get danmaku_hide_spam => 'Sembunyikan spam';

  @override
  String get danmaku_hide_types => 'Sembunyikan jenis komentar';

  @override
  String get danmaku_scrolling => 'Berjalan';

  @override
  String get danmaku_top => 'Atas';

  @override
  String get danmaku_bottom => 'Bawah';

  @override
  String get danmaku_repeats => 'Berulang';

  @override
  String get include_danmaku => 'Sertakan danmaku';

  @override
  String get downloading_file => 'Mengunduh file…';

  @override
  String get file_not_downloaded =>
      'File tidak bisa diunduh. Periksa koneksi dan coba lagi.';

  @override
  String book_file_missing(String folder) {
    return 'File tidak ada di “$folder”: dipindahkan, diganti nama, atau dihapus.';
  }

  @override
  String local_title_missing(String folder) {
    return 'File-nya tidak ada di “$folder”: dipindahkan, diganti nama, atau dihapus. Progres Anda tetap disimpan.';
  }

  @override
  String get local_missing_badge => 'Hilang';

  @override
  String get add_new_books_to => 'Tambahkan buku baru ke';

  @override
  String get keep_books_downloaded_tip =>
      'Buku di iCloud Drive bisa dihapus dari perangkat ini untuk menghemat ruang dan diunduh lagi saat dibuka. Agar tetap di sini, di File, sentuh lama foldernya dan pilih Simpan Terunduh.';

  @override
  String book_not_added(String folder) {
    return '“$folder” tidak bisa dijangkau, jadi tidak ada yang ditambahkan. Pilih lagi foldernya di Pengaturan, Unduhan dan penyimpanan.';
  }

  @override
  String book_folder_not_set_up(String folder) {
    return 'Tidak ada di perangkat ini: folder “$folder” belum diatur di sini. Tambahkan folder yang berisi folder tersebut, lalu akan terbuka.';
  }

  @override
  String get book_still_downloading =>
      'iCloud masih mengunduh file ini. Coba lagi sebentar lagi.';

  @override
  String get local_icloud_download_failed =>
      'iCloud tidak bisa mengunduh buku ini. Periksa koneksi dan coba lagi.';

  @override
  String book_downloading(String name, String size) {
    return 'Mengunduh $name ($size)…';
  }

  @override
  String book_downloading_name(String name) {
    return 'Mengunduh $name…';
  }

  @override
  String book_format_unsupported(String format, String message) {
    return 'Buku $format tidak didukung: $message';
  }

  @override
  String get set_up_folders => 'Atur folder';

  @override
  String get repick_folder => 'Pilih ulang folder';

  @override
  String book_already_there(String names) {
    return 'Sudah ada di folder buku Anda: $names';
  }

  @override
  String get import_volumes_title => 'Volume dari satu judul?';

  @override
  String import_volumes_msg(int count, String name) {
    return '$count file ini tampaknya volume dari “$name”. Tambahkan sebagai satu judul, atau simpan sebagai buku terpisah.';
  }

  @override
  String get import_volumes_one => 'Satu judul';

  @override
  String get import_volumes_separate => 'Buku terpisah';

  @override
  String delete_local_files_msg(String files) {
    return '$files dihapus dari foldernya. File hilang di semua perangkat yang berbagi folder itu, dan tidak bisa dibatalkan.';
  }

  @override
  String get added_to_library => 'Ditambahkan ke perpustakaan';

  @override
  String books_added(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count buku ditambahkan',
    );
    return '$_temp0';
  }

  @override
  String adding_book(String name) {
    return 'Menambahkan $name…';
  }

  @override
  String book_open_failed(String name, String reason) {
    return '$name tidak bisa dibuka: $reason';
  }

  @override
  String get pick_folder_hint =>
      'Di pemilih, masuk ke folder yang diinginkan, lalu ketuk Buka';

  @override
  String get folders_unavailable =>
      'Folder tidak bisa dipilih pada pemasangan ini';

  @override
  String folders_unavailable_why(String signed, String bundle) {
    return 'Layanan penandatanganan Anda menandatangani Tabiyomi sebagai $signed, sedangkan ID aplikasi itu sendiri $bundle. iOS hanya mengizinkan aplikasi membuka folder dan file di tempatnya jika keduanya cocok, jadi di sini folder tidak bisa dipilih dan membuka buku dari File dengan Tabiyomi akan gagal. Sebagai gantinya, taruh buku di folder milik Tabiyomi (File › Di iPhone Saya › Tabiyomi › local), yang dibacanya sendiri, atau tambahkan lewat Impor.';
  }

  @override
  String get show_in_files => 'Tampilkan di File';

  @override
  String get remove_from_library => 'Keluarkan dari perpustakaan';

  @override
  String get delete_file_everywhere => 'Hapus file di mana pun';

  @override
  String local_files_not_deleted(String titles) {
    return 'Beberapa file tidak bisa dihapus, jadi ini tetap di perpustakaan: $titles';
  }

  @override
  String get keep_on_this_device => 'Simpan di perangkat ini';

  @override
  String get also_delete_downloads => 'Hapus juga file unduhannya';

  @override
  String get backup_restored => 'Cadangan dipulihkan';

  @override
  String get app_lock_turned_off_no_passcode =>
      'Kunci aplikasi nonaktif: perangkat ini tidak lagi memiliki kode sandi atau biometrik untuk membukanya.';

  @override
  String get photos_access_denied =>
      'Tabiyomi tidak boleh menambahkan ke Foto. Izinkan di Pengaturan > Privasi & Keamanan > Foto.';

  @override
  String get picture_not_saved => 'Gambar tidak bisa disimpan';

  @override
  String get picture_not_available => 'Gambar belum dimuat';

  @override
  String get downloads_stay_where_they_are =>
      'Unduhan yang sudah ada tetap di foldernya. Aplikasi masih menemukan dan menghapusnya di sana selama folder itu ada. Unduhan baru masuk ke folder baru.';

  @override
  String get mark_previous_as_read => 'Tandai sebelumnya sudah dibaca';

  @override
  String get already_downloaded_or_queued =>
      'Sudah diunduh atau ada di antrean';

  @override
  String get no_unread_to_download =>
      'Tidak ada yang belum dibaca untuk diunduh';

  @override
  String get no_unwatched_to_download =>
      'Tidak ada yang belum ditonton untuk diunduh';

  @override
  String get no_chapters => 'Tidak ada bab';

  @override
  String get no_episodes => 'Tidak ada episode';

  @override
  String get no_chapters_match_filters => 'Tidak ada yang cocok dengan filter';

  @override
  String get clear_filters => 'Hapus filter';

  @override
  String get pull_to_refresh_chapters =>
      'Tarik ke bawah untuk bertanya lagi ke sumber.';

  @override
  String get device_sync_invite_failed =>
      'Tidak bisa membuka pemasangan. Pastikan perangkat ini adalah host, lalu coba lagi.';

  @override
  String tracker_update_pending(String tracker) {
    return 'Tidak bisa memperbarui $tracker. Akan dikirim lagi saat aplikasi dibuka atau jaringan kembali.';
  }

  @override
  String get tracker_not_sent_yet =>
      'Progres belum terkirim: dikirim lagi saat aplikasi dibuka atau jaringan kembali';

  @override
  String tracker_login_failed(String tracker) {
    return 'Tidak bisa masuk ke $tracker. Coba lagi.';
  }

  @override
  String get shelf_search_results => 'Hasil pencarian';

  @override
  String get shelf_continue_watching_series => 'Lanjut tonton serial';

  @override
  String get shelf_continue_watching_movies => 'Lanjut tonton film';

  @override
  String get shelf_watchlist_series => 'Serial di daftar tonton';

  @override
  String get shelf_watchlist_movies => 'Film di daftar tonton';

  @override
  String get shelf_trending_series => 'Serial yang sedang tren';

  @override
  String get shelf_trending_movies => 'Film yang sedang tren';

  @override
  String get shelf_popular_series => 'Serial populer';

  @override
  String get shelf_popular_movies => 'Film populer';

  @override
  String get shelf_top_series => 'Serial terbaik sepanjang masa';

  @override
  String get shelf_top_movies => 'Film terbaik sepanjang masa';

  @override
  String get shelf_airing_series => 'Serial yang sedang tayang';

  @override
  String get shelf_airing_anime => 'Anime yang sedang tayang';

  @override
  String get shelf_popular_anime => 'Anime populer';

  @override
  String get shelf_upcoming_anime => 'Anime mendatang';

  @override
  String get shelf_latest_anime => 'Anime terbaru';

  @override
  String get shelf_best_rated_anime => 'Anime berperingkat tertinggi';

  @override
  String get shelf_trending_anime => 'Anime yang sedang tren';

  @override
  String get shelf_continue_reading => 'Lanjut baca';

  @override
  String get shelf_popular_manga => 'Manga populer';

  @override
  String get shelf_top_manga => 'Manga terbaik';

  @override
  String get shelf_top_manhwa => 'Manhwa terbaik';

  @override
  String get shelf_top_manhua => 'Manhua terbaik';

  @override
  String get shelf_upcoming_manga => 'Manga mendatang';

  @override
  String get shelf_trending_manga => 'Manga yang sedang tren';

  @override
  String get shelf_latest_manga => 'Manga terbaru';

  @override
  String get shelf_best_rated_manga => 'Manga berperingkat tertinggi';

  @override
  String get shelf_trending_novels => 'Novel yang sedang tren';

  @override
  String get shelf_popular_novels => 'Novel populer';

  @override
  String get shelf_best_rated => 'Peringkat tertinggi';

  @override
  String get shelf_most_read => 'Paling banyak dibaca';

  @override
  String repositories_not_read(String names) {
    return 'Tidak bisa membaca: $names';
  }

  @override
  String extensions_updated(String names) {
    return 'Ekstensi diperbarui: $names';
  }

  @override
  String extensions_not_updated(String names) {
    return 'Tidak bisa memperbarui: $names';
  }

  @override
  String get pull_to_refresh_extensions =>
      'Tarik ke bawah untuk membaca repositori lagi.';

  @override
  String get check_for_extension_updates_subtitle =>
      'Membaca repositori saat aplikasi dibuka. Tarik ke bawah di tab Ekstensi untuk membacanya sekarang.';

  @override
  String get android_proxy_description =>
      'Opsional: alamat perangkat yang menjalankan M-Extension-Server, untuk menjalankan ekstensi Mihon di sana.';

  @override
  String get delete_cookies_message =>
      'Ini mengeluarkan Anda dari situs web sumber ini di aplikasi.';

  @override
  String get uninstall_extension_detail =>
      'Pengaturan dan info masuknya dihapus. Judul di perpustakaan tetap ada.';

  @override
  String get needs_page_tap_zones =>
      'Aktifkan “Ketuk sisi layar untuk membalik halaman” untuk memakai ini.';

  @override
  String get auto_library_update_when =>
      'Memeriksa bab baru di perpustakaan saat aplikasi dibuka atau dibuka kembali, setelah waktu ini berlalu. Tidak pernah berjalan saat aplikasi ditutup.';

  @override
  String get user_agent_reset_hint => 'Kosongkan untuk kembali ke default.';

  @override
  String get paused => 'Dijeda';

  @override
  String get queued => 'Dalam antrean';

  @override
  String get download_empty_chapter => 'Sumber mengirim bab kosong';

  @override
  String get drag_to_reorder => 'Seret untuk mengurutkan ulang';

  @override
  String get bar_mark_read => 'Dibaca';

  @override
  String get bar_mark_unread => 'Belum dibaca';

  @override
  String get bar_mark_seen => 'Ditonton';

  @override
  String get bar_mark_unseen => 'Belum ditonton';

  @override
  String get bar_mark_previous => 'Sebelumnya';

  @override
  String get bar_unbookmark => 'Lepas tanda';

  @override
  String get bar_buttons_title => 'Tombol di bilah';

  @override
  String get bar_buttons_help =>
      'Seret untuk mengubah urutan. Yang dimatikan tetap ada di ⋮ di atas.';

  @override
  String get bar_buttons_help_player =>
      'Seret untuk mengubah urutan. Yang dimatikan tetap ada di Pengaturan.';

  @override
  String get bar_buttons_help_remote =>
      'Gunakan tombol panah untuk mengubah urutan. Yang dimatikan tetap ada di ⋮ di atas.';

  @override
  String get bar_names => 'Nama di bawah tombol';

  @override
  String get bar_names_info => 'Di pembaca dan pemutar';

  @override
  String get bar_always_there => 'selalu ada';

  @override
  String get bar_pages => 'Halaman';

  @override
  String get bar_mode => 'Mode';

  @override
  String get bar_crop => 'Potong';

  @override
  String get bar_double => 'Ganda';

  @override
  String get bar_save_page => 'Simpan halaman';

  @override
  String get bar_web => 'Web';

  @override
  String reader_read_from(String group) {
    return 'Baca dari $group';
  }

  @override
  String get reader_read_copy => 'Baca salinan lain';

  @override
  String get delete_all_downloads => 'Hapus semua unduhan';

  @override
  String get delete_all_downloads_message =>
      'Semua bab dan episode yang diunduh dihapus dari perangkat ini, dan antrean unduhan dikosongkan. Judul tetap ada di perpustakaan.';

  @override
  String get downloads_deleted => 'Unduhan dihapus';

  @override
  String get local_folders_read => 'Folder lokal dibaca ulang';

  @override
  String local_folder_overlap(String name) {
    return 'Ini tumpang tindih dengan $name, yang sudah ditambahkan.';
  }

  @override
  String local_folder_access_restored(String name) {
    return 'Akses ke $name dipulihkan.';
  }

  @override
  String get local_folder_cant_reach => 'Tidak terjangkau';

  @override
  String get local_folder_access_lost => 'Akses hilang';

  @override
  String get local_folder_repick => 'Pilih ulang';

  @override
  String get local_folder_change_location => 'Ubah lokasi';

  @override
  String get remove_local_folder => 'Hapus folder';

  @override
  String remove_local_folder_confirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count judul',
      one: '1 judul',
      zero: 'Tidak ada judul yang',
    );
    return 'File Anda tetap di tempatnya. $_temp0 disembunyikan sampai folder ditambahkan lagi.';
  }

  @override
  String local_folder_titles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count judul',
      one: '1 judul',
    );
    return '$_temp0';
  }

  @override
  String get local_folders_all => 'Semua';

  @override
  String get local_empty_no_folder => 'Belum ada folder';

  @override
  String get local_empty_no_folder_msg =>
      'Tambahkan folder berisi buku, manga, atau anime Anda, atau buka file dari File.';

  @override
  String get local_empty_no_titles => 'Tidak ditemukan apa pun di folder Anda';

  @override
  String get local_formats_novel =>
      'Buku dibaca dari berkas EPUB, MOBI, AZW3, FB2, dan TXT: satu berkas, atau satu folder per judul.';

  @override
  String get local_formats_novel_no_web =>
      'Buku dibaca dari berkas EPUB dan TXT: satu berkas, atau satu folder per judul. MOBI, AZW3, dan FB2 tidak didukung.';

  @override
  String get local_formats_manga =>
      'Tiap judul adalah folder berisi bab: folder gambar, atau file CBZ, ZIP, CBT, dan TAR. Gambar berupa JPG, PNG, dan WebP.';

  @override
  String get local_formats_anime =>
      'Tiap judul adalah folder berisi file video (MP4, MKV, MOV, AVI, FLV, WMV, atau MPEG) atau file audio. Buku audio dalam satu file (M4B, MP3, M4A, AAC, OGG, Opus, atau FLAC) juga bisa berdiri sendiri.';

  @override
  String get local_book_in_icloud =>
      'Buku ini masih di iCloud dan belum ada di perangkat ini.';

  @override
  String get local_book_in_icloud_short => 'Di iCloud';

  @override
  String get local_book_cant_read => 'Tidak bisa dibaca';

  @override
  String local_book_unreadable_error(Object name, Object error) {
    return 'Tidak bisa membaca $name: $error';
  }

  @override
  String local_source_summary(int titles, int folders) {
    String _temp0 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titles judul',
      one: '1 judul',
    );
    String _temp1 = intl.Intl.pluralLogic(
      folders,
      locale: localeName,
      other: '$folders folder',
      one: '1 folder',
    );
    return '$_temp0 di $_temp1';
  }

  @override
  String get local_source_empty => 'Belum ada yang ditemukan';

  @override
  String get local_title_gone => 'Judul itu tidak lagi ada di folder Anda.';

  @override
  String local_folder_name_used(String name) {
    return 'Sudah ada folder bernama $name.';
  }

  @override
  String get local_folder_name_invalid => 'Nama tidak boleh berisi / atau \\';

  @override
  String get details => 'Detail';

  @override
  String get sync_pair_again =>
      'Host tidak lagi mengenali perangkat ini. Pasangkan lagi dengan host di Pengaturan > Cadangan dan sinkronisasi.';

  @override
  String get book_copy => 'Salin';

  @override
  String get book_highlight => 'Stabilo';

  @override
  String get book_note => 'Catatan';

  @override
  String get book_go_to_note => 'Buka catatan';

  @override
  String get book_copied => 'Disalin';

  @override
  String get book_lookup_copy_text => 'Salin teks yang dipilih';

  @override
  String book_cannot_open(String message) {
    return 'Buku ini tidak bisa dibuka: $message';
  }

  @override
  String get book_cannot_open_now => 'Buku ini tidak bisa dibuka sekarang.';

  @override
  String get book_format_not_supported =>
      'Pembaca di perangkat ini hanya bisa membuka buku EPUB dan TXT. Ubah buku ini ke EPUB untuk membacanya di sini.';

  @override
  String get book_back => 'Kembali';

  @override
  String book_back_to_page(String page) {
    return 'Kembali ke halaman $page';
  }

  @override
  String get book_back_to_timer => 'Kembali ke awal pengatur waktu';

  @override
  String get bar_listen => 'Dengarkan';

  @override
  String get bar_rotate => 'Putar';

  @override
  String get bar_scroll => 'Gulir';

  @override
  String book_page(String page) {
    return 'Halaman $page';
  }

  @override
  String book_chapter_short(String number) {
    return 'Bab $number';
  }

  @override
  String get book_contents => 'Daftar isi';

  @override
  String get book_bookmarks => 'Penanda';

  @override
  String get book_highlights => 'Stabilo';

  @override
  String get book_look => 'Tema & Pengaturan';

  @override
  String book_page_of(String current, String total) {
    return '$current dari $total';
  }

  @override
  String book_chapter_of(String current, String total) {
    return 'Bab $current dari $total';
  }

  @override
  String book_minutes_left(int count) {
    return '$count mnt lagi di bab ini';
  }

  @override
  String book_pages_left(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count halaman lagi di bab ini',
      one: '1 halaman lagi di bab ini',
    );
    return '$_temp0';
  }

  @override
  String book_time_left_book(String time) {
    return '$time lagi di buku ini';
  }

  @override
  String book_hours_minutes(int hours, int minutes) {
    return '$hours jam $minutes mnt';
  }

  @override
  String get book_status_cycle => 'Tampilkan progres lain';

  @override
  String get book_highlight_deleted => 'Stabilo dihapus';

  @override
  String get book_bookmark_removed => 'Penanda dihapus';

  @override
  String get book_incognito_not_saved =>
      'Mode incognito: stabilo dan catatan tidak disimpan.';

  @override
  String get book_underline => 'Garis bawah';

  @override
  String get book_color_yellow => 'Kuning';

  @override
  String get book_color_green => 'Hijau';

  @override
  String get book_color_blue => 'Biru';

  @override
  String get book_color_pink => 'Merah muda';

  @override
  String get book_color_purple => 'Ungu';

  @override
  String get book_search_previous => 'Hasil sebelumnya';

  @override
  String get book_search_next => 'Hasil berikutnya';

  @override
  String book_search_position(int current, int total) {
    return '$current dari $total';
  }

  @override
  String get book_settings_reset => 'Pengaturan diatur ulang';

  @override
  String get vocabulary_no_match => 'Tidak ada kata tersimpan yang cocok';

  @override
  String vocabulary_deleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kata dihapus',
      one: 'Kata dihapus',
    );
    return '$_temp0';
  }

  @override
  String get book_export => 'Ekspor';

  @override
  String get book_no_bookmarks =>
      'Belum ada penanda. Ketuk ikon penanda di atas untuk menandai halaman.';

  @override
  String get book_no_highlights =>
      'Belum ada stabilo. Pilih teks untuk menandainya atau menambah catatan.';

  @override
  String get book_search_hint => 'Cari di buku ini';

  @override
  String book_go_to_page(String page) {
    return 'Buka halaman $page';
  }

  @override
  String book_go_to_chapter(String number) {
    return 'Buka bab $number';
  }

  @override
  String book_search_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hasil',
      one: '1 hasil',
      zero: 'Tidak ada hasil',
    );
    return '$_temp0';
  }

  @override
  String get book_ios_dictionary => 'Kamus iOS';

  @override
  String get book_translate_into => 'Terjemahkan ke';

  @override
  String get book_second_language => 'Bahasa kedua';

  @override
  String book_second_language_for(String language) {
    return 'Untuk teks yang sudah berbahasa $language';
  }

  @override
  String get book_lookup => 'Cari kata';

  @override
  String get book_device_language => 'Bahasa perangkat';

  @override
  String get book_lookup_speak => 'Ucapkan';

  @override
  String get book_lookup_save => 'Simpan ke Kosakata';

  @override
  String get book_lookup_saved => 'Disimpan ke Kosakata';

  @override
  String get book_lookup_known => 'Sudah tersimpan';

  @override
  String get book_lookup_saved_empty => 'Disimpan tanpa arti';

  @override
  String get book_lookup_removed => 'Dihapus dari Kosakata';

  @override
  String get book_lookup_try_part => 'Cari sebagian darinya:';

  @override
  String book_lookup_needs_download(String languages) {
    return 'Menerjemahkan $languages perlu sekali unduh, setelah itu bisa offline.';
  }

  @override
  String get book_lookup_download => 'Unduh';

  @override
  String book_lookup_downloading(String languages) {
    return 'Menyiapkan $languages untuk diterjemahkan di perangkat ini';
  }

  @override
  String book_lookup_same(String language) {
    return 'Teks ini sudah berbahasa $language. Pilih bahasa kedua sebagai tujuan terjemahan.';
  }

  @override
  String get book_lookup_search_languages => 'Cari bahasa';

  @override
  String get book_lookup_on_device => 'Di perangkat ini';

  @override
  String get book_lookup_recent => 'Terakhir dipakai';

  @override
  String get book_lookup_all => 'Semua bahasa';

  @override
  String get book_chapter_slow => 'Bab ini terlalu lama dimuat.';

  @override
  String get book_lookup_instant =>
      'Langsung buka kartu kata yang ditekan lama';

  @override
  String get book_lookup_edge => 'Posisi kartu';

  @override
  String get book_lookup_auto => 'Otomatis';

  @override
  String get book_lookup_top => 'Atas';

  @override
  String get book_lookup_bottom => 'Bawah';

  @override
  String get book_lookup_to_top => 'Pindahkan kartu ke atas';

  @override
  String get book_lookup_to_bottom => 'Pindahkan kartu ke bawah';

  @override
  String get book_lookup_in_sentence => 'Dalam kalimat ini';

  @override
  String get book_lookup_ask_meaning => 'Tanya AI artinya di sini';

  @override
  String get book_lookup_find => 'Cari di buku ini';

  @override
  String get book_lookup_remove => 'Hapus dari Kosakata';

  @override
  String get book_translate => 'Terjemahkan';

  @override
  String get book_dictionary => 'Kamus';

  @override
  String get book_translator => 'Penerjemah';

  @override
  String get book_lookup_translation => 'Terjemahan';

  @override
  String get book_lookup_back => 'Kembali';

  @override
  String get book_pronunciation => 'Pengucapan';

  @override
  String book_lookup_similar(String words) {
    return 'Mirip: $words';
  }

  @override
  String book_lookup_no_entry(String word) {
    return 'Tidak ada kamus yang memuat “$word”.';
  }

  @override
  String book_lookup_no_entry_in(String word, String dictionary) {
    return 'Tidak ada entri “$word” di $dictionary.';
  }

  @override
  String book_lookup_unreachable(String dictionary) {
    return '$dictionary tidak bisa dijangkau. Periksa koneksi Anda.';
  }

  @override
  String book_lookup_blocked(String dictionary) {
    return '$dictionary menolak permintaan.';
  }

  @override
  String book_lookup_unreadable(String dictionary) {
    return '$dictionary menjawab, tetapi balasannya tidak bisa dibaca.';
  }

  @override
  String get book_offline_missing =>
      'Kamus offline belum ada di perangkat ini.';

  @override
  String book_lookup_phrase(String phrase) {
    return 'Cari $phrase';
  }

  @override
  String book_lookup_needs_key(String name) {
    return '$name memerlukan kunci Anda: tambahkan di bagian Penerjemah pada pengaturan cari kata.';
  }

  @override
  String book_lookup_key_refused(String name, String detail) {
    return '$name menolak kunci$detail.';
  }

  @override
  String book_lookup_quota(String name, String detail) {
    return '$name: terlalu banyak permintaan, atau kuota habis$detail.';
  }

  @override
  String book_lookup_cannot_reach(String name) {
    return '$name tidak bisa dijangkau.';
  }

  @override
  String book_lookup_timeout(String name) {
    return '$name tidak menjawab tepat waktu.';
  }

  @override
  String book_lookup_cannot_translate(String name, String languages) {
    return '$name tidak bisa menerjemahkan $languages.';
  }

  @override
  String book_lookup_translate_error(String name, String detail) {
    return '$name tidak bisa menerjemahkan ini$detail.';
  }

  @override
  String book_lookup_try(String name) {
    return 'Coba $name';
  }

  @override
  String get book_lookup_not_saved => 'Tidak bisa menyimpan kata.';

  @override
  String get book_dictionary_cambridge_zh => 'Cambridge Inggris–Tionghoa';

  @override
  String get book_dictionary_cambridge_zh_short => 'Cambridge EN–ZH';

  @override
  String get book_dictionary_about_youdao => 'Dwibahasa';

  @override
  String get book_dictionary_about_bing => 'Dwibahasa, dengan contoh';

  @override
  String get book_dictionary_about_cambridge_zh => 'Dwibahasa, untuk pelajar';

  @override
  String get book_dictionary_about_offline => 'Offline, dwibahasa';

  @override
  String get book_dictionary_about_cambridge => 'Untuk pelajar, dengan level';

  @override
  String get book_dictionary_about_oxford => 'Untuk pelajar';

  @override
  String get book_dictionary_about_longman => 'Untuk pelajar';

  @override
  String get book_dictionary_about_google => 'Definisi singkat dan sinonim';

  @override
  String get book_dictionary_about_vocabulary =>
      'Dijelaskan dengan kata sederhana';

  @override
  String get book_dictionary_en => 'Kamus untuk bahasa Inggris';

  @override
  String get book_dictionary_zh => 'Kamus untuk bahasa Tionghoa';

  @override
  String get book_dictionaries => 'Kamus';

  @override
  String get book_dictionary_other => 'Kamus untuk bahasa lain';

  @override
  String get book_dictionaries_order_note =>
      'Kamus aktif pertama yang menjawab. Jika tidak punya entri atau tidak bisa dijangkau, yang lain menggantikan, sesuai urutan ini.';

  @override
  String get book_offline_state_missing => 'Belum diunduh';

  @override
  String get book_lookup_card_settings => 'Kartu';

  @override
  String book_lookup_not_in(String dictionary, String other) {
    return 'Tidak ada di $dictionary. Dari $other:';
  }

  @override
  String book_lookup_from(String why, String dictionary) {
    return '$why Dari $dictionary:';
  }

  @override
  String book_lookup_no_answer(String dictionaries) {
    return 'Tidak ada jawaban dari $dictionaries.';
  }

  @override
  String get book_lookup_none_on => 'Semua kamus untuk kata ini nonaktif.';

  @override
  String get book_lookup_did_you_mean => 'Maksud Anda:';

  @override
  String get book_dictionary_about_apple =>
      'Kamus Apple, diaktifkan di Pengaturan iOS';

  @override
  String get book_dictionary_about_guifan =>
      'Tionghoa baku, dengan bahasa Inggris';

  @override
  String get book_dictionary_about_moedict =>
      'Kamus Taiwan, termasuk kata lama';

  @override
  String get book_dictionary_about_hanying => 'Dwibahasa';

  @override
  String get book_dictionary_about_cedict =>
      'Offline, dwibahasa · CC-CEDICT (CC BY-SA 4.0)';

  @override
  String get book_dictionary_about_baike => 'Ensiklopedia';

  @override
  String get book_dictionary_about_wiktionary => 'Gratis, banyak bahasa';

  @override
  String get book_lookup_google => 'Cari di Google';

  @override
  String get book_translator_apple => 'Terjemahan Apple';

  @override
  String get book_translator_ai => 'Model AI';

  @override
  String get book_translator_about_google => 'Gratis, tanpa kunci';

  @override
  String get book_translator_about_apple =>
      'Di iPhone ini: teks tidak keluar dari perangkat';

  @override
  String get book_translator_about_deepl =>
      'Kunci API DeepL Anda; paket gratis memberi 500.000 karakter per bulan';

  @override
  String get book_translator_about_azure =>
      'Kunci Azure Translator Anda; paket gratis memberi 2 juta karakter per bulan';

  @override
  String get book_translator_about_ai =>
      'Layanan yang dipakai Tanya AI; juga menjelaskan arti kata di sini';

  @override
  String get book_translator_key => 'Kunci';

  @override
  String get book_translator_region => 'Wilayah';

  @override
  String get book_translator_url => 'Alamat API';

  @override
  String get book_translator_model => 'Model';

  @override
  String get book_translator_keys_stay =>
      'Kunci disimpan di penyimpanan aman perangkat ini. Tidak disinkronkan, dan hanya cadangan berkata sandi yang bisa membawanya.';

  @override
  String get book_translator_show_key => 'Tampilkan kunci';

  @override
  String get book_translator_hide_key => 'Sembunyikan kunci';

  @override
  String get book_translator_key_failed =>
      'Tidak bisa menyimpan kunci di perangkat ini. Kunci berlaku sampai aplikasi ditutup.';

  @override
  String get book_form_possessive => 'bentuk posesif';

  @override
  String get book_form_plural => 'bentuk jamak';

  @override
  String get book_form_past => 'bentuk lampau';

  @override
  String get book_form_past_participle => 'past participle';

  @override
  String get book_form_ing => 'present participle';

  @override
  String get book_form_third => 'orang ketiga tunggal';

  @override
  String get book_form_comparative => 'bentuk komparatif';

  @override
  String get book_form_superlative => 'bentuk superlatif';

  @override
  String book_form_of(String kinds, String base) {
    return '$kinds dari $base';
  }

  @override
  String book_form_of_unknown(String base) {
    return 'Bentuk dari $base';
  }

  @override
  String get book_lookup_more => 'Selengkapnya';

  @override
  String get book_lookup_less => 'Ringkas';

  @override
  String get book_offline_dictionary => 'Kamus offline';

  @override
  String book_offline_delete_msg(String size) {
    return 'Hapus kamus offline? Harus diunduh lagi untuk memakainya ($size).';
  }

  @override
  String get book_offline_delete_failed => 'Tidak bisa menghapus kamus.';

  @override
  String book_offline_download(String size) {
    return 'Unduh ($size)';
  }

  @override
  String book_offline_downloading(int percent) {
    return 'Mengunduh… $percent%';
  }

  @override
  String get book_offline_failed => 'Tidak bisa mengunduh kamus.';

  @override
  String get book_auto_slower => 'Lebih lambat';

  @override
  String get book_auto_faster => 'Lebih cepat';

  @override
  String book_auto_wpm(int words) {
    return '$words kata/mnt';
  }

  @override
  String get book_translate_paragraphs => 'Terjemahan di bawah paragraf';

  @override
  String get book_translate_paragraphs_about =>
      'Dengan penerjemah yang dipilih untuk cari kata';

  @override
  String get book_search_all_chapters => 'Cari di semua bab';

  @override
  String get book_search_opened_only =>
      'Hanya bab yang diunduh atau sudah dibuka yang dicari; sisanya diambil dari sumber';

  @override
  String get book_pictures => 'Gambar';

  @override
  String book_picture_number(int number) {
    return 'Gambar $number';
  }

  @override
  String get book_no_pictures => 'Tidak ada gambar di buku ini.';

  @override
  String get book_no_pictures_opened =>
      'Tidak ada gambar di bab yang sudah dibuka.';

  @override
  String get book_pictures_all_chapters => 'Cari di semua bab';

  @override
  String get book_pictures_opened_only =>
      'Hanya bab yang sudah dibuka yang diperiksa; sisanya diambil dari sumber';

  @override
  String get book_show_in_book => 'Tampilkan di buku';

  @override
  String get vocabulary => 'Kosakata';

  @override
  String get vocabulary_empty =>
      'Kata yang Anda simpan dari kartu cari kata di buku muncul di sini.';

  @override
  String get vocabulary_go_to_place => 'Buka tempatnya';

  @override
  String get vocabulary_book_gone =>
      'Buku itu tidak lagi ada di perpustakaan Anda.';

  @override
  String get vocabulary_all_books => 'Semua buku';

  @override
  String get vocabulary_review => 'Tinjau';

  @override
  String vocabulary_review_today(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kata hari ini',
    );
    return '$_temp0';
  }

  @override
  String get vocabulary_review_nothing => 'Tidak ada yang perlu ditinjau';

  @override
  String vocabulary_review_waits(String when) {
    return 'Tidak ada yang perlu ditinjau · berikutnya $when';
  }

  @override
  String vocabulary_review_next(String when) {
    return 'Berikutnya $when';
  }

  @override
  String get vocabulary_when_later => 'nanti hari ini';

  @override
  String get vocabulary_when_tomorrow => 'besok';

  @override
  String vocabulary_when_day(String day) {
    return 'pada $day';
  }

  @override
  String vocabulary_review_left(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tersisa hari ini',
    );
    return '$_temp0';
  }

  @override
  String get vocabulary_review_show => 'Tampilkan jawaban';

  @override
  String get review_again => 'Ulangi';

  @override
  String get review_hard => 'Sulit';

  @override
  String get review_good => 'Baik';

  @override
  String get review_easy => 'Mudah';

  @override
  String review_days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hari',
    );
    return '$_temp0';
  }

  @override
  String get vocabulary_review_done => 'Selesai untuk hari ini';

  @override
  String vocabulary_review_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kata ditinjau',
    );
    return '$_temp0';
  }

  @override
  String get vocabulary_review_more => 'Sepuluh lagi';

  @override
  String get anki_add => 'Tambahkan ke Anki';

  @override
  String get anki_export => 'Ekspor untuk Anki';

  @override
  String get anki_added => 'Ditambahkan ke Anki';

  @override
  String anki_send(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Kirim $count kata baru',
    );
    return '$_temp0';
  }

  @override
  String anki_sent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kata dikirim ke Anki',
    );
    return '$_temp0';
  }

  @override
  String get anki_updated => 'Diperbarui di Anki';

  @override
  String get anki_connect_missing =>
      'Buka Anki dengan add-on AnkiConnect untuk menambah kartu.';

  @override
  String get anki_mobile_missing => 'Pasang AnkiMobile untuk menambah kartu.';

  @override
  String anki_failed(String error) {
    return 'Anki tidak menerima kartu: $error';
  }

  @override
  String get anki_settings => 'Kartu Anki';

  @override
  String get anki_button => 'Kartu sekali ketuk';

  @override
  String get anki_button_info =>
      'Tombol di kartu kata langsung menambahkannya ke Anki';

  @override
  String get anki_word_audio => 'Audio kata';

  @override
  String get anki_picture => 'Gambar';

  @override
  String get anki_deck => 'Dek';

  @override
  String get anki_note_type => 'Jenis catatan';

  @override
  String get anki_front_field => 'Kolom depan';

  @override
  String get anki_back_field => 'Kolom belakang';

  @override
  String get anki_profile => 'Profil AnkiMobile (opsional)';

  @override
  String local_scan_failed(String error) {
    return 'Tidak bisa membaca folder buku Anda: $error';
  }

  @override
  String library_save_failed(String reason) {
    return 'Tidak bisa menyimpan perpustakaan Anda: $reason';
  }

  @override
  String local_icloud_waiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count buku masih di iCloud: bab-babnya masuk lewat Wi-Fi, atau saat Anda membukanya',
      one: '1 buku masih di iCloud: bab-babnya masuk lewat Wi-Fi, atau saat Anda membukanya',
    );
    return '$_temp0';
  }

  @override
  String local_books_unreadable(String names) {
    return 'Tidak bisa membaca $names: rusak, atau dikunci DRM';
  }

  @override
  String local_folders_unreachable(String names) {
    return 'Tidak bisa membuka $names: foldernya mungkin sudah pindah, atau akses drive atau iCloud-nya hilang';
  }

  @override
  String local_folder_unreachable(String names) {
    return 'Tidak bisa membuka $names: folder tidak lagi bisa diakses. Pilih lagi.';
  }

  @override
  String get book_note_hint => 'Tambahkan catatan';

  @override
  String get book_finished => 'Anda sudah sampai di akhir';

  @override
  String book_next(String name) {
    return 'Berikutnya: $name';
  }

  @override
  String get book_theme_auto => 'Otomatis';

  @override
  String get book_theme_white => 'Putih';

  @override
  String get book_theme_paper => 'Kertas';

  @override
  String get book_theme_calm => 'Tenang';

  @override
  String get book_theme_focus => 'Fokus';

  @override
  String get book_theme_quiet => 'Senyap';

  @override
  String get book_theme_night => 'Malam';

  @override
  String get book_theme_custom => 'Kustom';

  @override
  String get book_font => 'Font';

  @override
  String get book_font_original => 'Asli';

  @override
  String get book_font_zh => 'Font untuk buku Tionghoa';

  @override
  String book_font_delete_msg(String size) {
    return 'Hapus font ini? Harus diunduh lagi untuk memakainya ($size).';
  }

  @override
  String get book_font_failed => 'Tidak bisa mengunduh font.';

  @override
  String get book_view => 'Tampilan';

  @override
  String get book_view_books => 'Tampilan buku';

  @override
  String get book_view_web => 'Tampilan novel web';

  @override
  String get book_view_pages => 'Halaman';

  @override
  String get book_view_scroll => 'Gulir';

  @override
  String get book_stop_at_chapter_ends => 'Berhenti di akhir bab';

  @override
  String get book_page_turn => 'Balik halaman';

  @override
  String get book_turn_slide => 'Geser';

  @override
  String get book_turn_curl => 'Lipat';

  @override
  String get book_turn_fade => 'Pudar';

  @override
  String get book_turn_none => 'Tidak ada';

  @override
  String get book_two_pages => 'Dua halaman berdampingan saat lebar';

  @override
  String get book_taps => 'Ketukan';

  @override
  String get book_taps_margins => 'Tepi membalik';

  @override
  String get book_taps_forward => 'Kedua sisi maju';

  @override
  String get book_taps_none => 'Kontrol saja';

  @override
  String get book_layout => 'Tata letak';

  @override
  String get book_line_spacing => 'Jarak baris';

  @override
  String get book_as_book => 'Ikut buku';

  @override
  String get book_margins => 'Margin';

  @override
  String get book_line_length => 'Panjang baris';

  @override
  String get book_character_spacing => 'Jarak huruf';

  @override
  String get book_word_spacing => 'Jarak kata';

  @override
  String get book_paragraphs => 'Paragraf';

  @override
  String get book_paragraphs_indent => 'Menjorok';

  @override
  String get book_paragraphs_spaced => 'Berjarak';

  @override
  String get book_justify => 'Rata kiri-kanan';

  @override
  String get book_hyphenate => 'Pemenggalan kata';

  @override
  String get book_bold => 'Teks tebal';

  @override
  String get book_publisher_styles => 'Desain buku';

  @override
  String get book_horizontal_text => 'Teks horizontal';

  @override
  String get book_vertical_text => 'Tulisan vertikal';

  @override
  String get book_marks => 'Tanda';

  @override
  String get book_no_marks =>
      'Belum ada yang ditandai. Ketuk bookmark di atas, atau pilih teks untuk menyorotnya.';

  @override
  String get book_no_notes =>
      'Belum ada catatan. Pilih teks untuk menambahkannya.';

  @override
  String book_note_line(String note) {
    return 'Catatan: $note';
  }

  @override
  String book_page_in_chapter(int page, int total) {
    return 'halaman $page dari $total';
  }

  @override
  String get book_other_buttons => 'Tombol lain';

  @override
  String get book_jump_title => 'Buka';

  @override
  String get book_jump_page => 'Halaman';

  @override
  String get book_jump_chapter => 'Bab';

  @override
  String get book_jump_percent => 'Persen';

  @override
  String get book_line_guide => 'Pemandu baris';

  @override
  String get book_status_line => 'Baris status';

  @override
  String get book_show_page => 'Nomor halaman';

  @override
  String get book_show_place => 'Nomor halaman atau bab';

  @override
  String get book_show_pages_left => 'Sisa halaman di bab';

  @override
  String get book_show_time_left => 'Sisa waktu di bab';

  @override
  String get book_show_percent => 'Persentase buku';

  @override
  String get book_read_aloud => 'Baca keras';

  @override
  String get book_nothing_to_read => 'Tidak ada yang bisa dibacakan di sini';

  @override
  String get book_sleep_timer => 'Pengatur waktu tidur';

  @override
  String book_sleep_in(int minutes) {
    return '$minutes mnt';
  }

  @override
  String get book_sleep_chapter_end => 'Akhir bab';

  @override
  String get sleep_episode_end => 'Akhir episode';

  @override
  String get sleep_timer_paused => 'Dijeda oleh pengatur waktu tidur';

  @override
  String sleep_timer_again(String length) {
    return 'Pengatur waktu tidur disetel lagi: $length';
  }

  @override
  String get sleep_time_left => 'Sisa waktu';

  @override
  String get sleep_set_for => 'Disetel';

  @override
  String get sleep_stops_at => 'Berhenti pukul';

  @override
  String sleep_stops_at_time(String time) {
    return 'Berhenti pukul $time';
  }

  @override
  String get sleep_or_at_end => 'Atau berhenti di akhir';

  @override
  String get sleep_this_chapter => 'bab ini';

  @override
  String get sleep_this_file => 'file ini';

  @override
  String get sleep_this_episode => 'episode ini';

  @override
  String get sleep_the_book => 'buku';

  @override
  String get sleep_whole_book => 'seluruh buku';

  @override
  String sleep_in(String time) {
    return 'dalam $time';
  }

  @override
  String get tts_back_to_voice => 'Kembali ke teks yang dibacakan';

  @override
  String get tts_voice_automatic => 'Otomatis';

  @override
  String get tts_voice_system => 'Suara sistem';

  @override
  String get book_voice => 'Suara';

  @override
  String get book_voice_premium => 'Premium';

  @override
  String get book_voice_enhanced => 'Ditingkatkan';

  @override
  String get book_voice_download => 'Dapatkan suara Apple yang lebih baik';

  @override
  String get book_voice_download_how =>
      'Keluar dari Tabiyomi dan buka Pengaturan milik iOS (roda gigi abu-abu), lalu Aksesibilitas › Baca & Ucapkan › Suara. Pilih bahasa dan unduh suara bertanda Ditingkatkan atau Premium. Setelah itu suara muncul di sini.';

  @override
  String get speech_rules => 'Aturan pengucapan';

  @override
  String get speech_rules_empty =>
      'Aturan mengganti nama, kata, atau cara baca dengan bunyi yang seharusnya, sebelum dibacakan suara apa pun.';

  @override
  String get speech_rule_add => 'Tambah aturan';

  @override
  String get speech_rule_edit => 'Edit aturan';

  @override
  String get speech_rule_find => 'Cari';

  @override
  String get speech_rule_replace => 'Ucapkan sebagai';

  @override
  String get speech_rule_regex => 'Ekspresi reguler';

  @override
  String get speech_rule_sample => 'Kalimat contoh';

  @override
  String get speech_rule_silent => 'Tidak diucapkan';

  @override
  String speech_rule_sounds(String text) {
    return 'Diucapkan: $text';
  }

  @override
  String get speech_rule_deleted => 'Aturan dihapus';

  @override
  String get removed_from_library => 'Dikeluarkan dari perpustakaan';

  @override
  String titles_removed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count judul dikeluarkan dari perpustakaan',
      one: '1 judul dikeluarkan dari perpustakaan',
    );
    return '$_temp0';
  }

  @override
  String get removed_with_imported_files =>
      'Dikeluarkan dari perpustakaan, termasuk file yang diimpor';

  @override
  String titles_marked_read(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count judul ditandai sudah dibaca',
      one: '1 judul ditandai sudah dibaca',
    );
    return '$_temp0';
  }

  @override
  String titles_marked_unread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count judul ditandai belum dibaca',
      one: '1 judul ditandai belum dibaca',
    );
    return '$_temp0';
  }

  @override
  String get empty_category => 'Belum ada apa pun di kategori ini';

  @override
  String get empty_category_hint =>
      'Tahan sebuah judul di perpustakaan untuk memilihnya, lalu atur kategorinya.';

  @override
  String library_update_found(int chapters, int titles) {
    String _temp0 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titles judul',
      one: '1 judul',
    );
    String _temp1 = intl.Intl.pluralLogic(
      chapters,
      locale: localeName,
      other: '$chapters bab baru di $_temp0',
      one: '1 bab baru',
      zero: 'Tidak ada bab baru',
    );
    return '$_temp1';
  }

  @override
  String library_update_found_episodes(int chapters, int titles) {
    String _temp0 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titles judul',
      one: '1 judul',
    );
    String _temp1 = intl.Intl.pluralLogic(
      chapters,
      locale: localeName,
      other: '$chapters episode baru di $_temp0',
      one: '1 episode baru',
      zero: 'Tidak ada episode baru',
    );
    return '$_temp1';
  }

  @override
  String library_update_skipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count judul dilewati oleh pengaturan pembaruan Anda',
      one: '1 judul dilewati oleh pengaturan pembaruan Anda',
    );
    return '$_temp0';
  }

  @override
  String get update_errors_cleared => 'Galat pembaruan dihapus';

  @override
  String get scale_type_fill_screen => 'Isi layar';

  @override
  String get scale_type_shrink => 'Perkecil saja';

  @override
  String get danmaku_outline_thin => 'Tipis';

  @override
  String get danmaku_outline_thick => 'Tebal';

  @override
  String get danmaku_no_outline => 'Tanpa garis tepi';

  @override
  String get player_finding_video => 'Mencari video';

  @override
  String get player_other_servers => 'Coba server lain';

  @override
  String get player_release_to_cancel => 'Lepas untuk membatalkan';

  @override
  String get player_video_failed => 'Video ini tidak dimuat';

  @override
  String player_video_failed_from(String source) {
    return 'Video dari $source tidak dimuat';
  }

  @override
  String get danmaku_no_limit => 'Tanpa batas';

  @override
  String get danmaku_white => 'Semua putih';

  @override
  String get reload_chapter => 'Muat ulang bab';

  @override
  String get downloads_disk_full => 'Penyimpanan tidak cukup. Unduhan dijeda.';

  @override
  String n_chapters_queued_paused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bab dalam antrean. Unduhan dijeda.',
      one: '1 bab dalam antrean. Unduhan dijeda.',
    );
    return '$_temp0';
  }

  @override
  String n_episodes_queued_paused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count episode dalam antrean. Unduhan dijeda.',
      one: '1 episode dalam antrean. Unduhan dijeda.',
    );
    return '$_temp0';
  }

  @override
  String get last_backup => 'Cadangan terakhir';

  @override
  String replace_summary_current_kinds(Object manga, Object anime, num novels) {
    String _temp0 = intl.Intl.pluralLogic(
      novels,
      locale: localeName,
      other: '$novels novel',
      one: '1 novel',
    );
    return 'Di perpustakaan Anda sekarang: $manga manga, $anime anime, $_temp0.';
  }

  @override
  String get device_sync_leave_message =>
      'Tidak ada yang dihapus, di sini maupun di sana. Yang Anda hapus di sini sementara itu akan kembali jika perangkat ini bergabung lagi.';

  @override
  String get sync_between_devices => 'Antar perangkat Anda';

  @override
  String get sync_through_storage => 'Lewat penyimpanan milik Anda';

  @override
  String get sync_pair_with => 'Pasangkan dengan perangkat atau server';

  @override
  String get sync_pair_with_summary => 'Pindai kodenya atau tempel tautannya';

  @override
  String sync_let_others(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'komputer',
      'other': 'perangkat',
    });
    return 'Izinkan perangkat lain berpasangan dengan $_temp0 ini';
  }

  @override
  String get sync_let_others_summary =>
      'Ia menyimpan pustaka selama aplikasi terbuka';

  @override
  String get webdav_summary => 'Nextcloud, NAS, server Anda sendiri';

  @override
  String get webdav_address => 'Alamat';

  @override
  String get webdav_address_invalid => 'Ini bukan alamat';

  @override
  String get webdav_change => 'Ubah alamat';

  @override
  String get webdav_connect => 'Hubungkan';

  @override
  String sync_with_name(String name) {
    return 'Dengan $name';
  }

  @override
  String get sync_other_way => 'Sinkronkan dengan cara lain';

  @override
  String get sync_stop_storage_message =>
      'Tidak ada yang dihapus, di sini maupun di penyimpanan.';

  @override
  String get storage_away => 'Penyimpanan tidak dapat dijangkau';

  @override
  String get storage_away_help => 'Periksa koneksi dan alamatnya.';

  @override
  String get storage_certificate =>
      'Perangkat ini tidak memercayai sertifikatnya.';

  @override
  String get storage_sign_in => 'Nama atau kata sandi salah.';

  @override
  String get storage_forbidden =>
      'Akun ini tidak boleh menyimpan berkas di sana.';

  @override
  String get storage_not_found => 'Tidak ada apa-apa di alamat ini.';

  @override
  String get storage_not_webdav => 'Alamat ini tidak menjawab sebagai WebDAV.';

  @override
  String get storage_conflict =>
      'Penyimpanan tidak bisa menaruh berkas di sana. Periksa alamatnya.';

  @override
  String get storage_locked =>
      'Sebuah berkas di penyimpanan terkunci. Coba lagi nanti.';

  @override
  String get storage_full => 'Penyimpanan penuh.';

  @override
  String get storage_other => 'Penyimpanan menjawab dengan galat.';

  @override
  String storage_file_damaged(String device) {
    return 'Sebuah berkas dari $device di penyimpanan rusak dan dilewati.';
  }

  @override
  String storage_file_newer(String device) {
    return '$device memakai Tabiyomi yang lebih baru. Perbarui perangkat ini untuk menerima kirimannya.';
  }

  @override
  String get storage_device_unnamed => 'Perangkat lain';

  @override
  String get storage_devices_none =>
      'Belum ada perangkat yang menyinkronkan di sini';

  @override
  String get storage_forget_message =>
      'Berkasnya dihapus dari penyimpanan. Yang sudah disinkronkan tetap ada di perangkat Anda.';

  @override
  String sync_upload_storage_what(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'komputer',
      'other': 'perangkat',
    });
    return 'Perangkat lain mengambil alih pustaka $_temp0 ini';
  }

  @override
  String sync_download_storage_what(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'komputer',
      'other': 'perangkat',
    });
    return '$_temp0 ini mendapat semuanya dari perangkat lain';
  }

  @override
  String get sync_upload_storage_info =>
      'Data perangkat ini akan menimpa data perangkat lain untuk hal yang juga ada di sana. Tidak ada yang dihapus di sana.';

  @override
  String get sync_download_storage_info =>
      'Mengambil semuanya dari penyimpanan. Tidak ada yang dihapus di perangkat ini.';

  @override
  String get storage_forget_unnamed => 'Hapus perangkat lainnya?';

  @override
  String get download_video_quality => 'Kualitas video';

  @override
  String get download_video_quality_subtitle =>
      'Video mana yang diambil unduhan episode saat sumber menawarkan beberapa.';

  @override
  String get download_video_first => 'Yang pertama dari sumber';

  @override
  String get download_video_best => 'Terbaik';

  @override
  String get download_video_smallest => 'Terkecil';

  @override
  String get keep_screen_on_while_downloading =>
      'Layar tetap menyala saat mengunduh';

  @override
  String get keep_screen_on_while_downloading_subtitle =>
      'Mulai iOS 26, unduhan yang Anda mulai tetap berjalan saat layar terkunci; yang lain segera berhenti';

  @override
  String get default_category => 'Kategori default';

  @override
  String get default_category_description =>
      'Tempat judul saat ditambahkan ke perpustakaan';

  @override
  String get default_category_ask => 'Selalu tanya';

  @override
  String get default_category_none => 'Tanpa kategori';

  @override
  String added_to_category(String name) {
    return 'Ditambahkan ke $name';
  }

  @override
  String get change => 'Ubah';

  @override
  String get mark_all_as_read => 'Tandai semua sudah dibaca';

  @override
  String get marked_as_read => 'Ditandai sudah dibaca';

  @override
  String import_mode_message_kinds(String kinds) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'manga',
      'anime': 'anime',
      'other': 'manga dan anime',
    });
    return 'Gabungkan cadangan ini ke perpustakaan, atau ganti $_temp0 Anda dengannya.';
  }

  @override
  String import_mode_replace_subtitle_kinds(String kinds) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'manga',
      'anime': 'anime',
      'other': 'manga dan anime',
    });
    return 'Menghapus $_temp0 Anda dan menaruh milik cadangan ini sebagai gantinya. Yang lain tetap.';
  }

  @override
  String replace_summary_title_kinds(String kinds) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'manga',
      'anime': 'anime',
      'other': 'manga dan anime',
    });
    return 'Siap mengganti $_temp0 Anda';
  }

  @override
  String replace_summary_message_kinds(
    String kinds,
    int currentCount,
    int backupCount,
  ) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'manga',
      'anime': 'anime',
      'other': 'manga dan anime',
    });
    return 'Ini menghapus $_temp0 Anda ($currentCount seri) dan menggantinya dengan $backupCount seri dari cadangan ini. Yang lain tetap, termasuk buku lokal. Hanya bisa dibatalkan dengan mengembalikan perubahan ini.';
  }

  @override
  String replace_result_message_kinds(String kinds, int count) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'manga',
      'anime': 'anime',
      'other': 'manga dan anime',
    });
    return 'Mengganti $_temp0 Anda dengan $count seri dari cadangan.';
  }

  @override
  String get skip_intro_length => 'Durasi lompatan';

  @override
  String get danmaku_delay => 'Jeda komentar';

  @override
  String get danmaku_delay_hint =>
      'Untuk komentar yang muncul terlalu cepat (+) atau terlambat (-). Disimpan untuk seri ini.';

  @override
  String get fullscreen_phone_info =>
      'Menyembunyikan jam dan baterai saat membaca.';

  @override
  String get restore_kotatsu_warning =>
      'Ini mengganti manga beserta kategorinya dengan yang ada di cadangan. Anime, novel, dan buku lokal tetap. Bab dan progres membaca tidak ikut dibawa.';

  @override
  String restore_missing_extensions(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sumber belum terpasang: $names',
    );
    return '$_temp0';
  }

  @override
  String get ask_ai => 'Tanya AI';

  @override
  String get ask_grammar => 'Tata bahasa';

  @override
  String get ask_simpler => 'Lebih mudah';

  @override
  String get ask_background => 'Latar belakang';

  @override
  String get ask_field_hint => 'Ajukan pertanyaan sendiri';

  @override
  String get ask_send => 'Kirim';

  @override
  String get ask_stop => 'Hentikan';

  @override
  String get ask_thinking => 'Berpikir…';

  @override
  String ask_asking(String service) {
    return 'Bertanya ke $service…';
  }

  @override
  String get ask_this_iphone => 'iPhone ini';

  @override
  String get ask_my_computer => 'Komputer saya';

  @override
  String get ask_other_address => 'Alamat lain';

  @override
  String ask_stood_in(String problem) {
    return '$problem iPhone ini yang menjawab sebagai gantinya.';
  }

  @override
  String get ask_settings => 'Pengaturan Tanya AI';

  @override
  String ask_fail_no_key(String service) {
    return '$service belum punya kunci.';
  }

  @override
  String ask_fail_incomplete(String service) {
    return '$service memerlukan alamat dan model.';
  }

  @override
  String ask_fail_key(String service) {
    return '$service tidak menerima kunci.';
  }

  @override
  String ask_fail_credit(String service) {
    return 'Kredit akun $service habis.';
  }

  @override
  String ask_limit_reached(String service) {
    return '$service telah mencapai batasnya.';
  }

  @override
  String ask_limit_of(String service, String what, String count) {
    String _temp0 = intl.Intl.selectLogic(what, {
      'tokens_minute': '$count token per menit',
      'tokens_day': '$count token per hari',
      'requests_day': '$count permintaan per hari',
      'other': '$count permintaan per menit',
    });
    return '$service memberi model ini $_temp0.';
  }

  @override
  String ask_limit_goes_on(int seconds) {
    return 'Berlanjut sendiri dalam $seconds dtk.';
  }

  @override
  String ask_limit_try_in(String time) {
    return 'Coba lagi dalam $time.';
  }

  @override
  String get ask_limit_try_later => 'Coba lagi nanti.';

  @override
  String get ask_other_model => 'Model lain';

  @override
  String get ask_other_translator => 'Penerjemah lain';

  @override
  String ask_fail_network(String service) {
    return '$service tidak bisa dijangkau. Periksa koneksi.';
  }

  @override
  String ask_fail_timeout(String service) {
    return '$service terlalu lama menjawab.';
  }

  @override
  String ask_fail_blocked(String service) {
    return '$service memblokir pertanyaan ini.';
  }

  @override
  String ask_fail_model(String service, String model) {
    return '$service tidak bisa menjawab dengan $model. Pilih model lain.';
  }

  @override
  String ask_fail_plan(String service, String model) {
    return '$model memerlukan akun $service berbayar. Pilih model lain.';
  }

  @override
  String ask_fail_access(String service, String model) {
    return 'Kunci $service Anda tidak boleh memakai $model. Pilih model lain.';
  }

  @override
  String ask_fail_too_long(String service) {
    return 'Ini terlalu panjang untuk $service. Coba pilihan yang lebih pendek.';
  }

  @override
  String ask_fail_server(String service) {
    return '$service sedang bermasalah. Coba lagi nanti.';
  }

  @override
  String ask_fail_empty(String service) {
    return '$service tidak mengirim jawaban.';
  }

  @override
  String get ask_fail_cut => 'Jawaban terpotong di batas panjangnya.';

  @override
  String get ask_stopped => 'Dihentikan.';

  @override
  String ask_fail_error(String service, String detail) {
    return '$service tidak bisa menjawab: $detail';
  }

  @override
  String get ask_device_off =>
      'Aktifkan Apple Intelligence di Pengaturan iPhone untuk memakai modelnya.';

  @override
  String get ask_device_downloading => 'iPhone masih mengunduh modelnya.';

  @override
  String get ask_device_ineligible =>
      'iPhone ini tidak bisa menjalankan model Apple.';

  @override
  String get ask_device_old => 'Model Apple memerlukan iOS 26.';

  @override
  String get ask_device_language =>
      'Model iPhone ini tidak bisa berbahasa ini.';

  @override
  String get ask_device_about =>
      'Gratis dan offline; tidak ada yang keluar dari iPhone';

  @override
  String get ask_keyless_note => 'Gratis tanpa kunci: 2 pertanyaan per menit.';

  @override
  String ask_sent(String service) {
    return '$service menerima teks yang dipilih, kalimat dan paragrafnya, judul dan penulis buku, serta pertanyaan Anda.';
  }

  @override
  String get ask_sent_device => 'Semuanya tetap di iPhone ini.';

  @override
  String get ask_sent_gemini =>
      'Google menerima teks yang dipilih, kalimat dan paragrafnya, judul dan penulis buku, serta pertanyaan Anda, dan dapat memakai apa yang dikirim kunci gratis untuk menyempurnakan produknya.';

  @override
  String get ask_sent_openrouter =>
      'OpenRouter meneruskan teks yang dipilih, kalimat dan paragrafnya, judul dan penulis buku, serta pertanyaan Anda ke perusahaan yang menjalankan modelnya.';

  @override
  String get ask_sent_ovh =>
      'OVHcloud menerima teks yang dipilih, kalimat dan paragrafnya, judul dan penulis buku, serta pertanyaan Anda. Mereka menyatakan tidak menyimpan satu pun.';

  @override
  String get ask_sent_own =>
      'Teks yang dipilih, kalimat dan paragrafnya, judul dan penulis buku, serta pertanyaan Anda dikirim ke alamat yang Anda ketik.';

  @override
  String get ask_none => 'Belum ada yang diatur';

  @override
  String get ask_group_paid => 'Berbayar';

  @override
  String get ask_group_own => 'Milik sendiri';

  @override
  String get ask_key_optional => 'Kunci (jika diminta)';

  @override
  String get ask_get_key => 'Dapatkan kunci';

  @override
  String get ask_choose_model => 'Pilih dari daftar layanan';

  @override
  String get ask_no_models => 'Tidak ada model yang terdaftar.';

  @override
  String get ask_models_works => 'Berfungsi';

  @override
  String get ask_models_untried => 'Belum diperiksa';

  @override
  String get ask_models_fail => 'Tidak berfungsi';

  @override
  String get ask_models_check => 'Periksa';

  @override
  String ask_models_check_all(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Periksa semua ($count)',
      one: 'Periksa',
    );
    return '$_temp0';
  }

  @override
  String ask_models_checking(int done, int total) {
    return 'Memeriksa, $done dari $total';
  }

  @override
  String get ask_models_patience => 'Batas waktu tiap jawaban';

  @override
  String get ask_models_patience_about =>
      'Model yang lebih lambat masuk ke “Tidak berfungsi”.';

  @override
  String get ask_models_check_about =>
      'Pemeriksaan mengajukan satu pertanyaan singkat ke tiap model.';

  @override
  String get ask_model_credit => 'Perlu kredit';

  @override
  String get ask_model_access => 'Tidak terbuka untuk kunci Anda';

  @override
  String get ask_model_unfit => 'Tidak menjawab pertanyaan';

  @override
  String get ask_model_free => 'Gratis';

  @override
  String ask_model_slow(int seconds) {
    return 'Lebih dari $seconds dtk';
  }

  @override
  String ask_model_seconds(String seconds) {
    return '$seconds dtk';
  }

  @override
  String ask_model_over(int seconds) {
    return 'lebih dari $seconds dtk';
  }

  @override
  String ask_model_score(int score) {
    return '$score dari 100';
  }

  @override
  String ask_model_score_about(int score) {
    return '≈$score dari 100';
  }

  @override
  String get ask_sort_both => 'Terbaik';

  @override
  String get ask_sort_fast => 'Tercepat';

  @override
  String get ask_sort_smart => 'Terpintar';

  @override
  String get ask_scores_from =>
      'Terpintar: dari 100 model, berapa yang dikalahkannya dalam pemungutan suara buta Arena. ≈ dihitung dari umur dan harganya.';

  @override
  String ask_thinking_for(String model, int seconds) {
    return '$model sudah berpikir selama $seconds dtk.';
  }

  @override
  String get ask_testing => 'Menguji…';

  @override
  String get ask_answer_in => 'Jawab dalam';

  @override
  String get ask_save_note => 'Simpan sebagai catatan kata';

  @override
  String get ask_note_saved => 'Disimpan ke catatan kata';

  @override
  String book_lookup_all_senses(int count) {
    return 'Tampilkan semua $count arti';
  }

  @override
  String get book_lookup_examples => 'Contoh';

  @override
  String get book_lookup_has_none => 'tidak ada entri';

  @override
  String get book_lookup_no_reply => 'tidak menjawab';

  @override
  String get book_lookup_arrange => 'Atur urutan kamus…';

  @override
  String get book_lookup_wants_key => 'perlu kunci';

  @override
  String get book_lookup_keys_languages => 'Kunci dan bahasa…';

  @override
  String get ask_meaning => 'Arti di sini';

  @override
  String get ask_examples => 'Contoh';

  @override
  String ask_about(String text) {
    return 'Tanya tentang “$text”';
  }

  @override
  String get ask_again => 'Tanya lagi';

  @override
  String get ask_listen => 'Dengarkan';

  @override
  String get ask_device_stand_in =>
      'Gunakan iPhone ini saat layanan tidak menjawab';

  @override
  String get ask_who => 'Siapa yang menjawab?';

  @override
  String get ask_own_key => 'Dengan kunci sendiri';

  @override
  String get ask_own_key_about =>
      'Gemini dan Groq gratis, atau ChatGPT, Claude, DeepSeek…';

  @override
  String get ask_add_or_change => 'Tambah atau ubah…';

  @override
  String get ask_who_answers => 'Yang menjawab';

  @override
  String get ask_ready => 'Siap';

  @override
  String get ask_not_ready => 'Perlu kunci';

  @override
  String get ask_add_service => 'Tambah layanan';

  @override
  String get ask_add_service_about =>
      'Yang gratis, berbayar, komputer Anda sendiri';

  @override
  String get ask_answers => 'Jawaban';

  @override
  String get ask_language => 'Bahasa';

  @override
  String get ask_language_app => 'Aplikasi';

  @override
  String get ask_language_book => 'Buku';

  @override
  String get ask_length => 'Panjang';

  @override
  String get ask_length_short => 'Pendek';

  @override
  String get ask_length_long => 'Lebih panjang';

  @override
  String get ask_at_once => 'Langsung tanyakan artinya';

  @override
  String get ask_at_once_about => 'Begitu Tanya AI dibuka';

  @override
  String get ask_questions_on_card => 'Pertanyaan di kartu';

  @override
  String get ask_own_question => 'Pertanyaan Anda sendiri';

  @override
  String get ask_own_question_hint => 'Dari mana asal kata ini?';

  @override
  String ask_use_service(String service) {
    return 'Pakai $service';
  }

  @override
  String ask_remove_service(String service) {
    return 'Hapus $service';
  }

  @override
  String get ask_suggested => 'Disarankan';

  @override
  String ask_works(String service, String seconds) {
    return 'Berfungsi. $service menjawab dalam $seconds dtk.';
  }

  @override
  String get ask_get_free_key => 'Dapatkan kunci gratis';

  @override
  String get ask_with_free_key => 'Dengan kunci gratis';

  @override
  String get ask_no_key_about => 'Tanpa kunci, 2 pertanyaan per menit';

  @override
  String get ask_group_free_all => 'Gratis';

  @override
  String get ask_translator_needs =>
      'Pilih layanan untuk menerjemahkan dengannya';

  @override
  String ask_removed(String service) {
    return '$service dihapus';
  }

  @override
  String get manga_reader => 'Pembaca manga';

  @override
  String get downloads_and_storage => 'Unduhan dan penyimpanan';

  @override
  String get backup_and_sync => 'Cadangan dan sinkronisasi';

  @override
  String get group_files_sources => 'File dan sumber';

  @override
  String get settings_tab_backup => 'Cadangan';

  @override
  String get settings_tab_pages => 'Halaman';

  @override
  String get settings_tab_controls => 'Kontrol';

  @override
  String get settings_tab_page => 'Halaman';

  @override
  String get settings_tab_controls_screen => 'Kontrol dan layar';

  @override
  String get settings_library_summary => 'Pembaruan, kategori';

  @override
  String get settings_backup_summary =>
      'Cadangan, sinkronisasi antar perangkat';

  @override
  String get settings_voice_per_language => 'Dipilih untuk tiap bahasa';

  @override
  String settings_needs_on(String name) {
    return 'Muncul saat “$name” aktif';
  }

  @override
  String settings_needs_off(String name) {
    return 'Muncul saat “$name” nonaktif';
  }

  @override
  String settings_needs_value(String name, String value) {
    return 'Muncul saat “$name” adalah “$value”';
  }

  @override
  String get settings_needs_dark => 'Muncul pada tema gelap';

  @override
  String get settings_needs_categories => 'Muncul setelah ada kategori';

  @override
  String get discard_changes => 'Buang perubahan?';

  @override
  String get discard => 'Buang';

  @override
  String get settings_needs_change =>
      'Muncul setelah ada perubahan perpustakaan yang bisa dibatalkan';

  @override
  String get flash_frequency => 'Frekuensi kedipan';

  @override
  String get flash_length => 'Durasi kedipan';

  @override
  String every_n_pages(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Tiap $n halaman',
      one: 'Tiap halaman',
    );
    return '$_temp0';
  }

  @override
  String n_milliseconds(int n) {
    return '$n md';
  }

  @override
  String get video_decoding => 'Dekode video';

  @override
  String get group_scripts => 'Skrip';

  @override
  String get subtitle_appearance => 'Tampilan subtitle';

  @override
  String chapter_numbered(int number) {
    return 'Bab $number';
  }

  @override
  String get add_files => 'Tambah file';

  @override
  String n_files(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n file',
      one: '1 file',
    );
    return '$_temp0';
  }

  @override
  String audio_time_left(String time) {
    return 'Sisa $time';
  }

  @override
  String get downloads_by_title_info =>
      'Lihat ruang yang dipakai tiap judul, dan hapus bab atau episode';

  @override
  String get free_space => 'Kosongkan ruang';

  @override
  String get delete_read_downloads => 'Hapus yang sudah dibaca dan ditonton';

  @override
  String n_downloads(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unduhan',
      one: '1 unduhan',
    );
    return '$_temp0';
  }

  @override
  String n_downloads_deleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unduhan dihapus',
      one: 'Unduhan dihapus',
    );
    return '$_temp0';
  }

  @override
  String get sort_largest_first => 'Terbesar dulu';

  @override
  String page_of(int page, int total) {
    return 'Halaman $page dari $total';
  }

  @override
  String get unfinished => 'Belum selesai';

  @override
  String get source_check_title => 'Periksa sumber saya';

  @override
  String get source_check_subtitle =>
      'Meminta halaman pertama dari tiap sumber terpasang';

  @override
  String get source_check_start => 'Periksa lagi';

  @override
  String get source_check_stop => 'Hentikan';

  @override
  String source_check_progress(int done, int total) {
    return 'Memeriksa: $done dari $total menjawab';
  }

  @override
  String source_check_last(String when) {
    return 'Terakhir diperiksa: $when';
  }

  @override
  String source_check_attention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sumber perlu perhatian',
      one: '1 sumber perlu perhatian',
      zero: 'Semua sumber yang menjawab berfungsi',
    );
    return '$_temp0';
  }

  @override
  String get source_check_waiting => 'Menunggu';

  @override
  String get source_check_asking => 'Memeriksa';

  @override
  String get source_check_unchecked => 'Belum diperiksa';

  @override
  String get source_check_works => 'Berfungsi';

  @override
  String source_check_slow(int seconds) {
    return 'Berfungsi, tetapi lambat ($seconds dtk)';
  }

  @override
  String get source_problem_empty => 'Menjawab tanpa judul';

  @override
  String get source_problem_browser => 'Perlu pemeriksaan di peramban';

  @override
  String get source_problem_refused => 'Situs menolak permintaan';

  @override
  String get source_problem_busy => 'Terlalu sering diminta: tunggu sebentar';

  @override
  String get source_problem_page_missing =>
      'Halaman tidak ditemukan: situs mungkin sudah pindah';

  @override
  String get source_problem_site_not_found => 'Alamat situs tidak ditemukan';

  @override
  String get source_problem_no_connection => 'Tidak bisa terhubung';

  @override
  String get source_problem_site_down => 'Situs sedang bermasalah';

  @override
  String get source_problem_timed_out => 'Tidak ada jawaban tepat waktu';

  @override
  String get source_problem_extension => 'Galat pada ekstensi';

  @override
  String get source_check_open_web => 'Buka di tampilan web';

  @override
  String get source_check_hide => 'Sembunyikan sumber';

  @override
  String source_hidden(String name) {
    return '$name disembunyikan. Filter di Jelajahi bisa menampilkannya lagi.';
  }

  @override
  String get sourceless_title => 'Judul tanpa sumber';

  @override
  String get sourceless_none => 'Semua judul di perpustakaan punya sumbernya';

  @override
  String sourceless_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count judul',
      one: '1 judul',
    );
    return '$_temp0';
  }

  @override
  String get sourceless_install => 'Pasang';

  @override
  String get sourceless_installing => 'Memasang';

  @override
  String get missing_sources_title => 'Perpustakaan Anda sudah kembali';

  @override
  String n_manga(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count manga',
    );
    return '$_temp0';
  }

  @override
  String n_anime(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count anime',
    );
    return '$_temp0';
  }

  @override
  String n_novels(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count novel',
    );
    return '$_temp0';
  }

  @override
  String need_n_sources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Perlu $count sumber untuk membukanya:',
    );
    return '$_temp0';
  }

  @override
  String install_n_sources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pasang $count sumber',
    );
    return '$_temp0';
  }

  @override
  String installing_n_of(int index, int count) {
    return 'Memasang $index dari $count';
  }

  @override
  String sources_installed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sumber terpasang',
    );
    return '$_temp0';
  }

  @override
  String install_named(String name) {
    return 'Pasang $name';
  }

  @override
  String extension_installed(String name) {
    return '$name terpasang';
  }

  @override
  String get open => 'Buka';

  @override
  String get later => 'Nanti';

  @override
  String missing_sources_unoffered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count judul memiliki sumber yang tidak disediakan repositori mana pun milik Anda. Lihat di “Judul tanpa sumber”.',
    );
    return '$_temp0';
  }

  @override
  String restored_one(Object first) {
    return '$first.';
  }

  @override
  String restored_two(Object first, Object second) {
    return '$first dan $second.';
  }

  @override
  String restored_three(Object first, Object second, Object third) {
    return '$first, $second, dan $third.';
  }

  @override
  String sources_need_repository(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count judul memerlukan sumbernya. Tambahkan repositori asalnya.',
    );
    return '$_temp0';
  }

  @override
  String missing_sources_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sumber belum ada.',
    );
    return '$_temp0';
  }

  @override
  String missing_sources_waiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count judul belum bisa dibuka.',
    );
    return '$_temp0';
  }

  @override
  String get creator_search_all => 'Cari di semua sumber';

  @override
  String get discover => 'Temukan';

  @override
  String get filter_languages => 'Saring bahasa';

  @override
  String get own_files => 'File sendiri';

  @override
  String sources_on_device(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'komputer',
      'other': 'perangkat',
    });
    return 'Di $_temp0 ini';
  }

  @override
  String get shelf_this_season => 'Musim ini';

  @override
  String get source_advice_browser =>
      'Buka di tampilan web, lewati pemeriksaannya, lalu coba lagi.';

  @override
  String site_check_title(String site) {
    return '$site ingin tahu bahwa Anda manusia';
  }

  @override
  String get site_check_advice =>
      'Lewati pemeriksaannya sekali, lalu halaman ini dimuat sendiri.';

  @override
  String get site_check_open => 'Buka pemeriksaan';

  @override
  String site_check_waiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count judul menunggunya',
    );
    return '$_temp0';
  }

  @override
  String get source_advice_refused =>
      'Buka di tampilan web: mungkin perlu pemeriksaan atau masuk akun.';

  @override
  String get source_advice_busy => 'Tunggu beberapa menit, lalu coba lagi.';

  @override
  String get source_advice_page_missing =>
      'Periksa alamat sumber di pengaturannya, atau perbarui ekstensi.';

  @override
  String get source_advice_site_not_found =>
      'Periksa koneksi Anda, dan alamat sumber di pengaturannya.';

  @override
  String get source_advice_no_connection =>
      'Periksa koneksi Anda, lalu coba lagi.';

  @override
  String get source_advice_site_down => 'Coba lagi nanti.';

  @override
  String get source_advice_timed_out =>
      'Coba lagi, atau buka di tampilan web untuk melihat apakah situsnya aktif.';

  @override
  String get source_advice_extension => 'Cari pembaruan ekstensinya.';

  @override
  String source_scrambles_pages(String name) {
    return '$name mengacak gambar halamannya dan memerlukan langkah yang tidak dijalankan aplikasi ini';
  }

  @override
  String source_pages_not_pictures(String name, String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'image': 'data gambar',
      'zip': 'entri ZIP',
      'other': 'teks',
    });
    return '$name mengembalikan halaman yang belum bisa ditampilkan aplikasi ini ($_temp0)';
  }

  @override
  String extension_server_answered(int status) {
    return 'Server ekstensi menjawab HTTP $status';
  }

  @override
  String extension_server_silent(int status) {
    return 'Server ekstensi tidak mengirim apa pun (HTTP $status). Pastikan server berjalan di Pengaturan > Jelajahi > Server ekstensi.';
  }

  @override
  String extension_server_unreadable(int status) {
    return 'Jawaban server ekstensi tidak dapat dibaca (HTTP $status)';
  }

  @override
  String get episode_details => 'Detail episode';

  @override
  String get web_episode_info => 'Judul dan gambar episode dari web';

  @override
  String get web_episode_info_info =>
      'Juga hari rilis, tanda filler, dan skor. Mengirim nama judul ke AniList dan AniZip, dan nama Tionghoa ke Bangumi.';

  @override
  String episode_airs(int number, String day, String time) {
    return 'Episode $number tayang $day, $time';
  }

  @override
  String episode_airs_today(int number, String time) {
    return 'Episode $number tayang hari ini, $time';
  }

  @override
  String episode_airs_tomorrow(int number, String time) {
    return 'Episode $number tayang besok, $time';
  }

  @override
  String chapter_expected(String day) {
    return 'Bab baru diperkirakan sekitar $day';
  }

  @override
  String get chapter_expected_today => 'Bab baru diperkirakan hari ini';

  @override
  String get chapter_expected_tomorrow => 'Bab baru diperkirakan besok';

  @override
  String next_release(String day) {
    return 'Rilis berikutnya: $day';
  }

  @override
  String get next_release_today => 'Rilis berikutnya: hari ini';

  @override
  String get next_release_tomorrow => 'Rilis berikutnya: besok';

  @override
  String episode_expected(String day) {
    return 'Episode baru diperkirakan sekitar $day';
  }

  @override
  String get episode_expected_today => 'Episode baru diperkirakan hari ini';

  @override
  String get episode_expected_tomorrow => 'Episode baru diperkirakan besok';

  @override
  String get blur_unwatched_pictures =>
      'Buramkan gambar episode yang belum ditonton';

  @override
  String get blur_unwatched_pictures_info => 'Episode berikutnya tetap jelas';

  @override
  String get stall_title => 'Pemuatan lama';

  @override
  String get no_internet => 'Tidak ada internet';

  @override
  String get lock_stream_ended => 'Streaming terputus';

  @override
  String get lock_file_gone => 'Berkasnya sudah tidak ada';

  @override
  String get lock_sound_taken => 'Aplikasi lain mengambil suara';

  @override
  String try_server(String server) {
    return 'Coba $server';
  }

  @override
  String get keep_waiting => 'Tetap tunggu';

  @override
  String get load_again => 'Muat lagi';

  @override
  String get reader_translate_page => 'Terjemahkan halaman';

  @override
  String get reader_show_original => 'Tampilkan aslinya';

  @override
  String get reader_translating => 'Menerjemahkan…';

  @override
  String get reader_reading_page => 'Membaca halaman';

  @override
  String reader_words_unread(String name) {
    return '$name tidak dapat membaca halaman.';
  }

  @override
  String get reader_load_page_again => 'Muat ulang halaman ini';

  @override
  String get reader_load_again_failed =>
      'Halaman ini tidak dapat dimuat ulang.';

  @override
  String get reader_go_to_page => 'Ke halaman';

  @override
  String get torrent_waiting => 'Menunggu torrent';

  @override
  String torrent_peers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n peer',
      one: '1 peer',
      zero: 'Belum ada peer',
    );
    return '$_temp0';
  }

  @override
  String torrent_downloaded(int percent) {
    return '$percent% terunduh';
  }

  @override
  String get torrent_no_peers =>
      'Tidak ada peer yang menjawab untuk torrent ini';

  @override
  String get scrub_pictures => 'Gambar saat menggeser garis waktu';

  @override
  String get scrub_pictures_info =>
      'Menampilkan bingkai yang Anda tuju di garis waktu; memuat sedikit lebih banyak dari streaming';

  @override
  String get skip_stream_ads => 'Lewati iklan dalam streaming';

  @override
  String get skip_stream_ads_info =>
      'Membuang iklan yang disisipkan ke video, saat memutar dan mengunduh';

  @override
  String subtitle_key_refused(String source) {
    return '$source: kunci ditolak';
  }

  @override
  String subtitle_limit_reached(String source) {
    return '$source: batas tercapai';
  }

  @override
  String subtitle_no_answer(String source) {
    return '$source: tidak ada jawaban';
  }

  @override
  String subtitle_unreachable(String source) {
    return '$source: tidak dapat dihubungi';
  }

  @override
  String subtitle_refused(String source) {
    return '$source: ditolak';
  }

  @override
  String get subtitle_broken => 'Tidak bisa dibuka';

  @override
  String get subtitle_fragment => 'Hanya beberapa baris';

  @override
  String get subtitle_other_language => 'Dalam bahasa lain';

  @override
  String subtitle_loaded(String source) {
    return 'Subtitle dimuat: $source';
  }

  @override
  String get cast => 'Transmisikan ke TV';

  @override
  String get cast_searching => 'Mencari TV…';

  @override
  String get cast_none_found =>
      'Chromecast atau Google TV tidak ditemukan. TV harus berada di jaringan Wi-Fi yang sama.';

  @override
  String get cast_local_network =>
      'Tabiyomi juga memerlukan Jaringan Lokal aktif di Pengaturan.';

  @override
  String get cast_airplay => 'AirPlay';

  @override
  String get cast_airplay_hint => 'Pilih Apple TV atau TV AirPlay';

  @override
  String cast_airplay_play(String device) {
    return 'Putar video di $device';
  }

  @override
  String cast_connecting(String device) {
    return 'Menghubungkan ke $device…';
  }

  @override
  String cast_reconnecting(String device) {
    return 'Menghubungkan kembali ke $device…';
  }

  @override
  String cast_loading(String device) {
    return 'Memuat di $device…';
  }

  @override
  String cast_playing_on(String device) {
    return 'Diputar di $device';
  }

  @override
  String get cast_stop => 'Hentikan transmisi';

  @override
  String get cast_volume => 'Volume TV';

  @override
  String get cast_torrent => 'Torrent tidak bisa diputar di TV.';

  @override
  String get cast_separate_audio =>
      'Suara ini file terpisah yang tidak bisa diputar TV bersama videonya. Pilih suara bawaan video untuk mentransmisikan.';

  @override
  String cast_format(String device, String format) {
    return '$device tidak bisa memutar video $format.';
  }

  @override
  String cast_format_sound(String device, String format) {
    return '$device tidak bisa memutar suara $format.';
  }

  @override
  String cast_unreachable(String device) {
    return 'Tidak bisa terhubung ke $device';
  }

  @override
  String cast_unplayable(String device) {
    return '$device tidak bisa memutar video ini';
  }

  @override
  String cast_lost(String device) {
    return 'Koneksi ke $device terputus. Mungkin masih memutar.';
  }

  @override
  String cast_ended(String device) {
    return 'Transmisi ke $device berakhir';
  }

  @override
  String cast_sound_only(String device) {
    return '$device hanya memutar suara';
  }

  @override
  String get cast_no_network =>
      'Hubungkan ke jaringan Wi-Fi untuk mentransmisikan';

  @override
  String get backup_copy_to_sync =>
      'Salin cadangan otomatis ke komputer sinkronisasi';

  @override
  String get backup_copy_never => 'Belum ada cadangan yang disalin';

  @override
  String backup_copy_last(String when, String size) {
    return 'Salinan terakhir: $when · $size';
  }

  @override
  String backup_copy_too_large(String size) {
    return 'Cadangan terakhir terlalu besar untuk komputer sinkronisasi (batas $size)';
  }

  @override
  String get backup_copy_update_host =>
      'Perbarui komputer sinkronisasi agar bisa menyimpan cadangan di sana';

  @override
  String get backup_copy_needs_auto => 'Cadangan otomatis nonaktif';

  @override
  String get settings_needs_sync_computer =>
      'Muncul saat dipasangkan dengan komputer sinkronisasi';

  @override
  String get settings_needs_paired =>
      'Muncul setelah perangkat ini dipasangkan';

  @override
  String get sync_backups_title => 'Di komputer sinkronisasi';

  @override
  String get sync_backups_loading => 'Mencari cadangan…';

  @override
  String get sync_backups_none => 'Belum ada cadangan di sana';

  @override
  String get sync_backups_unreachable =>
      'Tidak bisa menjangkau komputer sinkronisasi';

  @override
  String sync_backups_this_device(String name) {
    return '$name (perangkat ini)';
  }

  @override
  String get sync_backups_downloading => 'Mengunduh cadangan';

  @override
  String sync_backups_download_progress(String done, String total) {
    return '$done dari $total';
  }

  @override
  String sync_backups_download_failed(String error) {
    return 'Tidak bisa mengunduh cadangan: $error';
  }

  @override
  String get sync_backups_gone =>
      'Cadangan itu sudah tidak ada di komputer sinkronisasi';

  @override
  String get device_sync_backups_section => 'Cadangan yang disimpan di sini';

  @override
  String get device_sync_backups_info =>
      'Perangkat yang dipasangkan menyalin cadangan otomatis terbarunya ke sini. Lima terakhir dari tiap perangkat disimpan.';

  @override
  String get device_sync_backup_delete_title => 'Hapus cadangan ini?';

  @override
  String device_sync_backup_delete_message(
    String name,
    String when,
    String device,
  ) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'komputer',
      'other': 'perangkat',
    });
    return 'Salinan cadangan $name ($when) dihapus dari $_temp0 ini.';
  }

  @override
  String get notify_new_chapters => 'Beri tahu bab baru';

  @override
  String notify_new_chapters_subtitle(String system) {
    return 'Memeriksa beberapa kali sehari, saat $system mengizinkan, dan mengirim satu notifikasi senyap untuk bab dan episode baru.';
  }

  @override
  String notify_new_chapters_refused(String system) {
    return 'Notifikasi Tabiyomi nonaktif. Izinkan di Pengaturan $system, pada bagian Tabiyomi.';
  }

  @override
  String get notify_new_chapters_no_refresh =>
      'Penyegaran App di Latar Belakang nonaktif di Pengaturan iOS, jadi tidak ada yang diperiksa saat aplikasi ditutup.';

  @override
  String get notify_new_chapters_restricted =>
      'Android membatasi penggunaan baterai Tabiyomi, jadi tidak ada yang diperiksa saat aplikasi ditutup.';

  @override
  String get open_settings => 'Buka Pengaturan';

  @override
  String get turn_on => 'Aktifkan';

  @override
  String get not_now => 'Jangan sekarang';

  @override
  String get new_chapters_title => 'Bab baru';

  @override
  String get new_episodes_title => 'Episode baru';

  @override
  String get new_chapters_and_episodes_title => 'Bab dan episode baru';

  @override
  String new_in_n_titles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Di $count judul',
      one: 'Di 1 judul',
    );
    return '$_temp0';
  }

  @override
  String get mute_title_notifications => 'Matikan notifikasi judul ini';

  @override
  String get unmute_title_notifications => 'Aktifkan notifikasi judul ini';

  @override
  String tv_hidden_categories(String all) {
    return 'Semua judul ada di kategori tersembunyi.\nTahan OK pada “$all” untuk menampilkan salah satunya.';
  }

  @override
  String get tv_no_match => 'Tidak ada anime yang cocok';

  @override
  String tv_no_match_in(String category) {
    return 'Tidak ada anime yang cocok di “$category”';
  }

  @override
  String get tv_filters_match_none =>
      'Tidak ada anime yang cocok dengan filter saat ini.\nUbah filter lewat tombol di samping pencarian.';

  @override
  String get recently_added => 'Baru ditambahkan';

  @override
  String get tv_category_empty =>
      'Belum ada anime di kategori ini.\nTambahkan judul ke sini dari halaman detail judul.';

  @override
  String tv_resume_at(String time) {
    return 'dari $time';
  }

  @override
  String tv_new_count(int count) {
    return '$count baru';
  }

  @override
  String get decoder_auto_hardware => 'Otomatis (perangkat keras)';

  @override
  String get decoder_software => 'Perangkat lunak (tanpa perangkat keras)';

  @override
  String source_has_episode(String number) {
    return 'Ada episode $number';
  }

  @override
  String get source_not_there => 'Tidak ada';

  @override
  String get source_no_answer => 'Tidak menjawab';

  @override
  String get source_playing_now => 'Sedang diputar';

  @override
  String back_to_source(String source) {
    return 'Kembali ke $source';
  }

  @override
  String get no_other_source_installed => 'Tidak ada sumber lain terpasang';

  @override
  String get auto_server => 'Ganti server sendiri';

  @override
  String get auto_server_info => 'Setelah gagal atau 20 detik tanpa gambar';

  @override
  String player_trying_server(String server) {
    return 'Mencoba $server';
  }

  @override
  String get stream_stats => 'Info streaming';

  @override
  String get stream_stats_info =>
      'Ukuran, kodek, kecepatan, dan frame hilang di atas video';

  @override
  String stats_ahead(int seconds) {
    return '$seconds dtk di depan';
  }

  @override
  String stats_dropped(int count) {
    return '$count hilang';
  }

  @override
  String get mobile_data_quality => 'Kualitas tertinggi di data seluler';

  @override
  String get mobile_data_as_given => 'Sesuai sumber';

  @override
  String get frame_back => 'Frame sebelumnya';

  @override
  String get frame_forward => 'Frame berikutnya';

  @override
  String get skip_mark_start => 'Mulai di sini';

  @override
  String get skip_mark_end => 'Berakhir di sini';

  @override
  String skip_mark_at(String time) {
    return 'Gambar di $time';
  }

  @override
  String get skip_left_after => 'Sisa video setelah ending';

  @override
  String get frame => 'Frame';

  @override
  String get unread_only => 'Hanya yang belum dibaca';

  @override
  String updates_removed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dihapus dari Pembaruan',
      one: 'Dihapus dari Pembaruan',
    );
    return '$_temp0';
  }

  @override
  String get not_checked_yet => 'Belum diperiksa';

  @override
  String get checked_just_now => 'Baru saja diperiksa';

  @override
  String checked_when(String when) {
    return 'Diperiksa: $when';
  }

  @override
  String get checked_yesterday => 'Diperiksa kemarin';

  @override
  String n_failed(int count) {
    return '$count gagal';
  }

  @override
  String get check_now => 'Periksa sekarang';

  @override
  String new_chapters_offer_line(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'anime': 'episode baru',
      'other': 'bab baru',
    });
    return 'Beri tahu $_temp0';
  }

  @override
  String get install_the_source => 'Pasang sumbernya';

  @override
  String get change_source => 'Ganti sumber';

  @override
  String get source_not_installed => 'Sumbernya belum terpasang';

  @override
  String get show_original => 'Tampilkan asli';

  @override
  String shown_of_all(int shown, int count) {
    return '$shown dari $count';
  }

  @override
  String get description_not_loaded => 'Deskripsi gagal dimuat';

  @override
  String retry_n_sources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Coba lagi $count sumber',
      one: 'Coba lagi 1 sumber',
    );
    return '$_temp0';
  }

  @override
  String source_not_installed_named(String source) {
    return '$source belum terpasang';
  }

  @override
  String get no_downloads_hint =>
      'Yang Anda unduh untuk dibaca atau ditonton tanpa internet muncul di sini.';

  @override
  String get delete_watched_downloads => 'Hapus yang sudah ditonton';

  @override
  String get delete_read_only_downloads => 'Hapus yang sudah dibaca';

  @override
  String done_of_total(String done, String total) {
    return '$done dari $total';
  }

  @override
  String per_second(String size) {
    return '$size/dtk';
  }

  @override
  String get not_set_up => 'Belum diatur';

  @override
  String get not_synced_yet => 'Belum disinkronkan';

  @override
  String synced_with(String time, String host) {
    return '$time dengan $host';
  }

  @override
  String n_left(int count) {
    return '$count tersisa';
  }

  @override
  String n_today(int count) {
    return '$count hari ini';
  }

  @override
  String get titles_tile => 'Judul';

  @override
  String get remove_from_continue => 'Hapus dari Lanjutkan';

  @override
  String get removed_from_continue => 'Dihapus dari Lanjutkan';

  @override
  String get title_page => 'Halaman judul';

  @override
  String remove_n_titles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hapus $count judul',
      one: 'Hapus $count judul',
    );
    return '$_temp0';
  }

  @override
  String search_all_kind_sources(String kind) {
    return 'Cari di semua sumber $kind';
  }

  @override
  String get search_extensions => 'Cari ekstensi';

  @override
  String get reset_filters => 'Atur ulang filter';

  @override
  String pages_left_short(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tersisa $count halaman',
      one: 'Tersisa 1 halaman',
    );
    return '$_temp0';
  }

  @override
  String get book_bilingual => 'Dwibahasa';

  @override
  String get speech_rules_none => 'Belum ada aturan';

  @override
  String get not_on_this_device => 'Tidak ada di perangkat ini';

  @override
  String folder_not_set_up_advice(String folder) {
    return 'Folder “$folder” belum diatur di sini. Tambahkan folder tempatnya berada, lalu akan terbuka.';
  }

  @override
  String get cannot_open_title => 'Tidak bisa dibuka';

  @override
  String get book_cannot_open_title => 'Buku ini tidak bisa dibuka';

  @override
  String get book_tab_look => 'Tampilan';

  @override
  String get book_tab_words => 'Kata';

  @override
  String get book_by_day => 'Siang';

  @override
  String get book_at_night => 'Malam';

  @override
  String get book_all_books => 'Semua buku';

  @override
  String get book_this_book => 'Buku ini';

  @override
  String get book_own_look => 'Buku ini punya tampilan sendiri';

  @override
  String get book_use_all_books => 'Pakai tampilan semua buku';

  @override
  String get book_font_add => 'Tambah fon';

  @override
  String get book_font_not_one => 'Berkas itu bukan fon';

  @override
  String get book_font_remove_msg =>
      'Hapus fon ini dari aplikasi? Berkas asalnya tetap ada.';

  @override
  String get book_is_finished => 'Selesai';

  @override
  String get books_finished => 'Buku selesai';

  @override
  String get book_mark_finished => 'Tandai selesai';

  @override
  String get book_mark_not_finished => 'Tandai belum selesai';

  @override
  String get book_marked_finished => 'Ditandai selesai';

  @override
  String get book_marked_not_finished => 'Ditandai belum selesai';

  @override
  String get book_search_again => 'Cari lagi';

  @override
  String book_search_not_downloaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bab belum diunduh',
      one: '1 bab belum diunduh',
    );
    return '$_temp0';
  }

  @override
  String book_chapters_not_loaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bab tidak dimuat',
    );
    return '$_temp0';
  }

  @override
  String get books_too => 'Buku juga';

  @override
  String get books_wifi_only => 'Buku hanya lewat Wi-Fi';

  @override
  String get books_too_summary => 'File buku lokal Anda (EPUB dan teks)';

  @override
  String books_in_storage(int count, String size) {
    return '$count file · $size; perangkat lain mengambilnya saat dibuka';
  }

  @override
  String get books_title => 'Buku di penyimpanan Anda';

  @override
  String get books_none => 'Tidak ada buku di penyimpanan Anda';

  @override
  String books_fetch_all(int count) {
    return 'Ambil semua ($count)';
  }

  @override
  String get books_fetch => 'Ambil';

  @override
  String books_fetching(int done, int total) {
    return 'Mengambil $done dari $total';
  }

  @override
  String get books_remove => 'Hapus dari penyimpanan';

  @override
  String get books_remove_message =>
      'Akan dihapus dari penyimpanan Anda. File di perangkat tetap ada.';

  @override
  String get books_keep_title => 'Ada juga di penyimpanan Anda';

  @override
  String books_keep_message(String name) {
    return '“$name” tetap ada di penyimpanan Anda. Hapus juga di sana?';
  }

  @override
  String get books_keep => 'Biarkan di sana';

  @override
  String get books_not_in_library => 'Tidak ada di pustaka Anda';

  @override
  String get book_in_storage_badge => 'Di penyimpanan Anda';

  @override
  String get book_in_storage =>
      'Tidak ada di perangkat ini. Saat dibuka, diambil dari penyimpanan Anda.';

  @override
  String get drive_summary => 'Masuk dengan Google';

  @override
  String get drive_sign_in_again => 'Masuk lagi';

  @override
  String get drive_signed_out =>
      'Google tidak lagi menerima proses masuk ini. Masuk lagi.';

  @override
  String get drive_busy => 'Google meminta agar diperlambat. Coba lagi nanti.';

  @override
  String get drive_not_signed_in => 'Proses masuk tidak selesai';

  @override
  String get drive_waiting =>
      'Selesaikan proses masuk di browser, lalu kembali.';

  @override
  String get drive_done_page => 'Sudah masuk. Halaman ini boleh ditutup.';

  @override
  String place_on_device(String place, String device) {
    return '$place di $device Anda';
  }

  @override
  String place_on_other(String place) {
    return '$place di perangkat Anda yang lain';
  }

  @override
  String get place_go => 'Ke sana';

  @override
  String place_back(String place) {
    return 'Kembali ke $place';
  }

  @override
  String books_count(int count, String size) {
    return '$count file · $size';
  }

  @override
  String get book_dictionary_ja => 'Kamus untuk bahasa Jepang';

  @override
  String get dictionary_other_languages => 'Lainnya';

  @override
  String dictionary_own_about(String size) {
    return 'Milik Anda · luring · $size';
  }

  @override
  String dictionary_own_ranks(String size) {
    return 'Milik Anda · seberapa umum kata · $size';
  }

  @override
  String get dictionary_add => 'Tambah kamus';

  @override
  String get dictionary_add_about => 'File Yomitan (.zip)';

  @override
  String dictionary_adding(int percent) {
    return 'Menambahkan… $percent%';
  }

  @override
  String dictionary_added(String name) {
    return '$name ditambahkan';
  }

  @override
  String dictionary_removed(String name) {
    return '$name dihapus';
  }

  @override
  String get dictionary_not_zip => 'Itu bukan file .zip.';

  @override
  String get dictionary_no_index =>
      'Bukan kamus Yomitan: tidak ada index.json.';

  @override
  String get dictionary_format => 'Format Yomitan ini tidak didukung.';

  @override
  String get dictionary_empty => 'Kamus ini tidak berisi kata atau frekuensi.';

  @override
  String get dictionary_broken => 'File rusak.';

  @override
  String get dictionary_not_added => 'Tidak dapat menambahkan kamus.';

  @override
  String get dictionary_anki_deck => 'Dek Anki';

  @override
  String get dictionary_ranks => 'Seberapa umum sebuah kata';

  @override
  String lookup_top_words(String count) {
    return '$count teratas';
  }

  @override
  String get dictionary_look_up => 'Cari kata';

  @override
  String get dictionary_recent => 'Baru dicari';

  @override
  String get dictionary_recent_none => 'Kata yang Anda cari muncul di sini';

  @override
  String get dictionary_cleared => 'Daftar dikosongkan';

  @override
  String get download_limits => 'Batas';

  @override
  String get download_room => 'Ruang untuk unduhan';

  @override
  String get download_room_desc =>
      'Unduh di muka dan otomatis berhenti di sini';

  @override
  String get download_hours_only => 'Hanya pada jam tertentu';

  @override
  String get download_hours_only_desc =>
      'Yang diantrekan otomatis menunggu jam itu; yang Anda mulai langsung berjalan';

  @override
  String get download_hours_from => 'Dari';

  @override
  String get download_hours_to => 'Sampai';

  @override
  String get waiting_for_room => 'Menunggu ruang';

  @override
  String waiting_until(String time) {
    return 'Menunggu sampai $time';
  }

  @override
  String get download_room_full => 'Unduhan sudah mencapai batas';

  @override
  String download_room_full_ask(String size) {
    return 'Ukurannya $size atau lebih. Tetap unduh?';
  }

  @override
  String download_room_reached(String size, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count menunggu',
      one: '1 menunggu',
    );
    return 'Unduhan mencapai $size. $_temp0 ruang.';
  }

  @override
  String download_hours_waiting(String from, String to, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count menunggu',
      one: '1 menunggu',
    );
    return 'Yang diantrekan otomatis mulai dari $from sampai $to. $_temp0.';
  }

  @override
  String get download_room_raise => 'Naikkan batas';

  @override
  String get download_now => 'Unduh sekarang';

  @override
  String get tracker_volumes => 'Volume';

  @override
  String get bangumi_token => 'Token akses';

  @override
  String get bangumi_token_how =>
      'Buat token akses di halaman Bangumi, salin, lalu tempel di sini. Berlaku paling lama satu tahun.';

  @override
  String get bangumi_token_open => 'Buka halaman token Bangumi';

  @override
  String get bangumi_token_refused => 'Bangumi tidak menerima token ini';

  @override
  String bangumi_token_runs_out(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Token Bangumi Anda habis dalam $days hari',
      one: 'Token Bangumi Anda habis dalam 1 hari',
      zero: 'Token Bangumi Anda habis hari ini',
    );
    return '$_temp0';
  }

  @override
  String get bangumi_new_token => 'Token baru';

  @override
  String tracker_dropped_at(int number) {
    return 'Berhenti di $number';
  }

  @override
  String tracker_counted_episode(int number) {
    return 'Episode $number dihitung';
  }

  @override
  String tracker_counted_chapter(int number) {
    return 'Bab $number dihitung';
  }

  @override
  String get tracker_nothing_to_count => 'Sudah dihitung sampai akhir';

  @override
  String get danmaku_find => 'Cari danmaku';

  @override
  String get danmaku_other_sites => 'Situs lain';

  @override
  String danmaku_comments_count(String count) {
    return '$count komentar';
  }

  @override
  String get danmaku_from_source => 'Dari sumber';

  @override
  String get danmaku_from_other_sites => 'Danmaku dari situs lain';

  @override
  String get danmaku_searching => 'Mencari';

  @override
  String get danmaku_not_there => 'Tidak ada';

  @override
  String get danmaku_choose => 'Pilih';

  @override
  String get danmaku_use_it => 'Pakai';

  @override
  String danmaku_no_answer(String site) {
    return '$site tidak menjawab';
  }

  @override
  String danmaku_unsure_length(String theirs, String ours) {
    return 'Panjangnya $theirs, video ini $ours';
  }

  @override
  String get danmaku_unsure_season => 'Belum pasti: mungkin musim lain';

  @override
  String danmaku_unsure_name(String name) {
    return 'Belum pasti: ditemukan sebagai $name';
  }

  @override
  String danmaku_lacks_episode(String show) {
    return '$show ada, tetapi bukan episode ini';
  }

  @override
  String danmaku_video_length(String length) {
    return 'Panjang video ini $length';
  }

  @override
  String get danmaku_choose_show => 'pilih judulnya';

  @override
  String get danmaku_choose_episode => 'pilih episodenya';

  @override
  String get danmaku_choice_stays =>
      'Pilihanmu berlaku untuk judul ini, episode berikutnya mengikuti sendiri.';

  @override
  String get danmaku_search_again => 'Cari otomatis lagi';

  @override
  String next_in(int seconds) {
    return 'Berikutnya dalam $seconds dtk';
  }
}
