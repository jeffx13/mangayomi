// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get library => 'Kütüphane';

  @override
  String get updates => 'Güncellemeler';

  @override
  String get history => 'Geçmiş';

  @override
  String get browse => 'Gözat';

  @override
  String get more => 'Daha Fazla';

  @override
  String get show_more => 'Daha fazla göster';

  @override
  String get show_less => 'Daha az göster';

  @override
  String get open_random_entry => 'Rastgele bir içerik aç';

  @override
  String get import => 'İçe Aktar';

  @override
  String get open_video_files => 'Video dosyalarını aç';

  @override
  String get filter => 'Filtre';

  @override
  String get ignore_filters => 'Filtreleri yok say';

  @override
  String get downloaded => 'İndirildi';

  @override
  String get unread => 'Okunmamış';

  @override
  String get unwatched => 'İzlenmemiş';

  @override
  String get started => 'Başladı';

  @override
  String get bookmarked => 'Yer İmleri';

  @override
  String get sort => 'Sırala';

  @override
  String get alphabetically => 'Alfabetik Olarak';

  @override
  String get last_read => 'Son Okunan';

  @override
  String get last_watched => 'Son İzlenen';

  @override
  String get last_update_check => 'Son Güncelleme Kontrolü';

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
          'Bu içeriğin kütüphanedeki her şeyini siliyorsunuz ($entryTypePlural: $count).',
      one: 'Bu içeriğin kütüphanedeki tek $entryType öğesini siliyorsunuz.',
    );
    return '$_temp0\nBu işlem içeriği de kütüphanenizden kaldıracaktır.\n\nNot: Dosyaların kendisi silinmeyecek.';
  }

  @override
  String get chapter => 'bölüm';

  @override
  String get episode => 'bölüm';

  @override
  String get unread_count => 'Okunmamış Sayısı';

  @override
  String get unwatched_count => 'İzlenmemiş Sayısı';

  @override
  String get latest_chapter => 'Son Bölüm';

  @override
  String get latest_episode => 'Son Bölüm';

  @override
  String get date_added => 'Eklenme Tarihi';

  @override
  String get display => 'Görüntüle';

  @override
  String get display_mode => 'Görüntüleme Modu';

  @override
  String get compact_grid => 'Kompakt Izgara';

  @override
  String get compression_level => 'Sıkıştırma düzeyi';

  @override
  String compression_info(Object level) {
    return 'Sıkıştırma ne kadar yüksek olursa, yedekleme dosyası o kadar az yer kaplar ancak daha fazla CPU kullanır. Varsayılan: $level';
  }

  @override
  String get comfortable_grid => 'Rahat Izgara';

  @override
  String get cover_only_grid => 'Sadece Kapak Izgarası';

  @override
  String get list => 'Liste';

  @override
  String get badges => 'Rozetler';

  @override
  String get downloaded_chapters => 'İndirilen Bölümler';

  @override
  String get downloaded_episodes => 'İndirilen Bölümler';

  @override
  String get language => 'Dil';

  @override
  String get tabs => 'Sekmeler';

  @override
  String get show_category_tabs => 'Kategori Sekmelerini Göster';

  @override
  String get show_numbers_of_items => 'Öğe Sayılarını Göster';

  @override
  String get other => 'Diğer';

  @override
  String get show_continue_reading_buttons =>
      'Okumaya Devam Et Düğmelerini Göster';

  @override
  String get show_continue_watching_buttons =>
      'İzlemeye Devam Et Düğmelerini Göster';

  @override
  String get empty_library => 'Boş Kütüphane';

  @override
  String get search => 'Ara';

  @override
  String get no_recent_updates => 'Yakın Zamanda Güncelleme Yok';

  @override
  String get remove_everything => 'Her Şeyi Kaldır';

  @override
  String get read_again => 'Yeniden oku';

  @override
  String get watch_again => 'Yeniden izle';

  @override
  String remove_history_msg(String tab) {
    return '$tab sekmesinin geçmişi kaldırılsın mı? Diğer sekmelerinki kalır.';
  }

  @override
  String remove_updates_msg(String tab) {
    return '$tab sekmesinin güncellemeleri kaldırılsın mı? Diğer sekmelerinki kalır.';
  }

  @override
  String get ok => 'Tamam';

  @override
  String get done => 'Bitti';

  @override
  String get cancel => 'İptal';

  @override
  String get remove => 'Kaldır';

  @override
  String get last_used => 'Son Kullanılan';

  @override
  String get pinned => 'Sabitlenenler';

  @override
  String get sources => 'Kaynaklar';

  @override
  String get install => 'Yükle';

  @override
  String get update => 'Güncelle';

  @override
  String update_named(String name) {
    return '$name güncelle';
  }

  @override
  String get latest => 'En Yeni';

  @override
  String get extensions => 'Uzantılar';

  @override
  String get no_extension_repositories => 'Henüz uzantı deposu yok';

  @override
  String get add_repository => 'Depo ekle';

  @override
  String get no_extensions_listed => 'Gösterilecek uzantı yok';

  @override
  String get manage_repositories => 'Depolar';

  @override
  String get migrate => 'Kaynağı değiştir';

  @override
  String get mass_migration_title => 'Tümünün kaynağını değiştir';

  @override
  String get mass_migration_leave_title => 'Kaynak değiştirme durdurulsun mu?';

  @override
  String get mass_migration_leave_msg =>
      'Kaynağı değişen başlıklar öyle kalır; diğerleri olduğu gibi kalır.';

  @override
  String get mass_migration_preview_items => 'Başlıkları seç';

  @override
  String get mass_migration_destination_source => 'Yeni kaynak';

  @override
  String get mass_migration_no_library_items => 'Kitaplığında başlık yok';

  @override
  String get mass_migration_no_destination_sources =>
      'Kurulu başka kaynak yok.';

  @override
  String get mass_migration_installed => 'Yüklendi';

  @override
  String mass_migration_item_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count başlık',
      one: '1 başlık',
    );
    return '$_temp0';
  }

  @override
  String get mass_migration_select_destination_source => 'Yeni kaynağı seç';

  @override
  String mass_migration_finding_matches(Object source, Object language) {
    return '$source · $language içinde eşleşmeler aranıyor';
  }

  @override
  String mass_migration_processing_item(int current, int total) {
    return 'Başlık $current/$total';
  }

  @override
  String mass_migration_matched_so_far(int count) {
    return 'Şu ana kadar eşleşen: $count';
  }

  @override
  String mass_migration_no_match_count(int count) {
    return 'Eşleşme yok: $count';
  }

  @override
  String mass_migration_review_matches(Object source) {
    return '$source için eşleşmeleri incele';
  }

  @override
  String mass_migration_found_matches(int count) {
    return 'Bulunan eşleşmeler: $count';
  }

  @override
  String mass_migration_no_matches(int count) {
    return 'Eşleşme yok: $count';
  }

  @override
  String mass_migration_selected_to_migrate(int count) {
    return 'Değiştirilecek: $count';
  }

  @override
  String get mass_migration_finish_review => 'İncelemeyi bitir';

  @override
  String mass_migration_migrate_selected(int count) {
    return '$count başlığın kaynağını değiştir';
  }

  @override
  String mass_migration_migrating_selected(Object source) {
    return '$source kaynağına geçiliyor';
  }

  @override
  String get mass_migration_no_items_selected => 'Seçili başlık yok.';

  @override
  String mass_migration_migrating_item(int current, int total) {
    return 'Başlık değiştiriliyor $current/$total';
  }

  @override
  String get mass_migration_complete => 'Kaynaklar değişti';

  @override
  String get mass_migration_complete_success_message =>
      'Seçilen tüm başlıkların kaynağı değişti.';

  @override
  String get mass_migration_complete_partial_message =>
      'Bitti, ama birkaç başlığa bakman gerekiyor.';

  @override
  String mass_migration_route_summary(Object source, Object destination) {
    return '$source → $destination';
  }

  @override
  String get mass_migration_processed => 'İşlendi';

  @override
  String get mass_migration_matched => 'Eşleşti';

  @override
  String get mass_migration_migrated => 'Değişti';

  @override
  String get mass_migration_skipped => 'Atlandı';

  @override
  String get mass_migration_failed => 'Başarısız';

  @override
  String get mass_migration_failed_items => 'Başarısız başlıklar';

  @override
  String get mass_migration_exit => 'Bitti';

  @override
  String get mass_migration_no_destination_match =>
      'Hedef eşleşmesi bulunamadı';

  @override
  String get mass_migration_no_destination_chapters =>
      'Yeni kaynakta bölüm yok, bu yüzden bu başlığın kaynağı değiştirilemez.';

  @override
  String get mass_migration_no_destination_episodes =>
      'Yeni kaynakta bölüm yok, bu yüzden bu başlığın kaynağı değiştirilemez.';

  @override
  String mass_migration_query(Object query) {
    return 'Sorgu: $query';
  }

  @override
  String get mass_migration_skip => 'Atla';

  @override
  String get mass_migration_loading => 'Yükleniyor...';

  @override
  String get loading => 'Yükleniyor';

  @override
  String get mass_migration_choose_another_result => 'Başka bir sonuç seçin';

  @override
  String mass_migration_and_more_chapters(int count) {
    return 'Ve $count tane daha...';
  }

  @override
  String get mass_migration_unknown_title => 'Bilinmeyen içerik';

  @override
  String get mass_migration_unknown_match => 'Bilinmeyen eşleşme';

  @override
  String get mass_migration_unknown_source => 'Bilinmeyen kaynak';

  @override
  String get migrate_confirm => 'Kaynak değiştirilsin mi?';

  @override
  String migrate_theirs(String chapters) {
    return '$chapters.';
  }

  @override
  String migrate_theirs_newest(String chapters, String date) {
    return '$chapters, en yenisi $date.';
  }

  @override
  String migrate_yours(int count) {
    return 'Sizde: $count.';
  }

  @override
  String migrate_yours_read(int count, int place) {
    return 'Sizde: $count, okunan son yer: $place.';
  }

  @override
  String migrate_deletes_downloads(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Kaynağı değiştirmek eski başlıkların indirmelerini siler.',
      one: 'Kaynağı değiştirmek eski başlığın indirmelerini siler.',
    );
    return '$_temp0';
  }

  @override
  String migrate_loses_marks(String chapters) {
    return 'Orada listelenmeyen $chapters için yer imleri, vurgular ve notlar kaybolacak.';
  }

  @override
  String upcoming_episodes(int first, int last) {
    return 'Bölüm $first–$last';
  }

  @override
  String upcoming_chapters(int first, int last) {
    return 'Bölüm $first–$last';
  }

  @override
  String get clean_database => 'Veritabanını temizle';

  @override
  String cleaned_database(num x) {
    String _temp0 = intl.Intl.pluralLogic(
      x,
      locale: localeName,
      other: '$x kayıt',
      one: '1 kayıt',
    );
    return 'Veritabanı temizlendi! $_temp0 kaldırıldı';
  }

  @override
  String get clean_database_desc =>
      'Kütüphanede olmayan içerikleri geçmişleriyle birlikte kaldırır. Yerel dosyalar kalır.';

  @override
  String get incognito_mode => 'Gizli Mod';

  @override
  String get incognito_mode_description => 'Okuma geçmişini duraklatır';

  @override
  String mode_turned_off(String mode) {
    return '$mode kapatıldı';
  }

  @override
  String get downloaded_only => 'Sadece indirilmiş';

  @override
  String get downloaded_only_description =>
      'Kütüphanede yalnızca indirilen içerikleri göster';

  @override
  String get download_queue => 'İndirme Kuyruğu';

  @override
  String get categories => 'Kategoriler';

  @override
  String get statistics => 'İstatistikler';

  @override
  String get stats_days => 'Günler';

  @override
  String get stats_week => 'Hafta';

  @override
  String get stats_month => 'Ay';

  @override
  String get stats_year => 'Yıl';

  @override
  String get stats_this_week => 'Bu hafta';

  @override
  String get stats_week_figure => 'bu hafta';

  @override
  String stats_day_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gün',
      one: '$count gün',
    );
    return '$_temp0';
  }

  @override
  String get stats_this_month => 'Bu ay';

  @override
  String get stats_this_year => 'Bu yıl';

  @override
  String get stats_in_a_row => 'art arda';

  @override
  String get stats_words_saved => 'kayıtlı kelime';

  @override
  String get stats_minutes_a_day => 'Günde dakika';

  @override
  String get stats_hours_a_month => 'Ayda saat';

  @override
  String stats_counted_since(String date) {
    return '$date tarihinden beri sayılıyor. Öncesi bilinmiyor.';
  }

  @override
  String get stats_nothing => 'Okunan veya izlenen yok';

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
      other: '$countString kelime',
      one: '$countString kelime',
    );
    return '$_temp0';
  }

  @override
  String get audiobook => 'Sesli kitap';

  @override
  String get settings => 'Ayarlar';

  @override
  String get about => 'Hakkında';

  @override
  String get open_source_licenses => 'Açık kaynak lisansları';

  @override
  String get open_source_licenses_subtitle =>
      'Tabiyomi\'nin üzerine inşa edildiği paketler ve lisansları';

  @override
  String get open_source_licenses_empty => 'Lisans bilgisi mevcut değil.';

  @override
  String get help => 'Yardım';

  @override
  String get no_downloads => 'İndirme Yok';

  @override
  String get edit_categories => 'Kategorileri Düzenle';

  @override
  String get add => 'Ekle';

  @override
  String get add_category => 'Kategori Ekle';

  @override
  String get update_these_titles => 'Bu başlıkları güncelle';

  @override
  String get show_in_the_library => 'Kitaplıkta göster';

  @override
  String get all_categories => 'Tüm kategoriler';

  @override
  String get all_categories_hint => 'Sırala, ekle, sil';

  @override
  String category_hidden(String name) {
    return '“$name” gizlendi';
  }

  @override
  String get name => 'İsim';

  @override
  String label_value(Object label, Object value) {
    return '$label: $value';
  }

  @override
  String get url => 'URL';

  @override
  String get add_category_error_exist => 'Bu isimde zaten bir kategori var!';

  @override
  String get delete_category => 'Kategoriyi Sil';

  @override
  String delete_category_msg(Object name) {
    return '$name kategorisini silmek istiyor musunuz?';
  }

  @override
  String get rename_category => 'Kategoriyi Yeniden Adlandır';

  @override
  String get general => 'Genel';

  @override
  String get app_language => 'Uygulama dili';

  @override
  String get default_subtitle_language => 'Varsayılan altyazı dili';

  @override
  String get appearance => 'Görünüm';

  @override
  String get theme => 'Tema';

  @override
  String get dark_mode => 'Karanlık Mod';

  @override
  String get follow_system_theme => 'Cihazı takip et';

  @override
  String get on => 'Açık';

  @override
  String get off => 'Kapalı';

  @override
  String get pure_black_dark_mode => 'Saf siyah';

  @override
  String get tint_surfaces_with_palette => 'Arka planları renklendir';

  @override
  String get tint_surfaces_with_palette_subtitle =>
      'Yalnızca düğmeleri değil, arka planları, kartları ve çubukları da renklendirir';

  @override
  String get timestamp => 'Tarihler';

  @override
  String get relative_timestamp => 'Göreli tarihler';

  @override
  String get relative_timestamp_short => 'Kısa (Bugün, Dün)';

  @override
  String get relative_timestamp_long => 'Uzun (3 gün önce)';

  @override
  String get date_format => 'Tarih Formatı';

  @override
  String get reader => 'Okuyucu';

  @override
  String get refresh => 'Yenile';

  @override
  String get reader_subtitle => 'Görünüm, sayfalar, kontroller, bölümler';

  @override
  String get reading_mode_vertical => 'Dikey';

  @override
  String get reading_mode_left_to_right => 'Soldan Sağa';

  @override
  String get reading_mode_right_to_left => 'Sağdan Sola';

  @override
  String get reading_mode_vertical_continuous => 'Dikey sürekli';

  @override
  String get reading_mode_webtoon => 'Webtoon';

  @override
  String get double_tap_animation_speed => 'Çift Dokunma Animasyon Hızı';

  @override
  String get double_tap => 'Çift dokunma';

  @override
  String get zoom => 'Yakınlaştır';

  @override
  String get panel_by_panel => 'Kare kare';

  @override
  String get sharpen_pages => 'Bulanık sayfaları netleştir';

  @override
  String get normal => 'Normal';

  @override
  String get fast => 'Hızlı';

  @override
  String get no_animation => 'Animasyon Yok';

  @override
  String get animate_page_transitions => 'Sayfa Geçişlerini Animasyonla';

  @override
  String get crop_borders => 'Kenarları Kırp';

  @override
  String get downloads => 'İndirilenler';

  @override
  String get download_location => 'İndirme Yeri';

  @override
  String get custom_location => 'Özel Yer';

  @override
  String on_my_device(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'ipad': 'iPad\'imde',
      'other': 'iPhone\'umda',
    });
    return '$_temp0';
  }

  @override
  String get only_on_wifi => 'Yalnızca Wi-Fi ile';

  @override
  String get save_as_cbz_archive => 'CBZ Arşivi Olarak Kaydet';

  @override
  String get delete_download_after_reading =>
      'Okuma veya izlemeden sonra indirmeyi sil';

  @override
  String get delete_after_reading_slot => 'Hangi bölüm silinsin';

  @override
  String get delete_after_reading_last => 'Az önce okunan veya izlenen';

  @override
  String delete_after_reading_nth(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n bölüm öncesi',
      one: '1 bölüm öncesi',
    );
    return '$_temp0';
  }

  @override
  String get delete_after_reading_slot_subtitle =>
      'Bitirilen birkaç bölümü saklarsanız onlara çevrimdışıyken dönebilirsiniz.';

  @override
  String get delete_bookmarked_after_reading => 'Yer imli bölümleri de sil';

  @override
  String get auto_download => 'Otomatik indirme';

  @override
  String get download_new_chapters => 'Yeni bölümleri indir';

  @override
  String get download_new_chapters_subtitle =>
      'Kütüphane güncellendikten sonra, kütüphanedeki serilerin yeni okunmamış bölümlerini indirme kuyruğuna ekle';

  @override
  String get download_new_chapters_included => 'Yalnızca bu kategoriler';

  @override
  String get download_new_chapters_excluded => 'Bu kategoriler hariç';

  @override
  String get download_new_chapters_all_categories => 'Tüm kategoriler';

  @override
  String get download_ahead => 'Okurken önden indir';

  @override
  String get download_ahead_subtitle =>
      'Kütüphanedeki bir serinin indirilmiş bölümünü okurken, sonraki okunmamış bölümleri indir.';

  @override
  String download_ahead_count(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Sonraki $n bölüm',
      one: 'Sonraki bölüm',
    );
    return '$_temp0';
  }

  @override
  String get download_ahead_watching => 'İzlerken önden indir';

  @override
  String get download_ahead_watching_subtitle =>
      'Kütüphanedeki bir serinin indirilmiş bölümünü izlerken izlenmemiş sonraki bölümleri indirir.';

  @override
  String download_ahead_episodes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Sonraki $n bölüm',
      one: 'Sonraki bölüm',
    );
    return '$_temp0';
  }

  @override
  String get concurrent_downloads => 'Eş zamanlı indirmeler';

  @override
  String get only_include_pinned_sources =>
      'Sadece Sabitlenmiş Kaynakları Dahil Et';

  @override
  String get nsfw_sources => 'NSFW (18+) kaynaklar';

  @override
  String get nsfw_sources_show => 'Kaynak ve uzantı listelerinde göster';

  @override
  String get nsfw_sources_info =>
      'Bu, resmi olmayan veya potansiyel olarak yanlış işaretlenmiş uzantıların uygulama içinde NSFW (18+) içerikleri yüzeye çıkarmasını engellemez';

  @override
  String get version => 'Versiyon';

  @override
  String get check_for_update => 'Güncelleme Kontrol Et';

  @override
  String get release_notes => 'Sürüm notları';

  @override
  String get logs_on => 'Günlük kaydını etkinleştir';

  @override
  String get share_app_logs => 'Uygulama günlüklerini paylaş';

  @override
  String get no_app_logs => 'logs.txt dosyası yok!';

  @override
  String get failed => 'Başarısız!';

  @override
  String n_days_ago(Object days) {
    return '$days gün önce';
  }

  @override
  String get today => 'Bugün';

  @override
  String get yesterday => 'Dün';

  @override
  String get a_week_ago => 'Bir Hafta Önce';

  @override
  String get next_week => 'Gelecek hafta';

  @override
  String get add_to_library => 'Kütüphaneye Ekle';

  @override
  String get completed => 'Tamamlandı';

  @override
  String get ongoing => 'Devam Ediyor';

  @override
  String get on_hiatus => 'Ara Verildi';

  @override
  String get canceled => 'İptal Edildi';

  @override
  String get publishing_finished => 'Yayımlama Tamamlandı';

  @override
  String get unknown => 'Bilinmiyor';

  @override
  String get error => 'Hata';

  @override
  String error_with_message(Object error) {
    return 'Hata: $error';
  }

  @override
  String get no_pages_available => 'Hata: kullanılabilir sayfa yok';

  @override
  String get set_categories => 'Kategorileri Ayarla';

  @override
  String get edit => 'Düzenle';

  @override
  String get in_library => 'Kütüphanede';

  @override
  String get filter_scanlator_groups => 'Scanlator gruplarını filtrele';

  @override
  String get reset => 'Sıfırla';

  @override
  String get source_title => 'Kaynak Başlığı';

  @override
  String get create_extension => 'Uzantı oluştur';

  @override
  String get developer_mode => 'Geliştirici modu';

  @override
  String get developer_mode_subtitle =>
      'Uzantı geliştirici araçlarını göster (uzantı oluştur, kodu düzenle)';

  @override
  String get choose_extension_language => 'Uzantı dilini seçin';

  @override
  String get lang => 'Dil';

  @override
  String get base_url => 'Temel URL';

  @override
  String get api_url_optional => 'API URL\'si (isteğe bağlı)';

  @override
  String get icon_url => 'Simge URL\'si';

  @override
  String get source_icon_url => 'Kaynak simgesi URL\'si';

  @override
  String get notes => 'Notlar';

  @override
  String get extension_name_example => 'ör: AnimeAdım';

  @override
  String get language_code_example => 'ör: tr';

  @override
  String get base_url_example => 'ör: https://ornek.com';

  @override
  String get api_url_example => 'ör: https://api.ornek.com';

  @override
  String get extension_notes_example => 'ör: bu uzantı giriş gerektirir';

  @override
  String get type => 'Tür';

  @override
  String get target => 'Hedef';

  @override
  String get source_type_single => 'Tekli';

  @override
  String get source_type_multi => 'Çoklu';

  @override
  String get source_type_torrent => 'Torrent';

  @override
  String get source_language_dart => 'Dart';

  @override
  String get source_language_javascript => 'JavaScript';

  @override
  String get source_language_lnreader_compiled_js => 'LNReader derlenmiş JS';

  @override
  String get source_created_successfully => 'Kaynak başarıyla oluşturuldu';

  @override
  String get source_updated_successfully => 'Kaynak güncellendi';

  @override
  String get source_already_exists => 'Kaynak zaten mevcut';

  @override
  String get error_when_creating_source => 'Kaynak oluşturulurken hata oluştu';

  @override
  String get error_when_updating_source => 'Kaynak güncellenirken hata oluştu';

  @override
  String get cookies_deleted => 'Çerezler silindi!';

  @override
  String get delete_all_cookies => 'Tüm çerezleri sil';

  @override
  String get chapter_number => 'Bölüm Numarası';

  @override
  String get episode_number => 'Bölüm numarası';

  @override
  String get share => 'Paylaş';

  @override
  String n_chapters(num n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n bölüm',
      one: '1 bölüm',
    );
    return '$_temp0';
  }

  @override
  String missing_chapters(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bölüm eksik',
      one: '1 bölüm eksik',
    );
    return '$_temp0';
  }

  @override
  String get no_description => 'Açıklama Yok';

  @override
  String get resume => 'Devam Et';

  @override
  String get read => 'Oku';

  @override
  String get watch => 'İzle';

  @override
  String get popular => 'Popüler';

  @override
  String get open_in_browser => 'Tarayıcıda Aç';

  @override
  String get clear_cookie => 'Çerezi Temizle';

  @override
  String get show_page_number => 'Sayfa Numarasını Göster';

  @override
  String get from_library => 'Kütüphaneden';

  @override
  String get downloaded_chapter => 'İndirilen Bölüm';

  @override
  String get all_pages => 'Tüm sayfalar';

  @override
  String page(Object page) {
    return 'Sayfa $page';
  }

  @override
  String get global_search => 'Tüm kaynaklarda ara';

  @override
  String get color_blend_level => 'Renklendirme gücü';

  @override
  String get accent_from_covers => 'Kapaklardan renkler';

  @override
  String get accent_from_covers_subtitle =>
      'Bir içeriğin düğme ve bağlantıları kapağının rengini alır';

  @override
  String get own_color => 'Özel renk';

  @override
  String get own_color_hue => 'Ton';

  @override
  String get own_color_lightness => 'Açıklık';

  @override
  String get own_color_hex => 'Hex kodu';

  @override
  String get own_color_hex_help => 'Altı karakter: 0-9 ve A-F.';

  @override
  String get own_color_use => 'Rengi kullan';

  @override
  String get app_icon => 'Simge';

  @override
  String get app_icon_failed => 'Simge değiştirilemedi';

  @override
  String get color_persimmon => 'Trabzon hurması';

  @override
  String get color_pine => 'Çam';

  @override
  String current(Object char) {
    return 'Şu Anki $char';
  }

  @override
  String finished(Object char) {
    return 'Bitmiş $char';
  }

  @override
  String next(Object char) {
    return 'Sonraki $char';
  }

  @override
  String previous(Object char) {
    return 'Önceki $char';
  }

  @override
  String get no_result => 'Sonuç Yok';

  @override
  String settings_search_none(String query) {
    return '“$query” için ayar bulunamadı';
  }

  @override
  String get send => 'Gönder';

  @override
  String get delete => 'Sil';

  @override
  String get start_downloading => 'İndirmeye Hemen Başla';

  @override
  String get retry => 'Tekrar Dene';

  @override
  String download_failed_for(String chapter, String reason) {
    return '$chapter indirilemedi: $reason';
  }

  @override
  String downloads_done_and_failed(int done, int failed) {
    return '$done indirildi, $failed başarısız';
  }

  @override
  String get waiting_for_wifi => 'Wi-Fi bekleniyor';

  @override
  String get waiting_for_network => 'Ağ bekleniyor';

  @override
  String get downloads_wait_for_network =>
      'Bağlantı yok. Bağlantı gelince indirmeler sürer.';

  @override
  String get download_no_video => 'Kaynak indirilebilir video döndürmedi';

  @override
  String get download_source_timeout => 'Kaynak zamanında yanıt vermedi';

  @override
  String get cancel_all_downloads => 'Tüm indirmeleri iptal et';

  @override
  String get cancel_all_downloads_msg =>
      'Kuyruktaki tüm indirmeler iptal edilsin mi? Şimdiye kadar kaydedilenler silinir.';

  @override
  String get clear_failed_downloads => 'Başarısızları temizle';

  @override
  String get clear_failed_downloads_msg =>
      'Başarısız indirmeler kuyruktan kaldırılsın mı?';

  @override
  String update_check_failed(String reason) {
    return 'Güncellemeler denetlenemedi: $reason';
  }

  @override
  String get retry_failed => 'Başarısızları yeniden dene';

  @override
  String get backup_created => 'Yedek oluşturuldu';

  @override
  String backup_failed(String reason) {
    return 'Yedekleme başarısız: $reason';
  }

  @override
  String get backup_unrecognized =>
      'Bu dosya, uygulamanın geri yükleyebileceği bir yedek değil.';

  @override
  String restore_failed(String reason) {
    return 'Geri yüklenemedi: $reason';
  }

  @override
  String restore_sync_push_failed(String reason) {
    return 'Yedek geri yüklendi ama henüz senkronize edilmedi: $reason\nSonraki senkronizasyon gönderecek.';
  }

  @override
  String get add_chapters => 'Bölümler Ekle';

  @override
  String get delete_chapters => 'Kütüphaneden silinsin mi?';

  @override
  String get local_chapters_files_stay =>
      'Dosyaların kendisi silinmez, yeniden tarama onları geri getirebilir.';

  @override
  String get default0 => 'Varsayılan';

  @override
  String get total_chapters => 'Toplam Bölümler';

  @override
  String get total_episodes => 'Toplam Bölümler';

  @override
  String get import_files => 'Dosyalar';

  @override
  String get split_epub_chapters => 'Bölümlere ayır';

  @override
  String get split_epub_chapters_description =>
      'Her EPUB bölümünü ayrı bir giriş olarak içe aktar';

  @override
  String get dont_split_epub_chapters => 'Ayırma';

  @override
  String get nothing_read_recently => 'Son Zamanlarda Okunan Bir Şey Yok';

  @override
  String get nothing_watched_recently => 'Son zamanlarda bir şey izlenmedi';

  @override
  String get status => 'Durum';

  @override
  String get not_started => 'Başlamadı';

  @override
  String get score => 'Puan';

  @override
  String get start_date => 'Başlangıç Tarihi';

  @override
  String get finish_date => 'Bitiş Tarihi';

  @override
  String get reading => 'Okuyor';

  @override
  String get on_hold => 'Beklemede';

  @override
  String get dropped => 'Bırakıldı';

  @override
  String get plan_to_read => 'Okunacak';

  @override
  String get re_reading => 'Tekrar Okuyor';

  @override
  String get chapters => 'Bölümler';

  @override
  String get add_tracker => 'Takip ekle';

  @override
  String get one_tracker => '1 takipçi';

  @override
  String n_tracker(Object n) {
    return '$n takipçi';
  }

  @override
  String get tracking => 'Takip';

  @override
  String get syncing => 'Senkronizasyon';

  @override
  String get sync_starting => 'Senkronizasyon başlatılıyor...';

  @override
  String get sync_finished => 'Senkronizasyon tamamlandı';

  @override
  String get sync_pair_anew => 'Yeniden eşleştir';

  @override
  String get sync_unpaired => 'Artık eşleşmiş değil';

  @override
  String get sync_away_help => 'İkisini de aynı ağda veya Tailscale’de tutun.';

  @override
  String get sync_away => 'Ana cihaza ulaşılamıyor';

  @override
  String get sync_with_this_device => 'Bu cihazdaki ana makineyle';

  @override
  String sync_with_host(String server) {
    return '$server adresindeki ana cihazla';
  }

  @override
  String get sync_never => 'Henüz eşitlenmedi';

  @override
  String sync_last(String when) {
    return 'Son eşitleme: $when';
  }

  @override
  String sync_synced_at(String time) {
    return '$time itibarıyla eşitlendi';
  }

  @override
  String get sync_failed => 'Senkronizasyon başarısız';

  @override
  String get sync_restore_in_progress =>
      'Senkronizasyon atlandı — geri yükleme sürüyor';

  @override
  String sync_progress_percent(Object percent) {
    return 'Senkronize ediliyor… %$percent';
  }

  @override
  String get sync_progress_indeterminate => 'Senkronize ediliyor…';

  @override
  String get sync_button_sync => 'Şimdi eşitle';

  @override
  String get sync_button_upload => 'Sadece yükle';

  @override
  String sync_upload_what(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'bilgisayar',
      'other': 'cihaz',
    });
    return 'Ana cihaz bu $_temp0 kitaplığını devralır';
  }

  @override
  String get sync_button_upload_info =>
      'Ana cihazda da bulunan her şeyin üzerine bu cihazın verileri yazılır. Ana cihazda hiçbir şey silinmez.';

  @override
  String get sync_button_download => 'Sadece indir';

  @override
  String sync_download_what(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'bilgisayar',
      'other': 'cihaz',
    });
    return 'Bu $_temp0 her şeyi ana cihazdan alır';
  }

  @override
  String get sync_button_download_info =>
      'Ana cihazdaki her şeyi alır. Bu cihazda hiçbir şey silinmez.';

  @override
  String get sync_status_unauthorized => 'Ana cihazla yeniden eşleştirin.';

  @override
  String get sync_on => 'Kendiliğinden eşitle';

  @override
  String get sync_auto => 'Uygulama açıkken de';

  @override
  String get sync_once => 'Bir kez, tek yönde';

  @override
  String get sync_devices => 'Cihazlar';

  @override
  String get sync_when_info => 'Uygulamayı açarken, çıkarken ve dönerken';

  @override
  String get sync_auto_off => 'Kapalı';

  @override
  String get sync_auto_5_minutes => 'Her 5 dakikada bir';

  @override
  String get sync_auto_10_minutes => 'Her 10 dakikada bir';

  @override
  String get sync_auto_30_minutes => 'Her 30 dakikada bir';

  @override
  String get sync_auto_1_hour => 'Her 1 saatte bir';

  @override
  String get sync_auto_3_hours => 'Her 3 saatte bir';

  @override
  String get sync_auto_6_hours => 'Her 6 saatte bir';

  @override
  String get sync_auto_12_hours => 'Her 12 saatte bir';

  @override
  String get description => 'Açıklama';

  @override
  String get reorder_navigation => 'Gezinmeyi özelleştir';

  @override
  String get reorder_navigation_description =>
      'Gezinmeyi ihtiyaçlarınıza göre yeniden düzenleyin ve ayarlayın';

  @override
  String get nav_always_shown => 'Her zaman görünür';

  @override
  String get nav_not_shown => 'Çubukta değil';

  @override
  String nav_shown_as(String name) {
    return 'Çubukta $name olarak';
  }

  @override
  String get nav_order_help =>
      'Sırayı değiştirmek için sürükleyin. Kitaplık ve Etkinlik, yalnızca bir bölüm açıkken onun adını alır.';

  @override
  String get tab_bar => 'Sekme çubuğu';

  @override
  String get tab_bar_glass => 'Cam';

  @override
  String get tab_bar_plain => 'Düz';

  @override
  String get tab_bar_small => 'Küçük';

  @override
  String get show_updates_badge => 'Yeni bölümler için rozet göster';

  @override
  String get show_updates_badge_description =>
      'Güncellemeler\'i son açışınızdan beri bulunan bölümleri sayar';

  @override
  String get full_screen_player => 'Tam ekran kullan';

  @override
  String episode_progress(Object n) {
    return 'konum: $n';
  }

  @override
  String n_episodes(int n) {
    return '$n bölüm';
  }

  @override
  String missing_episodes(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bölüm eksik',
      one: '1 bölüm eksik',
    );
    return '$_temp0';
  }

  @override
  String get manga_sources => 'Manga Kaynakları';

  @override
  String get anime_sources => 'Anime Kaynakları';

  @override
  String get novel_sources => 'Roman kaynakları';

  @override
  String get anime_extensions => 'Anime Uzantıları';

  @override
  String get manga_extensions => 'Manga Uzantıları';

  @override
  String get novel_extensions => 'Roman uzantıları';

  @override
  String get extension_settings => 'Uzantı ayarları';

  @override
  String get anime => 'Anime';

  @override
  String get manga => 'Manga';

  @override
  String get novel => 'Roman';

  @override
  String get library_no_category_exist => 'Henüz hiç kategoriniz yok';

  @override
  String get watching => 'İzliyor';

  @override
  String get plan_to_watch => 'İzlenecek';

  @override
  String get re_watching => 'Tekrar İzliyor';

  @override
  String get episodes => 'Bölümler';

  @override
  String get download => 'İndir';

  @override
  String get upload => 'Yükle';

  @override
  String get new_update_available => 'Yeni güncelleme mevcut';

  @override
  String get searching_for_updates => 'Güncellemeler aranıyor...';

  @override
  String get no_new_updates_available => 'Yeni güncelleme yok';

  @override
  String get uninstall => 'Kaldır';

  @override
  String uninstall_extension(Object ext) {
    return '$ext uzantısı kaldırılsın mı?';
  }

  @override
  String double_tap_search_hint(Object type) {
    return 'Tüm $type aramak için çift dokunun';
  }

  @override
  String get show_nav_double_tap_tooltip =>
      'Çift dokunarak arama ipucunu göster';

  @override
  String get show_nav_double_tap_tooltip_subtitle =>
      'Kütüphane sekmesinde, çift dokunmanın Genel Aramayı açtığını açıklayan bir ipucu göster';

  @override
  String already_in_library(Object source, Object title) {
    return '\"$title\" zaten $source üzerinden kütüphanenizde var.';
  }

  @override
  String get add_anyway => 'Yine de Ekle';

  @override
  String get extension_detail => 'Uzantı ayrıntıları';

  @override
  String get scale_type => 'Ölçek Türü';

  @override
  String get scale_type_fit_screen => 'Ekrana Sığdır';

  @override
  String get scale_type_stretch => 'Doldur';

  @override
  String get scale_type_fit_width => 'Genişliğe Sığdır';

  @override
  String get scale_type_fit_height => 'Yüksekliğe Sığdır';

  @override
  String get scale_type_original_size => 'Orijinal Boyut';

  @override
  String get page_preload_amount => 'Önden yüklenen sayfa sayısı';

  @override
  String get page_preload_amount_subtitle =>
      'Okurken ön yüklenen sayfa miktarı. Daha yüksek değerler, daha yüksek önbellek ve ağ kullanımı pahasına daha pürüzsüz bir okuma deneyimi sağlar.';

  @override
  String get image_loading_error => 'Bu resim yüklenemedi';

  @override
  String get page_error_no_connection => 'Bağlantı yok';

  @override
  String get page_error_busy => 'Sunucu meşgul';

  @override
  String get page_error_not_found => 'Sayfa bulunamadı';

  @override
  String get add_episodes => 'Bölümler Ekle';

  @override
  String get video_quality => 'Kalite';

  @override
  String get video_subtitle => 'Altyazı';

  @override
  String get check_for_extension_updates =>
      'Uzantı güncellemelerini kontrol et';

  @override
  String get auto_extensions_updates => 'Otomatik Uzantı Güncellemeleri';

  @override
  String get check_for_app_updates =>
      'Uygulama başlatıldığında güncellemeleri kontrol et';

  @override
  String get reading_mode => 'Okuma Modu';

  @override
  String get custom_filter => 'Özel Filtre';

  @override
  String get background_from_page => 'Sayfadan';

  @override
  String get background_from_page_hint =>
      'Sayfalar kendi kenarlarının rengini alır; şeritler siyah kalır';

  @override
  String get background_color => 'Arka Plan Rengi';

  @override
  String get white => 'Beyaz';

  @override
  String get black => 'Siyah';

  @override
  String get grey => 'Gri';

  @override
  String get automaic => 'Otomatik';

  @override
  String get load_more => 'Daha Fazla Yükle';

  @override
  String get cancel_all_for_this_series => 'Bu içeriğin tümünü iptal et';

  @override
  String get move_to_top => 'En Üste Taşı';

  @override
  String get move_series_to_top => 'İçeriği en üste taşı';

  @override
  String get move_to_bottom => 'En Alta Taşı';

  @override
  String get move_series_to_bottom => 'İçeriği en alta taşı';

  @override
  String get login => 'Oturum aç';

  @override
  String login_into(Object tracker) {
    return '$tracker hizmetinde oturum aç';
  }

  @override
  String get email_adress => 'E-posta Adresi';

  @override
  String get wrong_email_or_password => 'E-posta veya parola yanlış';

  @override
  String get password => 'Parola';

  @override
  String log_out_from(Object tracker) {
    return '$tracker oturumu kapatılsın mı?';
  }

  @override
  String get log_out => 'Oturumu Kapat';

  @override
  String get update_pending => 'Güncelleme Bekleniyor';

  @override
  String get update_all => 'Tümünü Güncelle';

  @override
  String get backup_and_restore => 'Yedekle ve Geri Yükle';

  @override
  String get create_backup => 'Yedek Oluştur';

  @override
  String get backup_now_without_keys =>
      'Anahtarlar ve oturumlar dışında her şey';

  @override
  String get backup_now_all => 'Anahtarlar ve oturumlarla her şey';

  @override
  String get back_up_now => 'Şimdi yedekle';

  @override
  String get restore_backup => 'Yedeği Geri Yükle';

  @override
  String get encrypt_backups => 'Yedekleri şifrele';

  @override
  String get encrypt_backups_info =>
      'Yedekleme dosyalarını AES şifreleme ile parolayla koruyun';

  @override
  String get no_secure_storage => 'Güvenli depolama bulunamadı';

  @override
  String get no_keyring_warning =>
      'Bu sistemde anahtarlık hizmeti yok, parola güvenli şekilde saklanamaz.\n\nUygulama veritabanında şifresiz saklansın mı? Bu cihazdaki uygulama verilerine erişebilen herkes onu okuyabilir.';

  @override
  String get backup_store_unencrypted => 'Şifrelemeden kaydet';

  @override
  String get enter_backup_password => 'Yedekleme parolasını girin';

  @override
  String get incorrect_password_try_again => 'Hatalı parola, tekrar deneyin.';

  @override
  String get set_backup_password => 'Yedekleme parolası belirle';

  @override
  String get confirm_password => 'Parolayı onayla';

  @override
  String get passwords_do_not_match => 'Parolalar eşleşmiyor';

  @override
  String get password_required_to_restore =>
      'Bu yedeği geri yüklemek için parola gereklidir.';

  @override
  String get backup_frequency => 'Yedekleme Sıklığı';

  @override
  String get backup_location => 'Yedekleme Konumu';

  @override
  String get backup_and_restore_warning_info =>
      'Yedeklerin başka yerlerde de kopyalarını tutmalısınız';

  @override
  String get every_6_hours => 'Her 6 Saatte Bir';

  @override
  String get every_12_hours => 'Her 12 Saatte Bir';

  @override
  String get daily => 'Günlük';

  @override
  String get every_2_days => 'Her 2 Günde Bir';

  @override
  String get weekly => 'Haftalık';

  @override
  String get restore_sync_question_title =>
      'Bu geri yükleme senkronize edilsin mi?';

  @override
  String get restore_sync_question_message_replace =>
      'Bu cihaz diğer cihazlarınızla senkronize oluyor. Geri yüklenen kütüphane şimdi yüklensin mi? Yedekte olanlar onlardakinin yerini alır; yedekte bulunmayan içerikler orada kalır. Yüklemezseniz hiçbir şey gönderilmez.';

  @override
  String get restore_sync_question_message_merge =>
      'Bu cihaz diğer cihazlarınızla senkronize oluyor. Bu geri yüklemenin değişiklikleri şimdi senkronize edilsin mi? Onlardaki daha yeni veriler korunur. Yapmazsanız sonraki senkronizasyonda gönderilir.';

  @override
  String get restore_sync_question_skip => 'Şimdi değil';

  @override
  String get restore_sync_question_confirm => 'Evet, senkronize et';

  @override
  String get restore_sync_disabled_question_title =>
      'Senkronizasyon devre dışı';

  @override
  String get restore_sync_disabled_question_message =>
      'Senkronizasyon kapalı. Yeniden açılıp geri yüklenen veriler gönderilsin mi?';

  @override
  String get restore_sync_question_reenable =>
      'Evet, etkinleştir ve senkronize et';

  @override
  String get restore_sync_question_keep_disabled => 'Kapalı tut';

  @override
  String get restore_sync_uploading =>
      'Geri yüklenen veriler senkronize ediliyor…';

  @override
  String get restore_sync_upload_success =>
      'Geri yüklenen veriler senkronize edildi';

  @override
  String get services => 'Hizmetler';

  @override
  String get tracking_warning_info =>
      'Okuduğun veya izlediğin bu sitelere gönderilir. Bir başlığı sayfasındaki Takip ile bağla.';

  @override
  String get use_page_tap_zones => 'Sayfa çevirmek için kenarlara dokunun';

  @override
  String get manage_trackers => 'Takipçileri yönet';

  @override
  String get restore => 'Geri Yükle';

  @override
  String get restore_here => 'Burada geri yükle';

  @override
  String get save_as => 'Farklı kaydet';

  @override
  String get backups => 'Yedekler';

  @override
  String get by_name => 'İsme Göre';

  @override
  String get chapter_order => 'Bölüm sırası';

  @override
  String get sort_in_order => 'Sırayla';

  @override
  String get sort_by_date => 'Tarihe göre';

  @override
  String get sort_by_group => 'Gruba göre';

  @override
  String get sort_first_to_last => 'İlkten sona';

  @override
  String get sort_last_to_first => 'Sondan ilke';

  @override
  String get sort_oldest_first => 'En eski önce';

  @override
  String get sort_newest_first => 'En yeni önce';

  @override
  String get sort_a_to_z => 'A\'dan Z\'ye';

  @override
  String get sort_z_to_a => 'Z\'den A\'ya';

  @override
  String get use_for_all_manga => 'Tüm mangalarda kullan';

  @override
  String get use_for_all_novels => 'Tüm romanlarda kullan';

  @override
  String get use_for_all_anime => 'Tüm animelerde kullan';

  @override
  String get default_order_changed => 'Varsayılan sıra değişti';

  @override
  String get installed => 'Yüklendi';

  @override
  String get auto_scroll => 'Otomatik Kaydırma';

  @override
  String get auto_scroll_continuous_only => 'Yalnızca kesintisiz modda okurken';

  @override
  String get video_audio => 'Ses';

  @override
  String get player => 'Oynatıcı';

  @override
  String get markEpisodeAsSeenSetting =>
      'Bölümün izlendiği olarak işaretleneceği nokta';

  @override
  String get mark_duplicate_chapters_read =>
      'Yinelenen bölüm numaralarını okundu işaretle';

  @override
  String get skip_read_chapters => 'Okunmuş bölümleri atla';

  @override
  String get skip_read_chapters_subtitle =>
      'Sonraki ve önceki bölüm, zaten okunmuş olanların üzerinden geçer.';

  @override
  String get skip_filtered_chapters => 'Filtrelenmiş bölümleri atla';

  @override
  String get skip_duplicate_chapters => 'Yinelenen bölümleri atla';

  @override
  String get skip_duplicate_chapters_subtitle =>
      'Her bölüm numarasının bir kopyasını oku; mümkünse aynı scanlator\'dan olanı.';

  @override
  String get default_playback_speed_length => 'Varsayılan oynatma hızı';

  @override
  String get updateProgressAfterReading =>
      'Okuduktan Sonra İlerlemeyi Güncelle';

  @override
  String get no_sources_installed => 'Hiçbir kaynak yüklü değil!';

  @override
  String get show_extensions => 'uzantıları göster';

  @override
  String get skip_back_forward_by => 'İleri ve geri atlama süresi';

  @override
  String get skip_back_forward_by_info =>
      'Oynatıcıda, kilitli ekranda ve sesli okumada';

  @override
  String get enable_auto_skip => 'Otomatik atla';

  @override
  String get aniskip_button_timeout => 'Atla düğmesi şu kadar kalır';

  @override
  String get skip_opening => 'Açılışı atla';

  @override
  String get skip_ending => 'Sonu atla';

  @override
  String get skip_recap => 'Özeti atla';

  @override
  String get openings_endings => 'Açılış ve kapanışlar';

  @override
  String get enable_auto_skip_info =>
      'Kapalıyken bunun yerine Atla düğmesi gösterilir';

  @override
  String get aniskip_about =>
      'Birçok anime için izleyicilerin işaretlediği zamanlar';

  @override
  String get aniskip_searching => 'Bu bölüm aranıyor…';

  @override
  String get aniskip_no_times => 'Bu bölüm için zaman yok';

  @override
  String get aniskip_no_show => 'Dizi bulunamadı';

  @override
  String get aniskip_failed => 'AniSkip\'e ulaşılamadı';

  @override
  String get aniskip_show => 'Dizi';

  @override
  String get own_skip_times => 'Bu dizinin kendi zamanları';

  @override
  String get own_skip_times_info => 'AniSkip\'te yoksa kullanılır.';

  @override
  String get skip_button_jumps => 'Atla düğmesi ilerletir';

  @override
  String get skip_part_opening => 'Açılış';

  @override
  String get skip_part_ending => 'Kapanış';

  @override
  String get skip_part_recap => 'Özet';

  @override
  String get skip_starts_at => 'Başlangıç';

  @override
  String get skip_ending_too_long =>
      'Atlanmadı: kapanış bölümün yarısından kısa olmalı';

  @override
  String get skip_ending_too_long_file =>
      'Atlanmadı: kapanış, dosyanın yarısından kısa olmalı';

  @override
  String get opening_skipped => 'Açılış atlandı';

  @override
  String get ending_skipped => 'Kapanış atlandı';

  @override
  String get recap_skipped => 'Özet atlandı';

  @override
  String get fullscreen => 'Tam ekran';

  @override
  String get fullscreen_wayland_info =>
      'Wayland altında açılışta uygulanmaz: pencereyi tam ekrana almak uygulamayı dondurabilir (bir Flutter hatası)';

  @override
  String get update_library => 'Kütüphaneyi güncelle';

  @override
  String get update_category => 'Kategoriyi güncelle';

  @override
  String library_update_progress(Object cur, num failed, Object max) {
    String _temp0 = intl.Intl.pluralLogic(
      failed,
      locale: localeName,
      other: ' · $failed başarısız',
      zero: '',
    );
    return '$cur / $max$_temp0';
  }

  @override
  String get library_update_running => 'Kütüphane zaten güncelleniyor';

  @override
  String get next_chapter => 'Sonraki bölüm';

  @override
  String get next_5_chapters => 'Sonraki 5 bölüm';

  @override
  String get next_10_chapters => 'Sonraki 10 bölüm';

  @override
  String get next_25_chapters => 'Sonraki 25 bölüm';

  @override
  String get all_chapters => 'Tüm bölümler';

  @override
  String get next_episode => 'Sonraki Bölüm';

  @override
  String get next_5_episodes => 'Sonraki 5 Bölüm';

  @override
  String get next_10_episodes => 'Sonraki 10 Bölüm';

  @override
  String get next_25_episodes => 'Sonraki 25 Bölüm';

  @override
  String get all_episodes => 'Tüm bölümler';

  @override
  String get cover_saved => 'Kapak kaydedildi';

  @override
  String get cover_save_failed => 'Kapak kaydedilemedi';

  @override
  String get cover_share_failed => 'Kapak paylaşılamadı';

  @override
  String get set_as_cover => 'Kapak olarak ayarla';

  @override
  String get use_this_as_cover_art => 'Bu resim kapak olarak kullanılsın mı?';

  @override
  String get save => 'Kaydet';

  @override
  String get picture_saved => 'Resim kaydedildi';

  @override
  String get picture_saved_to_photos => 'Resim Fotoğraflar\'a kaydedildi';

  @override
  String get cover_updated => 'Kapak güncellendi';

  @override
  String get cover_removed => 'Kapak kaldırıldı';

  @override
  String cover_too_large(String size) {
    return 'Kapak görseli 5 MB\'den büyük ($size MB), bu yüzden atlandı.';
  }

  @override
  String get all => 'Tümü';

  @override
  String tv_category_hidden(Object name) {
    return '“$name” gizlendi · göstermek için “Tümü” üzerinde OK\'u basılı tutun';
  }

  @override
  String get tv_no_hidden_categories => 'Gizli kategori yok';

  @override
  String get include_subtitles => 'Altyazıları dahil et';

  @override
  String get blend_mode_default => 'Varsayılan';

  @override
  String get blend_mode_multiply => 'Çarpma';

  @override
  String get blend_mode_screen => 'Ekran';

  @override
  String get blend_mode_overlay => 'Örtüşme';

  @override
  String get blend_mode_colorDodge => 'Renk soldurma';

  @override
  String get blend_mode_lighten => 'Aydınlat';

  @override
  String get blend_mode_colorBurn => 'Renk yakma';

  @override
  String get blend_mode_darken => 'Karart';

  @override
  String get blend_mode_difference => 'Fark';

  @override
  String get blend_mode_saturation => 'Doygunluk';

  @override
  String get blend_mode_softLight => 'Yumuşak ışık';

  @override
  String get blend_mode_plus => 'Artı';

  @override
  String get blend_mode_exclusion => 'Dışlama';

  @override
  String get custom_color_filter => 'Özel renk filtresi';

  @override
  String get color_filter_blend_mode => 'Renk filtresi karışım modu';

  @override
  String get enable_all => 'Tümünü Etkinleştir';

  @override
  String get disable_all => 'Tümünü Devre Dışı Bırak';

  @override
  String get font => 'Yazı Tipi';

  @override
  String font_download_failed(String name) {
    return '$name yazı tipi indirilemedi';
  }

  @override
  String get color => 'Renk';

  @override
  String get font_size => 'Yazı Boyutu';

  @override
  String get text => 'Metin';

  @override
  String get border => 'Kenarlık';

  @override
  String get background => 'Arka Plan';

  @override
  String get no_subtite_warning_message =>
      'Bu videoda altyazı parçaları olmadığı için etkisi yok';

  @override
  String get grid_size => 'Izgara boyutu';

  @override
  String n_per_row(Object n) {
    return '$n satır başına';
  }

  @override
  String get horizontal_continious => 'Yatay sürekli';

  @override
  String get edit_code => 'Kodu düzenle';

  @override
  String get subtitles_on_by_default => 'Altyazıları aç';

  @override
  String get subtitles_on_by_default_info =>
      'Kapalıyken bölümler, siz bir parça seçene kadar altyazısız başlar';

  @override
  String get use_libass => 'Biçimli altyazılar (ASS)';

  @override
  String get use_libass_info =>
      'Altyazıları kendi yazı tipi, renk ve konumlarıyla çizer. Kapalıyken hepsi sizin stilinizde düz metindir.';

  @override
  String get override_ass_subtitles => 'Kendi altyazı stilimi kullan';

  @override
  String get override_ass_subtitles_info =>
      'Boyut ve renklerinizi ASS dahil tüm altyazılara uygular. Kapalıyken altyazılar kendi stilini kullanır';

  @override
  String get torrent_stream => 'Torrent Akışı';

  @override
  String get add_torrent => 'Torrent ekle';

  @override
  String get enter_torrent_hint_text =>
      'Magnet veya torrent dosyası URL\'si girin';

  @override
  String get torrent_url => 'Torrent URL\'si';

  @override
  String get or => 'VEYA';

  @override
  String get advanced => 'Gelişmiş';

  @override
  String n_hour_ago(Object hour) {
    return '$hour saat önce';
  }

  @override
  String n_hours_ago(Object hours) {
    return '$hours saat önce';
  }

  @override
  String n_minute_ago(Object minute) {
    return '$minute dakika önce';
  }

  @override
  String n_minutes_ago(Object minutes) {
    return '$minutes dakika önce';
  }

  @override
  String n_day_ago(Object day) {
    return '$day gün önce';
  }

  @override
  String get now => 'şimdi';

  @override
  String get storage => 'Depolama';

  @override
  String get cache_cleared => 'Önbellek temizlendi';

  @override
  String get clear_cache => 'Önbelleği temizle';

  @override
  String get backup_source_accounts_info =>
      'Bir kaynağın ayarlarına yazılan hesaplar yalnızca yedeğin parolası varsa kaydedilir';

  @override
  String get backup_keys_and_sign_ins => 'Anahtarlar ve oturumlar';

  @override
  String get backup_keys_and_sign_ins_info =>
      'Takipçiler, çerezler, çeviri, yapay zekâ ve konuşma anahtarları';

  @override
  String get backup_keys_locked_note =>
      'Dosya bir parolayla kilitli. O parola olmadan kimse açamaz.';

  @override
  String get backup_lock_title => 'Bu yedeği kilitle';

  @override
  String get backup_lock_info =>
      'Bu parola olmadan dosyayı kimse açamaz, kütüphanenizi geri almak için bile. Güvenli bir yerde saklayın.';

  @override
  String get backup_use_saved_password => 'Yedek parolamı kullan';

  @override
  String get backup_creating => 'Yedek oluşturuluyor…';

  @override
  String get backup_opening => 'Yedek açılıyor…';

  @override
  String get backup_locked_keys_info =>
      'Bu yedekte anahtarlar ve oturumlar var. Kilitlendiği parolayı girin.';

  @override
  String get backup_damaged => 'Bu yedek dosyası hasarlı veya eksik.';

  @override
  String get backup_holds => 'Bu yedekte şunlar var:';

  @override
  String backup_sign_ins_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count oturum',
      one: '1 oturum',
    );
    return '$_temp0';
  }

  @override
  String backup_keys_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count anahtar',
      one: '1 anahtar',
    );
    return '$_temp0';
  }

  @override
  String backup_cookie_sites(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sitenin çerezleri',
      one: '1 sitenin çerezleri',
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
      other: '$count sitenin çerezleri',
      one: '1 sitenin çerezleri',
    );
    return '$_temp0';
  }

  @override
  String backup_differs(String names) {
    return 'Bu cihazda şunlar için farklı bilgiler var: $names.';
  }

  @override
  String get backup_keep_device => 'Bu cihazınkini tut';

  @override
  String get backup_use_file => 'Yedektekini kullan';

  @override
  String get backup_came_along => 'Geri yüklendi:';

  @override
  String get backup_nothing_came => 'Hiçbir oturum veya anahtar değişmedi.';

  @override
  String get backup_by_hand =>
      'Elle yapılacaklar: senkronizasyonu kullanıyorsanız yeniden eşleştirin; bölümlerinizi ve kitaplarınızı yeniden indirin veya içe aktarın; kitap okuyucuyu ayarlayın, her cihaz onun ayarlarını kendinde tutar.';

  @override
  String get backup_keys_not_saved =>
      'Bazı anahtarlar veya oturumlar bu cihaza kaydedilemedi. Ayarlar\'dan yeniden girin.';

  @override
  String get backup_password_missing =>
      'parola bu cihazda yok. \"Yedekleme ve senkronizasyon\" bölümünde yeniden belirleyin.';

  @override
  String get create => 'Oluştur';

  @override
  String get downloads_are_limited_to_wifi =>
      'İndirmeler yalnızca Wi-Fi ile sınırlıdır';

  @override
  String get android_proxy_server =>
      'Android Proxy Sunucusu (M-Extension-Server)';

  @override
  String get get_sync_server => 'Senkronizasyon Sunucusunu buradan alın';

  @override
  String get undefined => 'Tanımsız';

  @override
  String get remove_extensions_repo => 'Depo URL\'sini kaldır';

  @override
  String get url_cannot_be_empty => 'URL boş olamaz';

  @override
  String get repo_url => 'Depo adresi';

  @override
  String get invalid_url_format => 'Geçersiz URL formatı';

  @override
  String get repo_url_hint => 'Depo dizini veya sitesinin adresi';

  @override
  String get invalid_repo_source => 'Geçersiz kaynak - kaldırın';

  @override
  String get clear_all_sources => 'Tüm kaynakları temizle';

  @override
  String get clear_all_sources_msg =>
      'Bu, uygulamadaki tüm kaynakları tamamen temizleyecektir';

  @override
  String get clear_all_sources_confirm =>
      'Bu, yüklü uzantılar ve kod düzenleyicide yazdıklarınız dahil tüm kaynakları siler. Geri alınamaz. Devam edilsin mi?';

  @override
  String get sources_cleared => 'Kaynaklar temizlendi!';

  @override
  String get repo_added => 'Kaynak deposu eklendi!';

  @override
  String get repo_already_exists => 'Depo zaten mevcut!';

  @override
  String get add_repo => 'Depo eklensin mi?';

  @override
  String get add_repo_sources_to_add => 'Eklenecek uzantı listeleri:';

  @override
  String get add_repo_warning =>
      'Bu depolardaki uzantılar uygulamanın içinde çalışır. Yalnızca güvendiğiniz depoları ekleyin.';

  @override
  String get genre_search_library => 'Kütüphanede tür ara';

  @override
  String get genre_search_source => 'Kaynakta göz at';

  @override
  String get source_not_added => 'Kaynak kurulu değil';

  @override
  String get chapter_has_no_text => 'Bu bölümde metin yok.';

  @override
  String get load_own_subtitles => 'Kendi altyazılarınızı yükleyin...';

  @override
  String get search_subtitles => 'Çevrimiçi altyazı ara...';

  @override
  String get find_subtitles => 'Altyazı bul';

  @override
  String get subtitle_fits => 'Bu videoya uygun';

  @override
  String get subtitle_hearing => 'işitme engelliler için';

  @override
  String get subtitle_on_page => 'opens the site\'s page';

  @override
  String get subtitle_first_line => 'Birinci satır';

  @override
  String get subtitle_second_line => 'İkinci satır';

  @override
  String get subtitle_by_itself => 'Sonraki bölümün altyazılarını otomatik bul';

  @override
  String get subtitle_word_timeout => 'yanıt yok';

  @override
  String get subtitle_word_limit => 'sınır';

  @override
  String get subtitle_word_refused => 'reddedildi';

  @override
  String get subtitle_word_unreachable => 'çevrimdışı';

  @override
  String get subtitle_word_key => 'anahtar reddedildi';

  @override
  String get subtitle_switch_off => 'Kapat';

  @override
  String get subtitle_switch_on => 'Aç';

  @override
  String get subtitle_add_key => 'Anahtar ekle';

  @override
  String get subtitle_change_key => 'Anahtarı değiştir';

  @override
  String get subtitle_keys => 'Altyazı kaynaklarının anahtarları';

  @override
  String get subtitle_key_added => 'Eklendi';

  @override
  String get subtitle_key_missing => 'Eklenmedi';

  @override
  String get subtitle_key_unchecked => 'Kaydedildi, ancak şu an denetlenemedi';

  @override
  String get subtitle_key => 'Anahtar';

  @override
  String get subtitle_second_delay => 'İkinci satır gecikmesi';

  @override
  String get learning_line_back => 'Önceki satır';

  @override
  String get learning_line_again => 'Tekrar';

  @override
  String get learning_line_next => 'Sonraki satır';

  @override
  String get learning_hold_to_see => 'Satırı görmek için basılı tutun';

  @override
  String get learning_all_lines => 'Tüm satırlar';

  @override
  String get learning_search_lines => 'Satırlarda ara';

  @override
  String get learning_timing => 'Zamanlama';

  @override
  String get learning_tap_heard => 'Duyduğunuz satıra dokunun';

  @override
  String get learning_tap_heard_info =>
      'Video oynamayı sürdürür. Altyazılar bu satır şimdi gelecek şekilde kaydırılır.';

  @override
  String learning_later(String seconds) {
    return 'Şimdi dosyadakinden $seconds sn geç';
  }

  @override
  String learning_earlier(String seconds) {
    return 'Şimdi dosyadakinden $seconds sn erken';
  }

  @override
  String get learning_lines_so_far =>
      'Bu altyazı video dosyasının içinde, satırlar oynadıkça listelenir';

  @override
  String get learning_lines_pictures =>
      'Bu altyazılar resim olduğu için listelenemez';

  @override
  String get learning_lines_none => 'Açık altyazı yok';

  @override
  String get learning_no_words => 'Orada sözcük bulunamadı';

  @override
  String get learning_read_failed => 'Resim okunamadı';

  @override
  String extension_notes(Object notes) {
    return 'Notlar: $notes';
  }

  @override
  String get unsupported_repo => 'Bu depo desteklenen bir uzantı dizini değil.';

  @override
  String get adding_repo => 'Depo ekleniyor...';

  @override
  String get repo_unreachable =>
      'Depoya ulaşılamadı. Bağlantınızı kontrol edin.';

  @override
  String get end_of_chapter => 'Bölüm sonu';

  @override
  String get chapter_completed => 'Bölüm tamamlandı';

  @override
  String get continue_to_next_chapter =>
      'Sonraki bölümü okumak için kaydırmayı sürdürün';

  @override
  String get no_next_chapter => 'Sonraki bölüm yok';

  @override
  String get nothing_to_resume => 'Henüz sürdürülecek bir şey yok';

  @override
  String get you_have_finished_reading => 'Okumayı bitirdiniz';

  @override
  String get return_to_the_list_of_chapters => 'Bölüm listesine dön';

  @override
  String get read_next => 'Sıradakini oku';

  @override
  String get watch_next => 'Sıradakini izle';

  @override
  String count_left(int count) {
    return '$count kaldı';
  }

  @override
  String percent_left(int percent) {
    return '%$percent kaldı';
  }

  @override
  String n_downloaded(int count) {
    return '$count indirildi';
  }

  @override
  String n_unread(int count) {
    return '$count okunmamış';
  }

  @override
  String n_unwatched(int count) {
    return '$count izlenmemiş';
  }

  @override
  String get hwdec => 'Donanım kod çözücü';

  @override
  String get enable_hardware_accel => 'Donanım hızlandırma';

  @override
  String get enable_hardware_accel_info =>
      'Videolar takılıyor, bozuluyor veya çöküyorsa değiştirin';

  @override
  String get track_library_navigate => 'Kütüphanede göster';

  @override
  String get track_library_add_confirm =>
      'Bu içerik kütüphanenize eklensin mi?';

  @override
  String get tracker_not_signed_in =>
      'Oturum açılmadı. Ayarlar > Takip bölümünden oturum açın.';

  @override
  String tracker_linked(String tracker) {
    return '$tracker ile bağlandı';
  }

  @override
  String mark_range_as_read(String range) {
    return '$range okundu olarak işaretle';
  }

  @override
  String mark_range_as_watched(String range) {
    return '$range izlendi olarak işaretle';
  }

  @override
  String get tracker_unlink => 'Bağlantıyı kaldır';

  @override
  String get tracker_not_on_list => 'Listenizde yok';

  @override
  String get tracker_checking => 'Listeniz denetleniyor…';

  @override
  String get tracker_check_failed => 'Listeniz denetlenemedi';

  @override
  String tracker_add_as(String tracker) {
    return '$tracker listesine şu durumla ekle';
  }

  @override
  String tracker_at_episode(int number) {
    return '$number. bölümdesiniz';
  }

  @override
  String tracker_at_chapter(int number) {
    return '$number. bölümdesiniz';
  }

  @override
  String get tracker_is_this_it => 'Bu mu?';

  @override
  String get tracker_link_it => 'Evet, bağla';

  @override
  String get tracker_search_another => 'Başka bir tane ara';

  @override
  String get tracker_finished => 'Tamamlandı';

  @override
  String get format_ona => 'Web dizisi';

  @override
  String get format_movie => 'Film';

  @override
  String get format_tv => 'TV dizisi';

  @override
  String get format_special => 'Özel bölüm';

  @override
  String get format_music => 'Müzik videosu';

  @override
  String get format_one_shot => 'Tek bölümlük';

  @override
  String get format_light_novel => 'Hafif roman';

  @override
  String get tracker_airing => 'Yayında';

  @override
  String get tracker_not_out => 'Henüz çıkmadı';

  @override
  String tracker_aired_of(int aired, int count) {
    return '$count bölümün $aired tanesi';
  }

  @override
  String tracker_open_on(String tracker) {
    return '$tracker üzerinde aç';
  }

  @override
  String get tracker_stop_info => 'Sitedeki listeniz olduğu gibi kalır';

  @override
  String get tracker_remove_from_list => 'Listemden kaldır';

  @override
  String get tracker_remove_info => 'Oradaki durum, puan ve tarihleri siler';

  @override
  String tracker_removed(String tracker) {
    return '$tracker listenizden kaldırıldı';
  }

  @override
  String tracker_remove_failed(String tracker) {
    return '$tracker listenizden kaldırılamadı';
  }

  @override
  String tracker_stopped(String tracker) {
    return '$tracker üzerinde takip bırakıldı';
  }

  @override
  String tracker_season_entry(int number, String tracker) {
    return '$number. sezon, $tracker üzerinde ayrı bir kayıt';
  }

  @override
  String get tracker_link => 'Bağla';

  @override
  String tracker_link_season(int number) {
    return '$number. sezonu bağla';
  }

  @override
  String get tracker_link_all => 'Evet, hepsini bağla';

  @override
  String get tracker_link_all_seasons => 'Tüm sezonları bağla';

  @override
  String tracker_seasons_do_not_fit(String tracker) {
    return '$tracker üzerindeki sezonlar buradaki bölümlerle örtüşmüyor';
  }

  @override
  String tracker_seasons_not_loaded(String tracker) {
    return '$tracker üzerindeki sezonlar yüklenmedi';
  }

  @override
  String tracker_season_entries(String tracker, int entries, int episodes) {
    return '$tracker · $entries kayıt, $episodes bölüm';
  }

  @override
  String tracker_your_number_of(
    String kind,
    int here,
    int number,
    String season,
  ) {
    return 'Sizdeki $here, $season içinde $number numara';
  }

  @override
  String tracker_your_number(String kind, int here, int number) {
    return 'Sizdeki $here, $number numara';
  }

  @override
  String tracker_mark_before(int count) {
    return 'Öncesindeki $count tanesini tamamlandı işaretle';
  }

  @override
  String tracker_watched_up_to(int number) {
    return 'Burada $number numaraya kadar izlediniz';
  }

  @override
  String tracker_other_seasons(int count) {
    return '$count diğer sezon';
  }

  @override
  String tracker_episode_range(int first, int last) {
    return '$first - $last';
  }

  @override
  String tracker_begins_at(int number) {
    return '$number. bölümden başlar';
  }

  @override
  String get tracker_begins_title => 'Başladığı bölüm';

  @override
  String tracker_later_seasons(int count) {
    return '$count sonraki sezon';
  }

  @override
  String tracker_earlier_seasons(int count) {
    return '$count önceki sezon';
  }

  @override
  String get tracker_tab_series_movies => 'Diziler ve filmler';

  @override
  String get track_library_switch => 'Başka bir takipçiye geç';

  @override
  String get go_back => 'Geri dön';

  @override
  String get enable_discord_rpc => 'Discord RPC\'yi etkinleştir';

  @override
  String get hide_discord_rpc_incognito => 'Gizli modda Discord RPC\'yi gizle';

  @override
  String get rpc_show_reading_watching_progress =>
      'Discord\'da mevcut bölümü göster (yeniden başlatma gerektirir)';

  @override
  String get rpc_show_title => 'Discord\'da mevcut içeriğin adını göster';

  @override
  String get rpc_show_cover_image => 'Discord\'da mevcut kapak resmini göster';

  @override
  String get enable_mpv => 'mpv gölgelendiricilerini / betiklerini etkinleştir';

  @override
  String get custom_buttons_need_mpv =>
      'Özel düğmeler yalnızca bu açıkken çalışır. Gelişmiş\'i açmak için dokunun.';

  @override
  String get mpv_info => 'mpv/scripts/ altında .js betiklerini destekler';

  @override
  String get mpv_redownload => 'mpv dosyalarını geri yükle';

  @override
  String get mpv_redownload_info =>
      'Eski yapılandırma dosyalarını yenileriyle değiştirir';

  @override
  String get mpv_download =>
      'mpv\'nin ayar dosyalarına ihtiyacı var. Şimdi eklensin mi?';

  @override
  String get mpv_reset_message =>
      'Bu; mpv.conf, input.conf, gölgelendiriciler ve betikleri uygulamayla gelenlerle değiştirir. Yaptığınız değişiklikler kaybolur.';

  @override
  String get mpv_config_ready => 'MPV yapılandırma dosyaları hazır';

  @override
  String get mpv_config_folder_failed =>
      'mpv klasörü açılamadı. Uygulamanın depolamayı kullanabildiğini kontrol edin.';

  @override
  String get custom_buttons => 'Özel düğmeler';

  @override
  String get custom_buttons_info =>
      'Özel düğmelerle Lua kodu çalıştırın. Yalnızca güvendiğiniz kodu ekleyin';

  @override
  String get custom_buttons_edit => 'Özel düğmeleri düzenle';

  @override
  String get custom_buttons_add => 'Özel düğme ekle';

  @override
  String get custom_buttons_added => 'Özel düğme eklendi!';

  @override
  String get custom_buttons_delete => 'Özel düğmeyi sil';

  @override
  String get custom_buttons_text => 'Düğme metni';

  @override
  String get custom_buttons_text_req => 'Düğme metni gerekli';

  @override
  String get custom_buttons_js_code => 'Lua kodu';

  @override
  String get custom_buttons_js_code_req => 'Lua kodu gerekli';

  @override
  String get custom_buttons_js_code_long => 'Lua kodu (uzun basışta)';

  @override
  String get custom_buttons_startup => 'Lua kodu (başlangıçta)';

  @override
  String get custom_buttons_add_warning =>
      'Bu düğme aşağıdaki Lua kodunu video oynatıcıda çalıştırır; bu kod dosyalarınıza erişebilir ve program çalıştırabilir. Yalnızca bu bağlantının kaynağına güveniyorsanız ekleyin.';

  @override
  String get enable_gpu_next => 'gpu-next\'i etkinleştir (sadece Android)';

  @override
  String get enable_gpu_next_info => 'Yeni video işleme motoru';

  @override
  String get debanding => 'Debanding';

  @override
  String get debanding_none => 'Yok';

  @override
  String get use_yuv420p => 'YUV420P piksel formatını kullan';

  @override
  String get use_yuv420p_info =>
      'Bazı video codec\'lerinde siyah ekranları düzeltebilir, kalite pahasına performansı da artırabilir';

  @override
  String get audio_preferred_languages => 'Tercih edilen diller';

  @override
  String get audio_languages_help =>
      'Birden fazla ses parçası olan video, bu dillerden sahip olduğu ilkiyle başlar.';

  @override
  String get enable_audio_pitch_correction =>
      'Ses perdesi düzeltmeyi etkinleştir';

  @override
  String get enable_audio_pitch_correction_info =>
      'Daha yüksek hızlarda sesin tiz, daha düşük hızlarda pes olmasını önler';

  @override
  String get audio_channels => 'Ses kanalları';

  @override
  String get audio_channels_auto => 'Otomatik';

  @override
  String get audio_channels_auto_safe => 'Otomatik (güvenli)';

  @override
  String get audio_channels_mono => 'Mono';

  @override
  String get audio_channels_stereo => 'Stereo';

  @override
  String get audio_channels_reverse_stereo => 'Ters stereo';

  @override
  String get volume_boost_cap => 'Ses yükseltme sınırı';

  @override
  String get subtitle_delay => 'Gecikme';

  @override
  String get subtitle_timing => 'Altyazı zamanlaması';

  @override
  String get timing => 'Zamanlama';

  @override
  String get audio_delay => 'Ses gecikmesi';

  @override
  String get audio_delay_subtitle =>
      'Sesi görüntüye göre daha geç (pozitif) veya daha erken (negatif) çalar. Bölümler arasında korunur.';

  @override
  String get subtitle_speed => 'Hız';

  @override
  String get tracks => 'Parçalar';

  @override
  String get playback_speed => 'Oynatma hızı';

  @override
  String get shaders => 'Gölgelendiriciler';

  @override
  String get stats_toggle => 'İstatistikleri aç/kapat';

  @override
  String stats_page(int page) {
    return 'İstatistik sayfası $page';
  }

  @override
  String get clear_shaders => 'Gölgelendiricileri temizle';

  @override
  String get video_fit => 'Sığdır';

  @override
  String get calendar_info =>
      'Tarihler kaynaktan, Bangumi\'den veya AniList\'ten gelir. Hiçbiri vermezse tarih önceki yayınlardan tahmin edilir.';

  @override
  String in_n_day(Object days) {
    return '$days gün içinde';
  }

  @override
  String in_n_days(Object days) {
    return '$days gün içinde';
  }

  @override
  String get clear_library => 'Kütüphaneyi temizle';

  @override
  String get clear_library_desc =>
      'Tüm manga, anime ve/veya roman girişlerini temizlemeyi seçin';

  @override
  String watch_order_source_community_list(String name, String author) {
    return '$author tarafından $name';
  }

  @override
  String watch_order_source_official_collection(String name) {
    return 'Resmî Trakt koleksiyonu: $name';
  }

  @override
  String watch_order_source_trakt_collection(String name) {
    return 'Trakt koleksiyonu: $name';
  }

  @override
  String watch_order_source_seasons(String title) {
    return '$title sezonları';
  }

  @override
  String get watch_order_select_source => 'Sıra kaynağı';

  @override
  String get watch_order_incomplete => 'Bazı içerikler eksik olabilir';

  @override
  String watch_order_season(int number) {
    return 'Sezon $number';
  }

  @override
  String watch_order_episode(int number) {
    return 'Bölüm $number';
  }

  @override
  String get local_folder_structure => 'Yerel klasör yapısı';

  @override
  String get local_folder => 'Yerel klasörler';

  @override
  String get add_local_folder => 'Yerel klasör ekle';

  @override
  String get rescan_local_folder => 'Tüm yerel klasörleri şimdi yeniden tara';

  @override
  String get clear_local_library => 'Yerel kütüphaneyi temizle';

  @override
  String get clear_local_library_desc =>
      'Yerel klasör ve arşiv girdilerini kütüphaneden kaldırın';

  @override
  String get clear_local_library_msg =>
      'Yerel klasör ve arşiv girdileri kütüphaneden kaldırılacak. Klasör içeriklerinin okuma ilerlemesi korunur ve sonraki tarama onları geri eklemez. İçe aktarılan içerikler, uygulamanın sakladığı dosya kopyalarıyla birlikte silinir; klasörlerinizdeki dosyalar kalır.';

  @override
  String get custom => 'Özel';

  @override
  String failed_to_create_cbz(Object error) {
    return 'CBZ oluşturulamadı: $error';
  }

  @override
  String error_reading_cover_image(Object error) {
    return 'Kapak resmi okunamadı: $error';
  }

  @override
  String error_reading_metadata(Object error) {
    return 'Meta veri okunamadı: $error';
  }

  @override
  String error_reading_chapter_cover_image(Object error) {
    return 'Bölüm kapağı okunamadı: $error';
  }

  @override
  String error_reading_archive_cover_image(Object error) {
    return 'Arşiv kapağı okunamadı: $error';
  }

  @override
  String error_getting_local_library(Object error) {
    return 'Yerel kütüphane alınamadı: $error';
  }

  @override
  String get export_metadata => 'Meta verileri dışa aktar';

  @override
  String get exported => 'Dışa aktarıldı';

  @override
  String failed_to_export_metadata(Object error) {
    return 'Meta veri dışa aktarılamadı: $error';
  }

  @override
  String get cloudflare_resolution_webview_server_start_failed =>
      'Cloudflare çözüm sunucusu başlatılamadı.';

  @override
  String get cloudflare_add_bypass_url =>
      'Cloudflare denetimi. Ayarlar > Kaynaklar bölümüne bir atlatma URL\'si ekleyin.';

  @override
  String tracker_token_expired(Object tracker) {
    return '$tracker belirtecinin süresi doldu';
  }

  @override
  String get video_list_empty => 'Video listesi boş';

  @override
  String get video_ended_early => 'Video erken bitti';

  @override
  String get show_controls => 'Kontrolleri göster';

  @override
  String get hide_controls => 'Kontrolleri gizle';

  @override
  String could_not_launch_url(Object url) {
    return '$url açılamadı';
  }

  @override
  String get text_align => 'Metin Hizalama';

  @override
  String get text_align_left => 'Sola hizala';

  @override
  String get text_align_center => 'Ortala';

  @override
  String get text_align_right => 'Sağa hizala';

  @override
  String get text_align_justify => 'İki yana yasla';

  @override
  String get line_height => 'Satır Yüksekliği';

  @override
  String get show_scroll_percentage => 'Kaydırma Yüzdesini Göster';

  @override
  String get remove_extra_paragraph_spacing =>
      'Ekstra Paragraf Aralığını Kaldır';

  @override
  String select_label_color(Object label) {
    return '$label Rengini Seç';
  }

  @override
  String get default_user_agent => 'Varsayılan Kullanıcı Aracısı';

  @override
  String get forceLandscapeMode => 'Yatay Modu Zorla';

  @override
  String get remember_player_volume => 'Ses düzeyini hatırla';

  @override
  String get picture_in_picture => 'Resim İçinde Resim';

  @override
  String get pip_on_leave => 'Uygulamadan çıkınca Resim İçinde Resim';

  @override
  String get pip_on_leave_info =>
      'Ana ekrana dönünce video küçük bir pencerede oynamayı sürdürür';

  @override
  String get keep_audio_in_background => 'Sesi arka planda çalmayı sürdür';

  @override
  String get keep_audio_in_background_info =>
      'Telefonu kilitlediğinizde veya Resim İçinde Resim olmadan uygulamadan çıktığınızda ses sürer ve kilitli ekrandan denetlenir. Kapalıyken video siz dönene dek duraklar.';

  @override
  String get remember_player_volume_subtitle =>
      'Her bölüm, bir önceki bölümün bittiği ses düzeyinde başlar';

  @override
  String get remember_player_brightness => 'Parlaklığı hatırla';

  @override
  String get dns_over_https => 'DNS-over-HTTPS (DoH)';

  @override
  String get dns_provider => 'DNS Sağlayıcısı';

  @override
  String get tracked => 'Takip ediliyor';

  @override
  String get auth_unlock_msg =>
      'Tabiyomi\'nin kilidini açmak için kimliğinizi doğrulayın';

  @override
  String get app_locked => 'Tabiyomi kilitli';

  @override
  String get authenticating => 'Kimlik doğrulanıyor...';

  @override
  String get lock => 'Kilitle';

  @override
  String get unlock => 'Kilidi aç';

  @override
  String get reader_locked_hint =>
      'Ekran kilitli. Açmak için basılı tutup asma kilide dokunun.';

  @override
  String get security => 'Güvenlik';

  @override
  String get auth_to_change_security_setting =>
      'Güvenlik ayarlarını değiştirmek için kimliğinizi doğrulayın';

  @override
  String get auth_locked_out =>
      'Çok fazla deneme. Biraz bekleyin veya önce cihazınızın kilidini parolayla açın.';

  @override
  String get auth_failed => 'Kimliğiniz doğrulanamadı. Yeniden deneyin.';

  @override
  String get app_lock => 'Uygulama Kilidi';

  @override
  String get app_lock_delay => 'Şu süreden sonra kilitle';

  @override
  String get app_lock_delay_immediately => 'Uygulamadan çıkıldığında';

  @override
  String app_lock_delay_minutes(int n) {
    return '$n dk uzakta';
  }

  @override
  String get app_lock_delay_launch_only => 'Yalnızca uygulama başladığında';

  @override
  String get secure_screen => 'Güvenli ekran';

  @override
  String get secure_screen_subtitle =>
      'Uygulamayı uygulama değiştiricide gizler.';

  @override
  String get secure_screen_subtitle_android =>
      'Uygulamayı uygulama değiştiricide, ekran görüntülerinde ve kayıtlarında gizler.';

  @override
  String get secure_screen_never => 'Asla';

  @override
  String get secure_screen_incognito => 'Gizli modda';

  @override
  String get secure_screen_always => 'Her zaman';

  @override
  String get background_work => 'Arka plan işlemleri';

  @override
  String get background_work_in_progress => 'Çalışıyor…';

  @override
  String get background_downloading => 'İndiriliyor';

  @override
  String get background_updating_library => 'Kütüphane güncelleniyor';

  @override
  String get background_restoring => 'Yedek geri yükleniyor';

  @override
  String get background_syncing => 'Senkronize ediliyor';

  @override
  String get background_casting => 'TV\'ye yayınlanıyor';

  @override
  String get background_cancel_downloads => 'İndirmeleri iptal et';

  @override
  String get background_stop_update => 'Güncellemeyi durdur';

  @override
  String get hide_notification_content => 'Bildirim içeriğini gizle';

  @override
  String get hide_notification_content_subtitle =>
      'Bildirimler, uygulamanın ne yaptığını serileri veya bölümleri adlandırmadan belirtir';

  @override
  String get require_biometric_or_device_credential =>
      'Uygulamayı açmak için biyometrik kimlik doğrulamak veya cihaz kimlik bilgileri gerekir';

  @override
  String get biometric_or_device_credential_not_available =>
      'Biyometrik kimlik doğrulama bu cihazda kullanılamaz';

  @override
  String get app_lock_description =>
      'Uygulamayı açtığınızda ve ayarladığınız süreden sonra geri döndüğünüzde kilidi açmanızı ister.';

  @override
  String get keep_screen_on => 'Ekranı Açık Tut';

  @override
  String get webtoon_side_padding => 'Webtoon yan boşluğu';

  @override
  String get show_page_gaps => 'Sayfa Boşluklarını Göster';

  @override
  String get invert_colors => 'Renkleri Ters Çevir';

  @override
  String get grayscale => 'Gri Tonlama';

  @override
  String get brightness => 'Parlaklık';

  @override
  String get video_filters => 'Video filtreleri';

  @override
  String get video_filter_contrast => 'Kontrast';

  @override
  String get video_filter_saturation => 'Doygunluk';

  @override
  String get video_filter_gamma => 'Gama';

  @override
  String get video_filter_hue => 'Ton';

  @override
  String get volume => 'Ses düzeyi';

  @override
  String get contrast => 'Kontrast';

  @override
  String get saturation => 'Doyum';

  @override
  String get navigation_layout => 'Gezinme düzeni';

  @override
  String get nav_layout_default => 'Varsayılan';

  @override
  String get nav_layout_l_shaped => 'L Şekil';

  @override
  String get nav_layout_kindle => 'Kindle';

  @override
  String get nav_layout_edge => 'Kenar';

  @override
  String get nav_layout_right_and_left => 'Sağ ve Sol';

  @override
  String get nav_layout_disabled => 'Devre dışı';

  @override
  String get color_enhancements => 'Renk İyileştirmeleri';

  @override
  String get total => 'Toplam';

  @override
  String get mean_per_title => 'İçerik başına ortalama';

  @override
  String get completion_rate => 'Tamamlanma oranı';

  @override
  String get watching_time => 'İzleme süresi';

  @override
  String get reading_time => 'Okuma süresi';

  @override
  String duration_days(int count) {
    return '$count g';
  }

  @override
  String duration_hours(int count) {
    return '$count sa';
  }

  @override
  String duration_minutes(int count) {
    return '$count dk';
  }

  @override
  String minutes_seconds(int minutes, int seconds) {
    return '$minutes dk $seconds sn';
  }

  @override
  String get read_percentage => 'Okuma yüzdesi';

  @override
  String get watched_percentage => 'İzleme yüzdesi';

  @override
  String get entries => 'İçerikler';

  @override
  String get android_proxy_server_mihon => 'Android Proxy Sunucusu (Mihon)';

  @override
  String get android_proxy_server_mihon_description =>
      'Mihon uzantılarını kullanmak için gereken proxy sunucusunu indirin ve yapılandırın';

  @override
  String get mihon_proxy_server => 'Mihon proxy sunucusu';

  @override
  String get extension_server_intro_with_jre =>
      'Mihon uzantılarını kullanmadan önce proxy sunucu paketini indirin. Paket, JRE ve uzantı sunucusu JAR dosyasını içerir.';

  @override
  String get checking_files => 'Dosyalar kontrol ediliyor';

  @override
  String get files_installed => 'Dosyalar yüklendi';

  @override
  String get files_missing => 'Dosyalar eksik';

  @override
  String get update_files => 'Dosyaları güncelle';

  @override
  String get up_to_date => 'Güncel';

  @override
  String get detect_files_in_selected_folder =>
      'Seçilen klasördeki dosyaları algıla';

  @override
  String get preparing_download => 'İndirme hazırlanıyor...';

  @override
  String get install_location => 'Yükleme konumu';

  @override
  String get jre_executable => 'JRE yürütülebilir dosyası';

  @override
  String get extension_server_jar => 'Uzantı sunucusu JAR\'ı';

  @override
  String get installed_version => 'Yüklü sürüm';

  @override
  String get latest_version => 'Son sürüm';

  @override
  String get set_proxy_address => 'Proxy adresini ayarla';

  @override
  String get no_newer_proxy_server_release_available =>
      'Daha yeni bir proxy sunucusu sürümü mevcut değil.';

  @override
  String get could_not_check_proxy_server_updates =>
      'Proxy sunucusu güncellemeleri kontrol edilemedi.';

  @override
  String get downloaded_bundle_missing_expected_files =>
      'İndirilen paket beklenen dosyaları içermiyor.';

  @override
  String get extension_server_files_ready => 'Uzantı sunucusu dosyaları hazır.';

  @override
  String get select_extension_server_folder =>
      'Uzantı sunucusu klasörünü seçin';

  @override
  String get selected_folder_does_not_exist => 'Seçilen klasör mevcut değil.';

  @override
  String get no_extension_server_files_found_in_selected_folder =>
      'Seçilen klasörde uzantı sunucusu dosyası bulunamadı.';

  @override
  String get extension_server_files_linked =>
      'Uzantı sunucusu dosyaları bağlandı.';

  @override
  String get extension_server_action_failed =>
      'Bu işe yaramadı. Bağlantınızı ve klasörün yazılabilir olduğunu kontrol edip yeniden deneyin.';

  @override
  String get proxy_server_ip_hint =>
      'Sunucu IP\'si (örn. 10.0.0.5 veya https://example.com)';

  @override
  String get not_configured => 'Yapılandırılmadı';

  @override
  String get stop => 'Durdur';

  @override
  String get webview => 'Web görünümü';

  @override
  String get website => 'Web sitesi';

  @override
  String get sort_and_display => 'Sıralama ve görünüm';

  @override
  String get groups => 'Gruplar';

  @override
  String go_to_number(String number) {
    return '$number numaraya git';
  }

  @override
  String get go_to_chapter => 'Bölüme git';

  @override
  String get go_to_episode => 'Bölüme git';

  @override
  String get number_word => 'Numara';

  @override
  String get go => 'Git';

  @override
  String get not_installed => 'kurulu değil';

  @override
  String get read_more => 'Devamı';

  @override
  String get read_less => 'Daha az';

  @override
  String get tts => 'Metinden Sese';

  @override
  String get tts_speed => 'Hız';

  @override
  String get tts_pitch => 'Perde';

  @override
  String get tts_read_on => 'Sonraki bölümü de oku';

  @override
  String get tts_language => 'Dil';

  @override
  String get tts_stop => 'Durdur';

  @override
  String get tts_play => 'Oynat';

  @override
  String get tts_pause => 'Duraklat';

  @override
  String get tts_previous => 'Önceki cümle';

  @override
  String get tts_next => 'Sonraki cümle';

  @override
  String tts_error(String message) {
    return 'Sesli okuma başarısız: $message';
  }

  @override
  String book_gloss_download(String size) {
    return 'Sözcük anlamları için sözlüğü indir ($size)';
  }

  @override
  String get story_so_far => 'Şimdiye kadar olanlar';

  @override
  String get bar_story => 'Hikâye';

  @override
  String get story_who => 'Bu kim?';

  @override
  String story_up_to_chapter(String chapter) {
    return '$chapter. bölüme kadar';
  }

  @override
  String story_first_seen(String chapter) {
    return 'ilk kez $chapter. bölümde';
  }

  @override
  String get story_up_to_page => 'Bu sayfaya kadar';

  @override
  String story_last_read(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: 'En son $weeks hafta önce okundu',
      one: 'En son 1 hafta önce okundu',
    );
    return '$_temp0';
  }

  @override
  String get story_all_places => 'Tüm yerler';

  @override
  String get story_ask_more => 'Daha fazla sor';

  @override
  String get story_longer => 'Daha uzun';

  @override
  String get story_nothing => 'Bu sayfaya kadar dayanılacak bir metin yok';

  @override
  String story_sent(String service) {
    return '$service kitabın bu sayfaya kadarki bölümlerini, adını ve yazarını ve sorularınızı alır.';
  }

  @override
  String get story_sent_free =>
      'Google, ücretsiz anahtarlarla gönderilenleri ürünlerini geliştirmek için kullanabilir.';

  @override
  String get tts_dialogue_voice => 'Diyalog sesi';

  @override
  String get tts_dialogue_voice_info => 'Tırnak içindekiler için başka bir ses';

  @override
  String get tts_dialogue_voice_off => 'Her şeyi tek ses okur';

  @override
  String tts_paragraph_progress(Object current, Object total) {
    return 'Paragraf $current / $total';
  }

  @override
  String get tts_default => 'Varsayılan';

  @override
  String get tts_azure => 'Azure sesleri';

  @override
  String get tts_azure_about =>
      'Ücretsiz kendi anahtarınızla Ava, Andrew, 晓晓 ve 云希 gibi doğal sesler';

  @override
  String get tts_azure_key => 'Konuşma anahtarı';

  @override
  String get tts_azure_region => 'Bölge';

  @override
  String get tts_azure_check => 'Denetle';

  @override
  String tts_azure_ok(int count) {
    return 'Anahtar çalışıyor: $count ses kullanılabilir.';
  }

  @override
  String tts_azure_usage(String used) {
    return 'Bu ay: 500.000 ücretsiz karakterin $used tanesi kullanıldı';
  }

  @override
  String get tts_azure_help =>
      'Azure portalında bir Speech kaynağı oluşturun; ücretsiz F0 katmanı ayda 500.000 karakter sunar.';

  @override
  String tts_azure_fallback(String message) {
    return 'Azure sesi kullanılamıyor, sistem sesi okumayı sürdürüyor: $message';
  }

  @override
  String get azure_fail_key =>
      'Azure Speech anahtarı reddetti. Anahtarı ve bölgeyi kontrol edin.';

  @override
  String get azure_fail_refused =>
      'Azure Speech isteği reddetti: anahtar, bölge veya ayın ücretsiz karakterleri.';

  @override
  String get azure_fail_limit =>
      'Azure Speech kotasına veya istek sınırına ulaşıldı.';

  @override
  String get azure_fail_voice =>
      'Azure Speech isteği kabul etmedi; sesin bu bölgede bulunduğunu kontrol edin.';

  @override
  String get azure_fail_timeout => 'Azure Speech zaman aşımına uğradı.';

  @override
  String get azure_fail_network =>
      'Azure Speech\'e ulaşılamadı. Bağlantıyı ve bölgeyi kontrol edin.';

  @override
  String azure_fail_other(String reason) {
    return 'Azure Speech hatası: $reason';
  }

  @override
  String get azure_fail_list => 'Azure Speech okunamayan bir liste gönderdi.';

  @override
  String get azure_fail_no_audio => 'Azure Speech ses göndermedi.';

  @override
  String get azure_fail_key_removed => 'Azure Speech anahtarı kaldırıldı.';

  @override
  String get tts_fail_refused => 'Sistem metni kabul etmedi.';

  @override
  String get tts_fail_no_voice => 'Bu cihazda yüklü bir ses yok.';

  @override
  String tts_fail_keep_audio(String reason) {
    return 'Ses kaydedilemedi: $reason';
  }

  @override
  String get tts_fail_read_audio => 'Ses dosyası okunamadı.';

  @override
  String tts_fail_play_audio(String reason) {
    return 'Ses çalınamadı: $reason';
  }

  @override
  String no_images_in_folder(String path) {
    return 'Klasörde görsel yok: $path';
  }

  @override
  String no_images_in_archive(String path) {
    return 'Arşivde görsel yok: $path';
  }

  @override
  String get book_not_a_book => 'Kitap dosyası değil';

  @override
  String get book_no_package => 'Paket belgesi yok';

  @override
  String book_part_unreadable(String part) {
    return '$part okunamıyor';
  }

  @override
  String image_not_loaded(String name) {
    return 'Görsel yüklenemedi: $name';
  }

  @override
  String get webtoon_disable_zoom_out => 'Uzun şeritlerde uzaklaştırma yok';

  @override
  String get webtoon_double_tap_zoom_enabled =>
      'Webtoon yakınlaştırma için çift dokun';

  @override
  String get navigate_to_pan => 'Çevirmeden önce sayfada kaydır';

  @override
  String get navigate_to_pan_subtitle =>
      'Sayfa çevirme önce yakınlaştırılmış sayfada ilerler';

  @override
  String get split_wide_pages => 'Geniş sayfaları böl';

  @override
  String get dual_page_invert => 'Bölünen yarım sayfaları ters çevir';

  @override
  String get dual_page_rotate_to_fit => 'Sığdırmak için döndür';

  @override
  String get dual_page_rotate_to_fit_invert => 'Döndürme yönünü tersine çevir';

  @override
  String get double_page_single_first_page => 'İlk sayfa tekli';

  @override
  String get double_page_single_first_page_subtitle =>
      'Çift sayfa modunda ilk sayfayı tek başına göster';

  @override
  String get double_page_auto => 'Otomatik çift sayfa';

  @override
  String get double_page_auto_subtitle =>
      'Yatay modda otomatik olarak çift sayfa moduna geç';

  @override
  String get landscape_zoom => 'Otomatik yatay yakınlaştırma';

  @override
  String get zoom_start_position => 'Yakınlaştırma başlangıç konumu';

  @override
  String get zoom_start_left => 'Sol';

  @override
  String get zoom_start_right => 'Sağ';

  @override
  String get zoom_start_center => 'Orta';

  @override
  String get tapping_inversion => 'Dokunma tersine çevirme';

  @override
  String get tapping_inversion_none => 'Hiçbiri';

  @override
  String get tapping_inversion_horizontal => 'Yatay';

  @override
  String get tapping_inversion_vertical => 'Dikey';

  @override
  String get tapping_inversion_both => 'Her ikisi';

  @override
  String get flash_on_page_change => 'Sayfa geçişinde yanıp sönme';

  @override
  String get flash_on_page_change_subtitle => 'AMOLED iz önleme yardımcısı';

  @override
  String get flash_color => 'Yanıp sönme rengi';

  @override
  String get flash_color_black => 'Siyah';

  @override
  String get flash_color_white => 'Beyaz';

  @override
  String get flash_color_white_black => 'Beyaz & Siyah';

  @override
  String get show_navigation_overlay_on_start =>
      'Açılışta dokunma bölgelerini göster';

  @override
  String get reader_hide_threshold => 'Kontrolleri gizleyen kaydırma';

  @override
  String get reader_hide_threshold_highest => 'En kısa (5 px)';

  @override
  String get reader_hide_threshold_high => 'Kısa (13 px)';

  @override
  String get reader_hide_threshold_low => 'Uzun (31 px)';

  @override
  String get reader_hide_threshold_lowest => 'En uzun (47 px)';

  @override
  String get error_no_pages_available => 'Hata: kullanılabilir sayfa yok';

  @override
  String get app_ui_scale => 'Metin boyutu';

  @override
  String get app_ui_scale_subtitle =>
      'Metinleri, düğmeleri ve simgeleri büyütür veya küçültür';

  @override
  String get allow_concurrent_downloads => 'Eş zamanlı indirmelere izin ver';

  @override
  String get allow_concurrent_downloads_subtitle =>
      'Birkaç kaynaktan aynı anda indirir. Her kaynak yine tek seferde bir bölüm indirir.';

  @override
  String get download_delay => 'İndirme gecikmesi';

  @override
  String get download_delay_subtitle =>
      'Kapalı. Kaynakları yormamak için bölümler arasına rastgele değişen bir bekleme ekleyin.';

  @override
  String get save_search => 'Aramayı kaydet';

  @override
  String get saved_searches => 'Kaydedilen aramalar';

  @override
  String get enter_search_to_save_first => 'Kaydedilecek bir arama girin';

  @override
  String get no_saved_searches =>
      'Bu kaynak için kaydedilen arama henüz yok.\nBir arama yapın, ardından \"Aramayı kaydet\" i seçin.';

  @override
  String get source => 'Kaynak';

  @override
  String get something_went_wrong => 'Bir şeyler ters gitti';

  @override
  String get failed_offline => 'İnternet bağlantısı yok';

  @override
  String get failed_offline_advice =>
      'Yeniden bağlandığınızda kendiliğinden yüklenir.';

  @override
  String failed_not_answering(String name) {
    return '$name yanıt vermiyor';
  }

  @override
  String get failed_not_answering_advice =>
      'Kısa süreliğine kapalı olabilir. Bu cihazda bir sorun yok.';

  @override
  String get startup_failed => 'Tabiyomi başlatılamadı';

  @override
  String sources_with_no_results(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sonuçsuz $count kaynak',
      one: 'Sonuçsuz 1 kaynak',
    );
    return '$_temp0';
  }

  @override
  String sources_not_loaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kaynak yüklenmedi',
    );
    return '$_temp0';
  }

  @override
  String sources_answered(int done, int total) {
    return '$total kaynaktan $done yanıt verdi';
  }

  @override
  String get no_titles_match => 'Eşleşen başlık yok';

  @override
  String get search_by_hand => 'Elle ara';

  @override
  String get change_try_another_name => 'Başka bir ad dene';

  @override
  String change_other_titles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kaynak başka başlıklar buldu',
      one: '1 kaynak başka başlıklar buldu',
    );
    return '$_temp0';
  }

  @override
  String change_searching(String name, int count) {
    return '$name ve $count kaynak daha arıyor';
  }

  @override
  String change_searching_one(String name) {
    return '$name hâlâ arıyor';
  }

  @override
  String change_newest(String date) {
    return 'en yeni $date';
  }

  @override
  String change_and(String list, String last) {
    return '$list ve $last';
  }

  @override
  String change_only(String ranges) {
    return 'Yalnızca $ranges';
  }

  @override
  String change_lacks_episode(String number) {
    return '$number. bölüm yok';
  }

  @override
  String change_lacks_chapter(String number) {
    return '$number. bölüm yok';
  }

  @override
  String change_has_episode(String number) {
    return '$number. bölümün var';
  }

  @override
  String change_has_chapter(String number) {
    return '$number. bölümün var';
  }

  @override
  String change_at_episode(String number) {
    return '$number. bölümdesin';
  }

  @override
  String change_at_chapter(String number) {
    return '$number. bölümdesin';
  }

  @override
  String get import_mode_title => 'Nasıl içe aktarılsın?';

  @override
  String get import_mode_message =>
      'Bu yedeği mevcut kütüphanenizle birleştirin veya tüm kütüphanenizi bununla değiştirin.';

  @override
  String get import_mode_keep_existing => 'Birleştir';

  @override
  String get import_mode_keep_existing_subtitle =>
      'Yeni serileri ekler, eşleşenleri günceller. Kütüphanenizden hiçbir şey kaldırılmaz; ayarlarınız ve uzantılarınız olduğu gibi kalır.';

  @override
  String get import_mode_replace => 'Değiştir';

  @override
  String get import_mode_replace_subtitle =>
      'Mevcut kütüphanenin tamamını siler ve bu yedekle değiştirir';

  @override
  String get replace_summary_title => 'Kütüphaneniz değiştirilmeye hazır';

  @override
  String replace_summary_message(Object currentCount, Object backupCount) {
    return 'Bu işlem mevcut kütüphanenizin tamamını ($currentCount seri) siler ve yerine bu yedekteki $backupCount seriyi koyar. Yalnızca geri alma ile döndürülebilir.';
  }

  @override
  String get replace_summary_confirm => 'Değiştir';

  @override
  String replace_result_message(Object count) {
    return 'Kütüphaneniz yedekteki $count seri ile değiştirildi.';
  }

  @override
  String get category_conflict_title => 'Mevcut kategoriler bulundu';

  @override
  String get category_conflict_message =>
      'Yedekte zaten sahip olduğunuz kategoriler var. İşaretlenenler yedekteki eserleri alır; diğerlerinin eserleri kategorisiz eklenir.';

  @override
  String get source_conflict_title => 'Kaynaklar bulunamadı';

  @override
  String get source_conflict_message =>
      'Yedekteki bu kaynaklar yüklü bir uzantıyla eşleşmiyor. Orijinal adı koruyun (çalışan bir kaynak olmadan içe aktarılır) veya serilerin güncellenebilmesi için yüklü bir uzantıya taşıyın.';

  @override
  String get source_conflict_keep => 'Orijinal adı koru (kaynaksız)';

  @override
  String get import_summary_title => 'İçe aktarılmaya hazır';

  @override
  String import_summary_message(
    Object newSeries,
    Object updatedSeries,
    num newChapters,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      newChapters,
      locale: localeName,
      other: '$newChapters yeni bölüm',
      one: '1 yeni bölüm',
    );
    return '$newSeries yeni seri eklenecek, $updatedSeries mevcut seri güncellenecek ve $_temp0 eklenecek. Kütüphanenizdeki hiçbir şey kaldırılmayacak.';
  }

  @override
  String get import_summary_confirm => 'İçe aktar';

  @override
  String restore_preview_kinds(Object manga, Object anime, num novels) {
    String _temp0 = intl.Intl.pluralLogic(
      novels,
      locale: localeName,
      other: '$novels roman',
      one: '1 roman',
    );
    return 'Bu yedekte $manga manga, $anime anime, $_temp0 var.';
  }

  @override
  String restore_preview_local_books(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count yerel kitap',
      one: '1 yerel kitap',
    );
    return '$_temp0.';
  }

  @override
  String restore_preview_local_folders(num count, Object folders) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count yerel kitap',
      one: '1 yerel kitap',
    );
    return '$_temp0; burada ayarlanmamış klasörler: $folders.';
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
      other: '$newChapters yeni bölüm',
      one: '1 yeni bölüm',
    );
    return '$newSeries yeni seri içe aktarıldı, $updatedSeries mevcut seri güncellendi, $_temp0 eklendi.';
  }

  @override
  String get roll_back => 'Geri al';

  @override
  String get roll_back_confirm_message =>
      'Kütüphanenizi bu değişiklikten hemen önceki anlık görüntüye döndürür ve yapılan her şeyi geri alır.';

  @override
  String get restore_without_safety_copy_title => 'Güvenlik kopyası yok';

  @override
  String restore_without_safety_copy_message(String reason) {
    return 'Mevcut kütüphaneniz kaydedilemedi ($reason), bu yüzden bu geri yükleme geri alınamaz. Yine de geri yüklensin mi?';
  }

  @override
  String get restore_without_safety_copy_confirm => 'Yine de geri yükle';

  @override
  String get roll_back_done => 'Önceki duruma geri dönüldü.';

  @override
  String get roll_back_undo_description => 'Geri almadan önce';

  @override
  String get restoring_backup => 'Kütüphaneniz geri yükleniyor…';

  @override
  String get roll_back_last_change => 'Son değişikliği geri al';

  @override
  String roll_back_last_change_subtitle(Object date, Object description) {
    return 'Anlık görüntü: $date — $description';
  }

  @override
  String roll_back_available_count(Object count) {
    return 'Geri alınabilir $count son değişiklik mevcut';
  }

  @override
  String get delete_source_title => 'Kaynağı ve içeriklerini sil';

  @override
  String get delete_source_subtitle =>
      'Bir kaynak seçin; kütüphanenizdeki tüm içerikleri bölümleri, indirmeleri, geçmişi ve takibiyle birlikte kaldırılır';

  @override
  String get delete_source_pick_title => 'Silinecek kaynağı seçin';

  @override
  String get delete_source_empty => 'Kütüphanenizde kaynak bulunamadı.';

  @override
  String delete_source_confirm_title(Object sourceName) {
    return '$sourceName silinsin mi?';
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
      other: '$chapterCount bölümü',
      one: '1 bölümü',
    );
    String _temp1 = intl.Intl.pluralLogic(
      historyCount,
      locale: localeName,
      other: '$historyCount geçmiş kaydını',
      one: '1 geçmiş kaydını',
    );
    String _temp2 = intl.Intl.pluralLogic(
      updateCount,
      locale: localeName,
      other: '$updateCount güncelleme kaydını',
      one: '1 güncelleme kaydını',
    );
    return 'Bu işlem $mangaCount içeriği, $_temp0, $_temp1 ve $_temp2 kalıcı olarak siler. Takip bağlantıları korunur. Yalnızca geri alma ile döndürülebilir.';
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
      other: '$chapterCount bölümü',
      one: '1 bölümü',
    );
    String _temp1 = intl.Intl.pluralLogic(
      historyCount,
      locale: localeName,
      other: '$historyCount geçmiş kaydını',
      one: '1 geçmiş kaydını',
    );
    String _temp2 = intl.Intl.pluralLogic(
      updateCount,
      locale: localeName,
      other: '$updateCount güncelleme kaydını',
      one: '1 güncelleme kaydını',
    );
    return 'Bu işlem $mangaCount içeriği, $_temp0, $_temp1 ve $_temp2 kalıcı olarak siler. Takip bağlantıları korunur. Yalnızca geri alma ile döndürülebilir.';
  }

  @override
  String get delete_source_also_remove_extension => 'Yüklü uzantıyı da kaldır';

  @override
  String get delete_source_keep_history => 'Okuma geçmişini koru';

  @override
  String get delete_source_keep_downloads => 'İndirme kayıtlarını koru';

  @override
  String get delete_source_button => 'Sil';

  @override
  String delete_source_result_message(Object mangaCount, Object sourceName) {
    return '$sourceName kaynağından $mangaCount içerik silindi.';
  }

  @override
  String delete_source_failed(String reason) {
    return 'Kaynak silinemedi: $reason';
  }

  @override
  String get merge_manga_title => 'Yinelenen içerikleri birleştir';

  @override
  String get merge_manga_subtitle =>
      'Aynı kaynaktaki aynı adlı içerikleri (ör. iki kaynağı birleştirdikten sonra) bulur ve tek içerikte toplar.';

  @override
  String get merge_manga_none_found => 'Olası yinelenen içerik bulunamadı.';

  @override
  String get merge_manga_pick_title => 'Olası yinelenen içerikler';

  @override
  String get merge_manga_choose_primary_title =>
      'Diğerleri hangisinde birleştirilsin?';

  @override
  String get merge_manga_choose_primary_message =>
      'Diğerleri seçtiğinizle birleştirilir.';

  @override
  String get merge_manga_button => 'Birleştir';

  @override
  String merge_manga_result_message(num count, Object mangaName) {
    return '$count yinelenen içerik $mangaName altında birleştirildi.';
  }

  @override
  String merge_manga_failed(String reason) {
    return 'İçerikler birleştirilemedi: $reason';
  }

  @override
  String get merge_preview_title => 'Birleştirmeyi onayla';

  @override
  String merge_manga_preview_message(
    Object totalChapters,
    Object duplicateChapters,
    Object keptChapters,
    Object duplicateTracks,
  ) {
    return 'Diğer kayıtlarda $totalChapters bölüm bulundu. $duplicateChapters tanesi yinelenen olduğu için atılacak (okuma ilerlemesi olan kopya kalır); $keptChapters tanesi eklenecek. $duplicateTracks yinelenen takip bağlantısı da atılacak.';
  }

  @override
  String merge_manga_preview_message_episodes(
    Object totalChapters,
    Object duplicateChapters,
    Object keptChapters,
    Object duplicateTracks,
  ) {
    return 'Diğer kayıtlarda $totalChapters bölüm bulundu. $duplicateChapters tanesi yinelenen olduğu için atılacak (izleme ilerlemesi olan kopya kalır); $keptChapters tanesi eklenecek. $duplicateTracks yinelenen takip bağlantısı da atılacak.';
  }

  @override
  String get memory_overlay => 'Bellek kullanımını göster';

  @override
  String get memory_overlay_subtitle =>
      'Uygulamanın kullandığı belleğin canlı gösterimi. Tahmin etmek yerine cihaz üzerinde ölçüm yapın: kütüphanede gezinirken veya bir bölüm okurken izleyin.';

  @override
  String get error_reports => 'Hata raporları';

  @override
  String get error_reports_subtitle =>
      'Uygulamanın yakaladığı hatalar ve bildirme yolu';

  @override
  String get error_reports_empty => 'Hata oluşmadı';

  @override
  String get error_reports_empty_hint =>
      'Uygulamanın yakaladığı hatalar, bildirebilmeniz için burada saklanır.';

  @override
  String get error_reports_likely_cause => 'Olası neden';

  @override
  String get error_cause_browser_check =>
      'Kaynak Cloudflare arkasında ve doğrulama geçilemedi. Kaynağı yerleşik tarayıcıda bir kez açmak genellikle sorunu giderir.';

  @override
  String get error_cause_network =>
      'Uygulama ağa ulaşamadı veya kaynağa erişilemedi.';

  @override
  String get error_cause_timeout => 'Bir isteğin yanıtlanması çok uzun sürdü.';

  @override
  String get error_cause_certificate => 'Kaynakla güvenli bağlantı kurulamadı.';

  @override
  String get error_cause_nested_write =>
      'Bir veritabanı yazma işlemi başka bir yazma işleminin içinde çalıştı. Bu bir uygulama hatası, sizin yaptığınız bir şeyden kaynaklanmıyor.';

  @override
  String get error_cause_database => 'Veritabanı bir işlemi reddetti.';

  @override
  String get error_cause_file =>
      'Bir dosya okunamadı veya yazılamadı; nedeni çoğunlukla depolama iznidir.';

  @override
  String get error_cause_image =>
      'Bir görsel yüklenemedi. Kaynak, uzantının göndermediği üstbilgiler istiyor olabilir veya bağlantının süresi dolmuş olabilir.';

  @override
  String get error_cause_unsupported =>
      'Uygulamanın istediği bir şey bu platformda desteklenmiyor.';

  @override
  String get error_cause_assumption =>
      'Uygulama bir şeyin var olduğunu varsaydı ama yoktu. Bu bir uygulama hatası.';

  @override
  String get error_reports_report => 'GitHub\'da Bildir';

  @override
  String get error_reports_copy => 'Kopyala';

  @override
  String get error_reports_copied => 'Panoya kopyalandı';

  @override
  String get clear => 'Temizle';

  @override
  String get error_reports_extension_failure =>
      'Bu hata Tabiyomi\'den değil, bir uzantıdan kaynaklandı. Uzantılar bu kaynağı yüklediğiniz deponun yöneticileri tarafından yazılır ve sürdürülür, bu nedenle düzeltmenin oraya yapılması gerekir.';

  @override
  String get error_reports_already_reported => 'Zaten bildirildi';

  @override
  String get error_reports_expected_failure =>
      'Bu durum genellikle uygulamadan ziyade kaynak veya ağdan kaynaklanır: süresi dolmuş bir bağlantı, çökmüş bir sunucu veya kopan bir bağlantı. Yalnızca başka yerde çalışan bir kaynakta tekrarlanıyorsa bildirmeye değer.';

  @override
  String get share_unavailable_copied =>
      'Paylaşım kullanılamıyor, panoya kopyalandı.';

  @override
  String get onboarding_title => 'Tabiyomi\'ye Hoş Geldiniz';

  @override
  String get onboarding_language_title => 'Dilinizi seçin';

  @override
  String get onboarding_language_body =>
      'Tabiyomi bu dilde gösterilir. Daha sonra Görünüm bölümünden değiştirebilirsiniz.';

  @override
  String get onboarding_libraries_body =>
      'Okuduklarınızı ve izlediklerinizi seçin. Gerisi gizli kalır, bunu sonra Görünüm’den değiştirebilirsiniz.';

  @override
  String get onboarding_next => 'İleri';

  @override
  String get onboarding_restore => 'Yedekten geri yükle';

  @override
  String get onboarding_pair => 'Başka bir cihazla eşleştir';

  @override
  String get onboarding_coming_from =>
      'Zaten Tabiyomi, Mangayomi veya Mihon mu kullanıyorsunuz?';

  @override
  String get onboarding_open_files => 'Dosya aç';

  @override
  String get onboarding_local_folder => 'Klasör ekle';

  @override
  String onboarding_local_existing(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count klasör zaten ayarlı',
      one: '1 klasör zaten ayarlı',
    );
    return '$_temp0';
  }

  @override
  String get onboarding_local_any_type =>
      'Manga, anime ve romanların hepsi desteklenir. Her başlık, içeriğine göre doğru kütüphaneye gider.';

  @override
  String get onboarding_local_scanning => 'Klasör taranıyor';

  @override
  String onboarding_local_found(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count içerik bulundu',
      one: '1 içerik bulundu',
    );
    return '$_temp0';
  }

  @override
  String get onboarding_local_remove => 'Klasörü kaldır';

  @override
  String get onboarding_local_in_downloads =>
      'Bu uygulamanın indirme klasörüdür. Eklerseniz uygulamanın zaten yönettiği bir kütüphanenin ikinci, yerel bir kopyası oluşur.';

  @override
  String get onboarding_local_empty =>
      'Hiçbir şey bulunamadı. Ana klasörü seçin.';

  @override
  String get onboarding_repo_failed =>
      'Depo okunamadı. Adresi ve bağlantınızı kontrol edin.';

  @override
  String get onboarding_repo_title => 'Kaynak ekle';

  @override
  String get onboarding_body =>
      'Tabiyomi\'nin kendi kaynağı yoktur. Adresiyle bir depo ekleyin veya elinizdeki dosyaları açın.';

  @override
  String get onboarding_add => 'Depo ekle';

  @override
  String get onboarding_skip => 'Şimdilik atla';

  @override
  String get onboarding_continue => 'Devam et';

  @override
  String get onboarding_later =>
      'Daha sonra Ayarlar\'da Kaynaklar altından ekleyebilirsiniz.';

  @override
  String get onboarding_replay => 'Karşılama ekranını göster';

  @override
  String get onboarding_replay_subtitle => 'İlk kurulum ekranını yeniden açar';

  @override
  String global_search_no_sources(String itemType) {
    return 'Hiçbir $itemType kaynağı yüklü değil.';
  }

  @override
  String get global_search_no_sources_hint =>
      'Gözat altından bir depo ekleyin ve ardından bunun için bir uzantı yükleyin.';

  @override
  String global_search_only_pinned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kaynak',
      one: '1 kaynak',
    );
    return 'Bunun için $_temp0 var, ancak yalnızca sabitlenenler aranır.';
  }

  @override
  String get global_search_only_pinned_hint =>
      'Birini sabitleyin veya Ayarlar > Kaynaklar\'da “Sadece Sabitlenmiş Kaynakları Dahil Et” seçeneğini kapatın.';

  @override
  String get global_search_all_nsfw =>
      'Bunun için sahip olduğunuz tüm kaynaklar NSFW olarak işaretlenmiş ve gizlenmiştir.';

  @override
  String get global_search_all_nsfw_hint =>
      'Aramak için Ayarlar > Kaynaklar\'dan NSFW kaynaklarını açın.';

  @override
  String get related_titles => 'İlgili';

  @override
  String get related_none => 'Bu içerik için ilgili bir şey bulunamadı.';

  @override
  String get related_in_order => 'Sırasıyla';

  @override
  String get related_same_story => 'Aynı hikâye';

  @override
  String get related_if_you_like => 'Bunu sevdiyseniz';

  @override
  String get related_you_are_here => 'Buradasın';

  @override
  String get related_in_your_library => 'kütüphanenizde';

  @override
  String get related_seen => 'izlendi';

  @override
  String get related_read => 'okundu';

  @override
  String related_n_seen(int count) {
    return '$count izlendi';
  }

  @override
  String related_n_read(int count) {
    return '$count okundu';
  }

  @override
  String get relation_sequel => 'Devam';

  @override
  String get relation_prequel => 'Öncesi';

  @override
  String get relation_parent => 'Ana hikaye';

  @override
  String get relation_side_story => 'Yan hikaye';

  @override
  String get relation_spin_off => 'Yan seri';

  @override
  String get relation_alternative => 'Alternatif sürüm';

  @override
  String get auto_library_update => 'Otomatik kütüphane güncellemeleri';

  @override
  String get auto_library_update_never => 'Asla';

  @override
  String get auto_library_update_12_hours => '12 saatte bir';

  @override
  String get auto_library_update_daily => 'Günlük';

  @override
  String get auto_library_update_2_days => '2 günde bir';

  @override
  String get auto_library_update_weekly => 'Haftalık';

  @override
  String get auto_library_update_wifi_only => 'Yalnızca Wi-Fi ile';

  @override
  String get auto_library_update_wifi_only_subtitle =>
      'Otomatik güncellemeler ve arka plan denetimleri Wi-Fi\'yi bekler';

  @override
  String get library_update_restrictions => 'Güncellerken atla';

  @override
  String get library_update_skip_ended => 'Sona erdi ve tüm bölümleri burada';

  @override
  String get library_update_skip_unread => 'Okunmamış bölümü olan seriler';

  @override
  String get library_update_skip_not_started => 'Başlanmamış seriler';

  @override
  String get library_update_restrictions_subtitle =>
      'Her kütüphane güncellemesi için geçerlidir. Güncellemelerin atlanmasına ayarlanmış kategoriler, tüm kütüphane güncellenirken de dışarıda bırakılır. Sona eren bir eser yine de ayda bir kez denetlenir.';

  @override
  String get library_update_restrictions_none => 'Hiçbiri';

  @override
  String get padding => 'Kenar Boşluğu';

  @override
  String get page_mode => 'Sayfa modu';

  @override
  String get single_page => 'Tek sayfa';

  @override
  String get double_page => 'Çift sayfa';

  @override
  String get speed => 'Hız';

  @override
  String get speed_slider => 'Hız kaydırıcısı';

  @override
  String get speed_step => 'Adım';

  @override
  String get speed_slowest => 'En yavaş';

  @override
  String get speed_fastest => 'En hızlı';

  @override
  String get player_sleep => 'Uyku';

  @override
  String sound_chapter_of(int current, int total) {
    return 'bölüm $current / $total';
  }

  @override
  String audio_left_of_total(String left, String total) {
    return '$total süresinden $left kaldı';
  }

  @override
  String get sound_text_add => 'Metnini ekle';

  @override
  String get sound_text_none => 'Henüz metin yok';

  @override
  String get sound_text_none_hint =>
      'Sesin yanındaki aynı adlı altyazı dosyası kendiliğinden alınır.';

  @override
  String get sound_text_back => 'Sese dön';

  @override
  String get sound_text_bad => 'O dosyada metin bulunamadı';

  @override
  String get sound_text_show => 'Metni göster';

  @override
  String get sound_text_cover => 'Kapağı göster';

  @override
  String get sound_text_replace => 'Metni değiştir';

  @override
  String get sound_text_remove => 'Metni kaldır';

  @override
  String get sound_from_files => 'Dosyalar\'dan';

  @override
  String get sound_listen_elsewhere =>
      'Sürüm 26 veya sonrasındaki bir iPhone ya da Mac, kitabın EPUB veya TXT dosyasıyla dinleyebilir.';

  @override
  String get sound_listen_download => 'Dinlemek için önce sesi indirin';

  @override
  String get sound_listening_this => 'Bu bölüm dinleniyor';

  @override
  String sound_listening(int percent) {
    return 'Dinleniyor · %$percent';
  }

  @override
  String sound_listen_model(int percent) {
    return 'Dil hazırlanıyor · %$percent';
  }

  @override
  String sound_listened(int percent) {
    return '%$percent dinlendi';
  }

  @override
  String get sound_listen_go_on => 'Dinlemeye devam et';

  @override
  String get sound_listen_stop => 'Dinlemeyi durdur';

  @override
  String get sound_listen_no_match => 'Kitabın sözleri bu seste bulunamadı';

  @override
  String get sound_listen_system => 'Bu cihaz dinleyemiyor';

  @override
  String get sound_listen_language => 'Bu cihaz kitabın dilinde dinleyemiyor';

  @override
  String get sound_listen_model_failed => 'Dil alınamadı';

  @override
  String get sound_listen_sound => 'Bu dosyanın sesi okunamadı';

  @override
  String get sound_listen_book_bad => 'O kitap okunamadı';

  @override
  String get sound_listen_no_books =>
      'Kitaplıkta veya yerel klasörde EPUB ya da TXT kitabı yok';

  @override
  String get background_listening => 'Bir kitap dinleniyor';

  @override
  String get sound_position => 'Konum';

  @override
  String sound_left_in_book(String time) {
    return 'Kitapta $time kaldı';
  }

  @override
  String sound_left_in_file(String time) {
    return 'Bu dosyada $time kaldı';
  }

  @override
  String get more_settings => 'Diğer ayarlar';

  @override
  String get player_skip => 'Atla';

  @override
  String get player_full => 'Tam ekran';

  @override
  String get theme_dark => 'Koyu';

  @override
  String get theme_light => 'Açık';

  @override
  String get theme_black => 'Siyah';

  @override
  String get theme_sepia => 'Sepya';

  @override
  String get decrease => 'Azalt';

  @override
  String get increase => 'Artır';

  @override
  String get chapter_swipe_actions => 'Bölüm kaydırma eylemleri';

  @override
  String get chapter_swipe_start => 'Sağa kaydır';

  @override
  String get chapter_swipe_end => 'Sola kaydır';

  @override
  String get chapter_swipe_toggle_bookmark => 'Yer imini aç/kapat';

  @override
  String get chapter_swipe_toggle_read => 'Okundu durumunu değiştir';

  @override
  String get chapter_swipe_download => 'İndir';

  @override
  String get chapter_swipe_disabled => 'Devre dışı';

  @override
  String get update_errors => 'Güncelleme hataları';

  @override
  String get no_update_errors => 'Güncelleme hatası yok';

  @override
  String get clear_all => 'Tümünü temizle';

  @override
  String get dismiss => 'Kapat';

  @override
  String get previous_episode => 'Önceki bölüm';

  @override
  String get clear_logs => 'Günlükleri temizle';

  @override
  String get bold => 'Kalın';

  @override
  String get italic => 'İtalik';

  @override
  String get color_yellow => 'Sarı';

  @override
  String get color_cyan => 'Camgöbeği';

  @override
  String get color_green => 'Yeşil';

  @override
  String get color_orange => 'Turuncu';

  @override
  String get continue_watching => 'İzlemeye devam et';

  @override
  String get search_your_anime => 'Animelerinizde arayın';

  @override
  String get category => 'Kategori';

  @override
  String get hidden_categories => 'Gizli kategoriler';

  @override
  String get new_category => 'Yeni kategori';

  @override
  String get local => 'Yerel';

  @override
  String get tv_home_rows => 'Satırlar';

  @override
  String get genre_rows => 'Tür satırları';

  @override
  String get share_backup_file => 'Tabiyomi yedeğini paylaş';

  @override
  String get close => 'Kapat';

  @override
  String get cloudflare_bypass_proxy => 'Cloudflare atlatma proxy\'si';

  @override
  String get custom_doh_url => 'Özel DoH URL\'si';

  @override
  String get custom_doh_url_helper =>
      'Bir DNS-over-HTTPS sunucusunun https adresi, örneğin https://example.com/dns-query';

  @override
  String get anime_only_tv_layout => 'Yalnızca anime TV düzeni';

  @override
  String get anime_only_beta => 'Yalnızca anime (beta)';

  @override
  String get tv_home_beta => 'TV ana sayfası (beta)';

  @override
  String get tv_player_beta => 'TV oynatıcısı (beta)';

  @override
  String get mark_as_read => 'Okundu olarak işaretle';

  @override
  String get mark_as_unread => 'Okunmadı olarak işaretle';

  @override
  String get mark_as_seen => 'İzlendi olarak işaretle';

  @override
  String get mark_as_unseen => 'İzlenmedi olarak işaretle';

  @override
  String get mark_previous_as_seen => 'Öncekileri izlendi olarak işaretle';

  @override
  String get mark_all_as_seen => 'Tümünü izlendi olarak işaretle';

  @override
  String get marked_as_unread => 'Okunmadı olarak işaretlendi';

  @override
  String get marked_as_seen => 'İzlendi olarak işaretlendi';

  @override
  String get marked_as_unseen => 'İzlenmedi olarak işaretlendi';

  @override
  String titles_marked_seen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count içerik izlendi olarak işaretlendi',
      one: '1 içerik izlendi olarak işaretlendi',
    );
    return '$_temp0';
  }

  @override
  String titles_marked_unseen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count içerik izlenmedi olarak işaretlendi',
      one: '1 içerik izlenmedi olarak işaretlendi',
    );
    return '$_temp0';
  }

  @override
  String get bookmark => 'Yer imi';

  @override
  String get remove_bookmark => 'Yer imini kaldır';

  @override
  String get previous_chapter => 'Önceki bölüm';

  @override
  String get pin => 'Sabitle';

  @override
  String get unpin => 'Sabitlemeyi kaldır';

  @override
  String get go_forward => 'İleri';

  @override
  String get invert_selection => 'Seçimi tersine çevir';

  @override
  String get select_between => 'Arasında seç';

  @override
  String get show_password => 'Parolayı göster';

  @override
  String get hide_password => 'Parolayı gizle';

  @override
  String get always_on_top => 'Her zaman üstte';

  @override
  String get mute => 'Sesi kapat';

  @override
  String get unmute => 'Sesi aç';

  @override
  String get exit_fullscreen => 'Tam ekrandan çık';

  @override
  String get play => 'Oynat';

  @override
  String get pause => 'Duraklat';

  @override
  String get switch_tracker => 'Takipçiyi değiştir';

  @override
  String get rename => 'Yeniden adlandır';

  @override
  String get show_category => 'Kategoriyi göster';

  @override
  String get hide_category => 'Kategoriyi gizle';

  @override
  String get skip_updates => 'Kütüphane güncellenirken atla';

  @override
  String get show_repository => 'Depoyu göster';

  @override
  String get hide_repository => 'Depoyu gizle';

  @override
  String get repository_not_answering => 'yanıt vermiyor';

  @override
  String get repositories_note =>
      'Tek bir adres yeter: manga, anime ve roman için sunduğu her şey Gözat\'ta görünür';

  @override
  String n_updates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count güncelleme',
      one: '1 güncelleme',
    );
    return '$_temp0';
  }

  @override
  String get show => 'Göster';

  @override
  String get set_as_default => 'Varsayılan yap';

  @override
  String get change_display_mode => 'Görünüm modunu değiştir';

  @override
  String get activity => 'Etkinlik';

  @override
  String get continue_reading => 'Devam et';

  @override
  String get show_continue_shelf => 'Devam Et satırını göster';

  @override
  String get show_active_filters => 'Etkin filtreleri göster';

  @override
  String get excluded => 'Hariç';

  @override
  String get remove_filter => 'Filtreyi kaldır';

  @override
  String get current_chapter => 'Mevcut bölüm';

  @override
  String get current_episode => 'Geçerli bölüm';

  @override
  String get series => 'Seri';

  @override
  String get chapters_read => 'Okunan bölümler';

  @override
  String get read_or_seen => 'Okunan veya izlenen';

  @override
  String get time_spent => 'Harcanan süre';

  @override
  String get search_settings => 'Ayarlarda ara';

  @override
  String get settings_changed_lately => 'Son değiştirilenler';

  @override
  String reading_mode_for(String name) {
    return '$name için okuma modu';
  }

  @override
  String get use_default => 'Varsayılanı kullan';

  @override
  String default_manga_is(String name) {
    return 'Manga için varsayılan: $name';
  }

  @override
  String default_strip_is(String name) {
    return 'Uzun şeritler için varsayılan: $name';
  }

  @override
  String get set_default_manga => 'Manga için varsayılan yap';

  @override
  String get set_default_strip => 'Uzun şeritler için varsayılan yap';

  @override
  String get is_default_manga => 'Bu, manga için varsayılan';

  @override
  String get is_default_strip => 'Bu, uzun şeritler için varsayılan';

  @override
  String get reading_mode_manga => 'Manga okuma modu';

  @override
  String get reading_mode_strips => 'Uzun şerit okuma modu';

  @override
  String get reading_mode_strips_info =>
      'Webtoon, manhwa ve çok uzun sayfalı diğerleri için';

  @override
  String get page_options => 'Sayfa seçenekleri';

  @override
  String get page_layout => 'Sayfa düzeni ve yakınlaştırma';

  @override
  String get all_reader_settings => 'Tüm okuyucu ayarları';

  @override
  String get undo => 'Geri al';

  @override
  String history_lines_removed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count öğe geçmişten kaldırıldı',
      one: 'Geçmişten kaldırıldı',
    );
    return '$_temp0';
  }

  @override
  String get view => 'Görüntüle';

  @override
  String get page_color_white => 'Beyaz';

  @override
  String get page_color_black => 'Siyah';

  @override
  String get page_color_night => 'Gece';

  @override
  String get page_color_sepia => 'Sepya';

  @override
  String get page_color_coffee => 'Kahve';

  @override
  String get page_color_silver => 'Gümüş';

  @override
  String get page_color_graphite => 'Grafit';

  @override
  String get page_color_mist => 'Sis';

  @override
  String get page_color_paper => 'Kâğıt';

  @override
  String get page_color_sky => 'Gökyüzü';

  @override
  String get page_color_mint => 'Nane';

  @override
  String get page_color_honey => 'Bal';

  @override
  String next_episode_in(int seconds) {
    return 'Sonraki bölüm $seconds sn içinde';
  }

  @override
  String get stay_on_this_episode => 'Bu bölümde kal';

  @override
  String get got_it => 'Anladım';

  @override
  String get gesture_brightness =>
      'Parlaklık için solda yukarı veya aşağı kaydırın';

  @override
  String get gesture_volume => 'Ses için sağda yukarı veya aşağı kaydırın';

  @override
  String get gesture_double_tap_skip =>
      'Geri ya da ileri atlamak için bir tarafa iki kez dokunun';

  @override
  String get gesture_drag_seek => 'Videoda ilerlemek için yana sürükleyin';

  @override
  String get gesture_long_press_speed => 'Hızlandırmak için basılı tutun';

  @override
  String get tap_to_continue => 'Devam etmek için herhangi bir yere dokunun';

  @override
  String get empty_library_hint =>
      'Göz At\'ta bir içerik bulup kütüphanenize ekleyin.';

  @override
  String get resume_all_downloads => 'Tüm indirmeleri sürdür';

  @override
  String get download_failed => 'Başarısız';

  @override
  String get download_subtitles_missing => 'Altyazılar alınamadı';

  @override
  String get download_danmaku_missing => 'Danmaku alınamadı';

  @override
  String get download_extras_missing => 'Altyazılar ve danmaku alınamadı';

  @override
  String get download_all => 'Tümünü indir';

  @override
  String n_chapters_queued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sırada $count bölüm',
      one: 'Sırada 1 bölüm',
    );
    return '$_temp0';
  }

  @override
  String n_episodes_queued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sırada $count bölüm',
      one: 'Sırada 1 bölüm',
    );
    return '$_temp0';
  }

  @override
  String queued_of_titles(String chapters, int titles) {
    String _temp0 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titles başlıktan',
      one: '1 başlıktan',
    );
    return '$_temp0 $chapters sıraya alındı';
  }

  @override
  String n_selected(int count) {
    return '$count seçildi';
  }

  @override
  String get settings_appearance_summary => 'Tema, palet, gezinme, yazı tipi';

  @override
  String get settings_novel_reader_summary =>
      'Yazı tipi, kontroller, sesli okuma, sözlük';

  @override
  String get learning => 'Öğrenme';

  @override
  String get settings_learning_summary =>
      'Videolarda, mangada ve kitaplarda sözcükler';

  @override
  String get learning_videos => 'Videolar';

  @override
  String get learning_tap_word => 'Sözcüğe dokun';

  @override
  String get learning_tap_word_info => 'Altyazıda; video bu sırada bekler';

  @override
  String get learning_line_buttons => 'Replik düğmeleri';

  @override
  String get learning_line_buttons_info =>
      'Önceki replik, yeniden ve sonraki, çubukta';

  @override
  String get learning_hidden_line => 'Gizli replik';

  @override
  String get learning_hidden_line_info => 'Basılı tutana kadar örtülü kalır';

  @override
  String get learning_second_subtitle => 'İkinci altyazı';

  @override
  String get learning_plain_subtitles => 'Adları ve [sesleri] çıkar';

  @override
  String get learning_hold_bubble => 'Balonu basılı tut';

  @override
  String get learning_hold_bubble_info => 'Sözcüklerini okur ve kartı açar';

  @override
  String get learning_hold_bubble_google =>
      'Sözcüklerini Google Lens okur, bu yüzden sayfa oraya gönderilir';

  @override
  String get learning_picture_reader => 'Sözcükleri okuyan';

  @override
  String get learning_picture_reader_info => 'Google Lens’e resim gönderilir';

  @override
  String learning_this_device(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'Bu iPhone',
      'ipad': 'Bu iPad',
      'computer': 'Bu bilgisayar',
      'other': 'Bu cihaz',
    });
    return '$_temp0';
  }

  @override
  String get learning_books => 'Kitaplar';

  @override
  String get learning_hard_words => 'Zor sözcüklerin üstünde anlamı';

  @override
  String get learning_hard_words_info =>
      'Bildiklerinden daha seyrek İngilizce sözcükler için';

  @override
  String learning_hard_words_beyond(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'En yaygın $countString sözcüğün dışındakiler';
  }

  @override
  String get learning_story => 'Bu kim, şimdiye kadarki öykü';

  @override
  String get learning_story_info =>
      'Yapay zekâna sorar, yalnızca bulunduğun sayfaya kadar';

  @override
  String get learning_words => 'Sözcükler';

  @override
  String get settings_player_summary => 'Oynatma, altyazılar, ses, Danmaku';

  @override
  String get settings_downloads_summary => 'Konum, yerel klasörler, depolama';

  @override
  String get settings_tracking_summary =>
      'MyAnimeList, AniList, Kitsu ve diğerleri';

  @override
  String get settings_browse_summary => 'Uzantılar, depolar, ağ';

  @override
  String get settings_security_summary => 'Uygulama kilidi, güvenli ekran';

  @override
  String get settings_about_summary => 'Sürüm, güncellemeler, hata raporları';

  @override
  String minutes_left(int minutes) {
    return '≈ $minutes dk kaldı';
  }

  @override
  String downloads_not_loaded(String names) {
    return 'Henüz yüklenmedi: $names. Yüklemek için bir içeriği açın.';
  }

  @override
  String get group_playback => 'Oynatma';

  @override
  String get group_subtitles => 'Altyazılar';

  @override
  String get group_screen => 'Ekran';

  @override
  String get aniskip => 'AniSkip';

  @override
  String seconds_short(num n) {
    return '$n sn';
  }

  @override
  String get group_network => 'Ağ';

  @override
  String get group_discord => 'Discord';

  @override
  String invalid_url(String scheme) {
    return '$scheme ile başlayan bir URL girin';
  }

  @override
  String get group_cleanup => 'Temizlik';

  @override
  String remove_entries_confirm(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n içerik ve geçmişleri kaldırılsın mı? Bu geri alınamaz.',
      one: '$n içerik ve geçmişi kaldırılsın mı? Bu geri alınamaz.',
    );
    return '$_temp0';
  }

  @override
  String get group_library_maintenance => 'Kütüphane bakımı';

  @override
  String get group_diagnostics => 'Tanılama';

  @override
  String get update_no_notes => 'Sürüm notu yok.';

  @override
  String update_download_failed(String error) {
    return 'İndirme başarısız: $error';
  }

  @override
  String get update_network_error => 'İndirme sırasında ağ hatası.';

  @override
  String get update_write_failed => 'APK dosyası yazılamadı.';

  @override
  String get update_installed_version => 'Yüklü';

  @override
  String get update_new_version => 'Yeni sürüm';

  @override
  String update_published(String date) {
    return 'Yayın tarihi: $date';
  }

  @override
  String get update_pre_release => 'Ön sürüm';

  @override
  String get update_notes_features => 'Yenilikler';

  @override
  String get update_notes_fixes => 'Düzeltmeler';

  @override
  String get update_notes_other => 'İyileştirmeler';

  @override
  String get update_hint_install =>
      'Uygulama güncellemeyi indirir, ardından Android kurulumu onaylamanızı ister. Kütüphaneniz olduğu gibi kalır.';

  @override
  String get update_hint_browser =>
      'Sürüm sayfası tarayıcınızda açılır: sisteminize uygun dosyayı oradan indirip kurun.';

  @override
  String get update_hint_ios =>
      'Sürüm sayfası tarayıcınızda açılır: .ipa dosyasını oradan indirin, sonra imzalayıp yükleyin.';

  @override
  String get update_downloading => 'İndiriliyor…';

  @override
  String get update_installing => 'Yükleyici açılıyor…';

  @override
  String get update_install_failed => 'Yükleyici açılamadı.';

  @override
  String get update_browser_failed => 'Tarayıcı açılamadı.';

  @override
  String get deselect_all => 'Tüm seçimi kaldır';

  @override
  String update_failed_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count içerik güncellenemedi',
      one: '$count içerik güncellenemedi',
    );
    return '$_temp0';
  }

  @override
  String get sort_ascending => 'Artan';

  @override
  String get sort_descending => 'Azalan';

  @override
  String get not_downloaded => 'İndirilmedi';

  @override
  String n_tracked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count içerik takipte',
      one: '$count içerik takipte',
      zero: 'Henüz takip edilen yok',
    );
    return '$_temp0';
  }

  @override
  String get no_tracker_connected => 'Bağlı takipçi yok';

  @override
  String get no_tracker_connected_message =>
      'AniList, MyAnimeList veya Kitsu listelerini burada gör.';

  @override
  String get edit_metadata => 'Meta verileri düzenle';

  @override
  String get group_app => 'Uygulama';

  @override
  String n_sources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kaynak',
      one: '1 kaynak',
      zero: 'Kaynak yok',
    );
    return '$_temp0';
  }

  @override
  String get tv_player_beta_subtitle =>
      'Açık: TV kumandası için yapılmış oynatıcı. Kapalı: orijinal oynatıcı.';

  @override
  String get anime_only_beta_subtitle =>
      'Uygulama genelinde manga ve romanları gizler. Her şeyi göstermek için kapatın.';

  @override
  String download_queue_start_failed(String error) {
    return 'İndirme kuyruğu başlatılamadı: $error';
  }

  @override
  String get group_interface => 'Arayüz';

  @override
  String get group_navigation => 'Gezinme';

  @override
  String get tv_home_beta_subtitle =>
      'Düz ızgara yerine satırlardan oluşan bir anime ana sayfası (devam et, yeni bölümler, kategoriler)';

  @override
  String get cloudflare_bypass_proxy_hint =>
      'İsteğe bağlı FlareSolverr veya Byparr adresi';

  @override
  String get cloudflare_bypass_proxy_message =>
      'Bir FlareSolverr veya Byparr uç noktası. Kapatmak için boş bırakın.';

  @override
  String get tap_zone_menu => 'Menü';

  @override
  String get tap_zone_previous => 'Önceki';

  @override
  String get tap_zone_next => 'Sonraki';

  @override
  String get back_to_series => 'Seriye dön';

  @override
  String get keyboard_shortcuts => 'Klavye kısayolları';

  @override
  String get shortcut_previous_page => 'Önceki sayfa';

  @override
  String get shortcut_next_page => 'Sonraki sayfa';

  @override
  String get shortcut_toggle_bars => 'Çubukları göster veya gizle';

  @override
  String get shortcut_zoom_in => 'Yakınlaştır';

  @override
  String get shortcut_zoom_out => 'Uzaklaştır';

  @override
  String get shortcut_zoom_reset => 'Sayfaya sığdır';

  @override
  String get shortcut_wheel_zoom => 'Fare ile yakınlaştır';

  @override
  String get mouse_wheel => 'Tekerlek';

  @override
  String get shortcut_leave => 'Okuyucudan çık';

  @override
  String get shortcut_show => 'Bu kısayolları göster';

  @override
  String get color_red => 'Kırmızı';

  @override
  String get color_blue => 'Mavi';

  @override
  String get color_opacity => 'Opaklık';

  @override
  String get volume_keys_paging => 'Ses tuşlarıyla sayfa çevir';

  @override
  String get volume_keys_paging_ios =>
      'Okurken ses yarıda tutulur, böylece iki tuş da çalışır; çıktığınızda eski haline döner.';

  @override
  String get volume_keys_inverted => 'Ses tuşlarını ters çevir';

  @override
  String get reader_orientation => 'Ekran yönü';

  @override
  String get orientation_free => 'Cihazı izle';

  @override
  String get orientation_portrait => 'Dikey';

  @override
  String get orientation_landscape => 'Yatay';

  @override
  String get screen_brightness => 'Ekran parlaklığı';

  @override
  String get screen_brightness_system => 'Sistemi izler';

  @override
  String get shortcut_play_pause => 'Oynat veya duraklat';

  @override
  String shortcut_seek_back(int n) {
    return '$n sn geri';
  }

  @override
  String shortcut_seek_forward(int n) {
    return '$n sn ileri';
  }

  @override
  String get shortcut_volume_up => 'Sesi artır';

  @override
  String get shortcut_volume_down => 'Sesi azalt';

  @override
  String get shortcut_mute => 'Sesi kapat veya aç';

  @override
  String shortcut_skip_intro(int n) {
    return 'Girişi atla ($n sn)';
  }

  @override
  String get shortcut_previous_frame => 'Önceki kare';

  @override
  String get shortcut_next_frame => 'Sonraki kare';

  @override
  String get shortcut_shaders => 'Anime4K gölgelendiricileri';

  @override
  String get shortcut_shaders_off => 'Gölgelendiriciler kapalı';

  @override
  String get autoplay_next => 'Sonraki bölümü otomatik oynat';

  @override
  String get autoplay_next_file => 'Sonraki dosyayı otomatik oynat';

  @override
  String get autoplay_next_file_info => 'Sesli kitaplarda';

  @override
  String get next_file => 'Sonraki dosya';

  @override
  String get previous_file => 'Önceki dosya';

  @override
  String next_file_in(int seconds) {
    return 'Sonraki dosya $seconds sn içinde';
  }

  @override
  String get stay_on_this_file => 'Bu dosyada kal';

  @override
  String get sleep_file_end => 'Dosya sonu';

  @override
  String get file_ended_early => 'Dosya erken bitti';

  @override
  String get audio_track => 'Ses parçası';

  @override
  String track_number(int number) {
    return 'Parça $number';
  }

  @override
  String skip_time(String time) {
    return '$time atla';
  }

  @override
  String get back_and_forward => 'Geri ve ileri';

  @override
  String cast_unplayable_file(String device) {
    return '$device bu dosyayı oynatamadı';
  }

  @override
  String cast_play_on(String device) {
    return '$device cihazında oynat';
  }

  @override
  String get subtitle_preview_sample => 'Yolculuk sürüyor.';

  @override
  String get text_style => 'Stil';

  @override
  String get code_editor => 'Kod düzenleyici';

  @override
  String get code_view_code => 'Kod';

  @override
  String get code_view_test => 'Test';

  @override
  String get code_view_console => 'Konsol';

  @override
  String get code_function => 'Fonksiyon';

  @override
  String get code_page => 'Sayfa';

  @override
  String get code_query => 'Sorgu';

  @override
  String get code_url => 'URL';

  @override
  String get code_html => 'HTML';

  @override
  String get code_execute => 'Çalıştır';

  @override
  String get code_executing => 'Çalışıyor…';

  @override
  String get code_no_result => 'Henüz sonuç yok';

  @override
  String get code_no_result_message =>
      'Ne döndürdüğünü görmek için bir fonksiyon çalıştırın.';

  @override
  String get code_console => 'Konsol';

  @override
  String get code_no_logs => 'Henüz günlük yok';

  @override
  String get tv_empty_anime_library => 'Anime kütüphaneniz boş';

  @override
  String get tv_empty_anime_library_hint =>
      'Ana sayfanızı doldurmak için Gözat\'tan anime ekleyin';

  @override
  String get browse_anime => 'Animelere göz at';

  @override
  String get no_episodes_yet => 'Henüz bölüm yok';

  @override
  String get filler => 'Dolgu';

  @override
  String get trailer => 'Fragman';

  @override
  String get obsolete => 'Eskimiş';

  @override
  String get group_reading => 'Okuma';

  @override
  String get group_reading_watching => 'Okuma ve izleme';

  @override
  String get novel_reader => 'Roman okuyucu';

  @override
  String get all_languages => 'Tüm diller';

  @override
  String get read_count => 'Okunan';

  @override
  String get watched_count => 'İzlenen';

  @override
  String get heard_count => 'Dinlendi';

  @override
  String get unheard => 'Dinlenmemiş';

  @override
  String get source_code_error_title => 'Bu kaynağın kodu çalışmadı';

  @override
  String source_code_error_failed(String what) {
    return '$what başarısız: ekran devam edebilmek için yedek değere döndü';
  }

  @override
  String get copy_error => 'Kopyala';

  @override
  String get error_copied => 'Hata kopyalandı';

  @override
  String get no_categories_yet => 'Henüz kategori yok';

  @override
  String get no_categories_yet_message =>
      'Kütüphanenizi kendi adlandırıp sıraladığınız kategorilere ayırın.';

  @override
  String get settings_keyboard_shortcuts_summary =>
      'Okuyucu ve oynatıcı tuşlarını yeniden ata';

  @override
  String get shortcut_reset_all => 'Tüm kısayolları sıfırla';

  @override
  String get shortcut_press_key => 'Mevcut tuşların yerine bir tuşa basın…';

  @override
  String shortcut_key_in_use(String action) {
    return 'Zaten kullanılıyor: $action';
  }

  @override
  String get external_browser => 'Harici bağlantıları şununla aç';

  @override
  String get system_default => 'Sistem varsayılanı';

  @override
  String get no_browsers_detected => 'Tarayıcı algılanmadı';

  @override
  String get on_this_device => 'Bu cihazda';

  @override
  String get local_tracking => 'Bu cihazda takip et';

  @override
  String get local_tracking_desc =>
      'Her serinin durumunu, ilerlemesini, puanını ve tarihlerini hesap olmadan burada tutar. Hiçbir şey gönderilmez. Kapatmak kayıtlı verileri silmez.';

  @override
  String get track_add_one => 'Bir tane daha';

  @override
  String get track_change_match => 'Başka bir kayıt bağla';

  @override
  String get track_remove => 'Buradaki takibi bırak';

  @override
  String get track_remove_local_msg =>
      'Durumu, ilerlemesi, puanı ve tarihleri bu cihazdan silinir';

  @override
  String update_from_repo(String repo) {
    return 'Kaynak: $repo';
  }

  @override
  String get update_from_other_repo => 'Başka bir depodan güncellensin mi?';

  @override
  String update_from_other_repo_msg(
    String name,
    String origin,
    String version,
    String other,
  ) {
    return '$name, $origin deposundan yüklendi. $version sürümü $other deposundan geliyor: yüklendikten sonra $name güncellemelerini $other deposundan alır. Yalnızca bu depoya güveniyorsanız devam edin.';
  }

  @override
  String get update_all_foreign =>
      'Bazı güncellemeler başka bir depodan geliyor';

  @override
  String get update_all_foreign_msg =>
      'Güncellendikten sonra bu uzantılar güncellemelerini yeni depodan alır. Yalnızca ona güveniyorsanız dahil edin.';

  @override
  String get update_all_skip_foreign => 'Yalnızca kendi deposundan';

  @override
  String get device_sync => 'Cihazlarınız arasında senkronizasyon';

  @override
  String get device_sync_host_section => 'Ana cihaz olarak bu cihaz';

  @override
  String get device_sync_host => 'Senkronizasyonu bu cihazda barındır';

  @override
  String get device_sync_host_info =>
      'Diğer cihazlarınız yerel ağınız veya Tailscale üzerinden, şifreli olarak ve yalnızca eşleştikten sonra bu cihazla senkronize olur. Senkronize olabilmeleri için uygulamayı bu cihazda açık tutun.';

  @override
  String device_sync_host_running(String port) {
    return '$port numaralı bağlantı noktası dinleniyor';
  }

  @override
  String device_sync_host_elsewhere(String taken, String port) {
    return '$taken numaralı bağlantı noktası kullanımda, bu yüzden ana cihaz şimdilik $port numaralı bağlantı noktasını dinliyor. Ana cihaz $taken numarasına döndüğünde eşleşmiş cihazlar onu yeniden bulur.';
  }

  @override
  String device_sync_host_failed(String error) {
    return 'Ana cihaz başlatılamadı: $error';
  }

  @override
  String get device_sync_add_device => 'Cihaz ekle';

  @override
  String get device_sync_paired_devices => 'Eşleşmiş cihazlar';

  @override
  String get device_sync_no_paired => 'Henüz eşleşmiş cihaz yok';

  @override
  String device_sync_paired_on(String date) {
    return '$date tarihinde eşleşti';
  }

  @override
  String device_sync_forget_title(String name) {
    return '$name kaldırılsın mı?';
  }

  @override
  String get device_sync_forget_message =>
      'Bu cihaz onu hemen kabul etmeyi bırakır. Daha sonra yeni bir QR koduyla tekrar eşleşebilir.';

  @override
  String get device_sync_join_section => 'Bir ana cihaza katıl';

  @override
  String get device_sync_join_info =>
      'Senkronizasyonu barındıran cihazla veya kendi senkronizasyon sunucunuzla eşleşin. Bir cihaz QR kodunu Cihaz ekle bölümünde gösterir.';

  @override
  String get device_sync_scan => 'Ana cihazın QR kodunu tara';

  @override
  String get device_sync_paste => 'Eşleştirme bağlantısı yapıştır';

  @override
  String get device_sync_link => 'Eşleştirme bağlantısı';

  @override
  String get device_sync_link_invalid => 'Bu bir eşleştirme bağlantısı değil';

  @override
  String get device_sync_pair => 'Eşleştir';

  @override
  String get device_sync_link_title => 'Bu cihazla eşleşilsin mi?';

  @override
  String device_sync_link_message(String host) {
    return 'Kütüphaneniz, geçmişiniz ve ayarlarınız $host ile paylaşılacak. Yalnızca size ait bir cihazla eşleşin.';
  }

  @override
  String history_sync_trouble(String date) {
    return 'Senkronizasyon $date tarihinden beri çalışmıyor';
  }

  @override
  String history_line(String chapter, String progress) {
    return '$chapter, $progress';
  }

  @override
  String history_line_page(String chapter, int page) {
    return '$chapter, sayfa $page';
  }

  @override
  String history_line_page_of(String chapter, int page, int total) {
    return '$chapter, sayfa $page / $total';
  }

  @override
  String history_line_read(String chapter) {
    return '$chapter, okundu';
  }

  @override
  String history_line_watched(String chapter) {
    return '$chapter, izlendi';
  }

  @override
  String history_line_next(String chapter, String next) {
    return '$chapter, sırada: $next';
  }

  @override
  String n_new(int count) {
    return '$count yeni';
  }

  @override
  String next_named(String name) {
    return 'sırada: $name';
  }

  @override
  String get upcoming => 'Yakında';

  @override
  String get tomorrow => 'Yarın';

  @override
  String get upcoming_episode => 'Yeni bölüm';

  @override
  String get upcoming_chapter => 'Yeni bölüm';

  @override
  String release_out_not_at(String source) {
    return 'Yayınlandı, $source kaynağında henüz yok';
  }

  @override
  String get release_looking => 'Aranıyor…';

  @override
  String get release_not_there => 'Henüz yok';

  @override
  String get release_there => 'Orada';

  @override
  String get release_other_sources => 'Diğer kaynaklar';

  @override
  String get release_no_other_source => 'Başka hiçbir kaynakta yok';

  @override
  String get nothing_upcoming => 'Henüz beklenen bir şey yok';

  @override
  String get nothing_that_day => 'Bu gün için bir şey yok';

  @override
  String get show_all_days => 'Tüm günleri göster';

  @override
  String get no_fixed_day => 'Belirli bir günü yok';

  @override
  String get no_dates_known => 'Henüz bilinen tarih yok';

  @override
  String get around_this_day => 'bu tarih civarında';

  @override
  String last_on(String date) {
    return 'sonuncusu $date';
  }

  @override
  String with_comma(String first, String second) {
    return '$first, $second';
  }

  @override
  String with_and(String first, String second) {
    return '$first ve $second';
  }

  @override
  String about_every_n_days(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Yaklaşık $n günde bir',
      one: 'Yaklaşık her gün',
    );
    return '$_temp0';
  }

  @override
  String about_every_n_weeks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Yaklaşık $n haftada bir',
      one: 'Yaklaşık her hafta',
    );
    return '$_temp0';
  }

  @override
  String about_every_n_months(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Yaklaşık $n ayda bir',
      one: 'Yaklaşık her ay',
    );
    return '$_temp0';
  }

  @override
  String get when_new_episodes => 'Yeni bölümler ne zaman gelir';

  @override
  String get when_new_chapters => 'Yeni bölümler ne zaman gelir';

  @override
  String get release_worked_out => 'Uygulama hesaplasın';

  @override
  String release_weekly(String day) {
    return 'her $day';
  }

  @override
  String release_at_time(String days, String time) {
    return '$days saat $time';
  }

  @override
  String release_from(String when, String source) {
    return '$when, kaynak: $source.';
  }

  @override
  String release_from_only(String source) {
    return 'Kaynak: $source.';
  }

  @override
  String release_calendar(String name) {
    return '$name takvimi';
  }

  @override
  String release_next(String list) {
    return 'Sırada: $list';
  }

  @override
  String release_number_on(int number, String date) {
    return '$date tarihinde $number';
  }

  @override
  String release_guessed_episodes(String when, int kept, int count) {
    return '$when, son $count bölümden tahmin edildi. $kept tanesi o gün geldi';
  }

  @override
  String release_guessed_chapters(String when, int kept, int count) {
    return '$when, son $count bölümden tahmin edildi. $kept tanesi o gün geldi';
  }

  @override
  String get release_chosen => 'Seçtiğim günlerde';

  @override
  String get release_none => 'Artık yenisi gelmeyecek';

  @override
  String get release_none_info =>
      'Yakında sayfasından çıkar, artık yenilik sorulmaz';

  @override
  String get release_time => 'Saat';

  @override
  String get release_any_time => 'Herhangi bir saat';

  @override
  String get release_how_often => 'Ne sıklıkla';

  @override
  String every_n_weeks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n haftada bir',
      one: 'Her hafta',
    );
    return '$_temp0';
  }

  @override
  String release_every_weeks(int n, String day) {
    return '$n haftada bir, $day günü';
  }

  @override
  String release_every_month(int n) {
    return 'Her ayın $n. günü';
  }

  @override
  String release_about(String time) {
    return '$time civarı';
  }

  @override
  String get release_seems_over => 'Yenisi beklenmiyor';

  @override
  String get device_sync_pairing =>
      'Eşleştiriliyor… bu cihazı ana cihazda onaylayın';

  @override
  String get device_sync_paired => 'Ana cihazla eşleşti';

  @override
  String get device_sync_wrong_code =>
      'Yanlış kod. Ana cihazda yeni bir QR kodu gösterin ve tekrar deneyin.';

  @override
  String get device_sync_refused =>
      'Ana cihaz bu cihazı reddetti veya kodun süresi doldu.';

  @override
  String get device_sync_closed =>
      'Ana cihaz şu anda yeni cihaz kabul etmiyor. Ana cihazda yeni bir QR kodu gösterin ve tekrar deneyin.';

  @override
  String get device_sync_closed_by_codes =>
      'Eşleştirme beş yanlış koddan sonra kapatıldı.';

  @override
  String get device_sync_code_expired => 'Bu kodun süresi doldu.';

  @override
  String get device_sync_new_code => 'Yeni kod';

  @override
  String get device_sync_unreachable =>
      'Ana cihaza ulaşılamadı. İki cihazın da aynı ağda olması gerekir.';

  @override
  String get device_sync_invite_info =>
      'Diğer cihazda Ayarlar → Yedekleme ve senkronizasyon → Senkronizasyon → Bir cihaz veya sunucuyla eşleştir bölümünü açıp bu kodu tarayın veya bağlantıyı yapıştırın. 5 dakika boyunca bir kez çalışır.';

  @override
  String get device_sync_copy_link => 'Bağlantıyı kopyala';

  @override
  String get device_sync_link_copied => 'Bağlantı kopyalandı';

  @override
  String get device_sync_no_network =>
      'Bu cihaz yerel bir ağda değil, bu yüzden başka hiçbir cihaz ona ulaşamaz.';

  @override
  String get device_sync_allow_title => 'Bu cihaza izin verilsin mi?';

  @override
  String device_sync_allow_message(String name) {
    return '\"$name\" bu cihazla senkronize olmak istiyor. Yalnızca sizinse izin verin.';
  }

  @override
  String get device_sync_allow => 'İzin ver';

  @override
  String get device_sync_deny => 'Reddet';

  @override
  String get device_sync_switch_title =>
      'Bu cihazın neyle senkronize olacağı değiştirilsin mi?';

  @override
  String device_sync_switch_message(String server) {
    return 'Bu cihaz $server ile senkronize olmayı bırakır. Ne burada ne orada hiçbir şey silinmez.';
  }

  @override
  String device_sync_with_host(String server) {
    return '$server adresindeki ana cihazla senkronize';
  }

  @override
  String get device_sync_with_this_device =>
      'Bu cihazın ana cihazıyla senkronize';

  @override
  String get device_sync_leave => 'Ana cihazla senkronizasyonu durdur';

  @override
  String get stop_syncing => 'Eşitlemeyi durdur';

  @override
  String get device_sync_stop_host_title => 'Barındırma durdurulsun mu?';

  @override
  String get stop_hosting => 'Barındırmayı durdur';

  @override
  String get device_sync_stop_host_message =>
      'Diğer cihazlarınız, tekrar açılana kadar senkronize olamaz. Ana cihazın sakladıkları bu cihazda kalır.';

  @override
  String get device_sync_scan_hint =>
      'Kamerayı ana cihazdaki QR koduna doğrultun';

  @override
  String get device_sync_no_camera => 'Kamera burada kullanılamıyor';

  @override
  String get device_sync_camera_off => 'Kamera erişimi kapalı';

  @override
  String sync_refused(String what) {
    return 'Senkronizasyon $what nedeniyle reddedildi. Tabiyomi\'yi ve senkronizasyon sunucusunu güncelleyip tekrar deneyin.';
  }

  @override
  String sync_rows_not_sent(String items) {
    return 'Bu öğeler senkronize edilemeyecek kadar uzun ve dışarıda bırakıldı: $items';
  }

  @override
  String get missing_chapters_title => 'Eksik bölümler';

  @override
  String get missing_episodes_title => 'Eksik bölümler';

  @override
  String get missing_chapters_info =>
      'Bu serinin hiçbir bölümü bu numaraları taşımıyor. Kaynakta olmayabilirler ya da farklı numaralandırılmış olabilirler.';

  @override
  String get missing_episodes_info =>
      'Bu serinin hiçbir bölümü bu numaraları taşımıyor. Kaynakta olmayabilirler ya da farklı numaralandırılmış olabilirler.';

  @override
  String missing_chapters_skipped(int count, String numbers) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bölümler $numbers eksik',
      one: 'Bölüm $numbers eksik',
    );
    return '$_temp0';
  }

  @override
  String missing_chapters_skipped_message(String chapter) {
    return 'Sonraki bölüm: $chapter.';
  }

  @override
  String get warn_missing_chapters => 'Eksik bölümler için uyar';

  @override
  String get warn_missing_chapters_subtitle =>
      'Sonraki bölüme geçmeden önce hangi bölüm numaralarının atlandığını söyle.';

  @override
  String get danmaku => 'Danmaku';

  @override
  String get danmaku_failed =>
      'Yorumlar yüklenemedi. Yeniden denemek için dokunun.';

  @override
  String get show_danmaku => 'Danmaku\'yu göster';

  @override
  String get show_danmaku_subtitle =>
      'Kaynaktan veya diğer sitelerden akan yorumlar';

  @override
  String get danmaku_outline => 'Kontur';

  @override
  String get danmaku_outline_none => 'Yok';

  @override
  String get danmaku_size => 'Boyut';

  @override
  String get danmaku_area => 'Alan';

  @override
  String get danmaku_density => 'Yoğunluk';

  @override
  String get danmaku_hide_spam => 'Spam\'i gizle';

  @override
  String get danmaku_hide_types => 'Yorum türlerini gizle';

  @override
  String get danmaku_scrolling => 'Akan';

  @override
  String get danmaku_top => 'Üst';

  @override
  String get danmaku_bottom => 'Alt';

  @override
  String get danmaku_repeats => 'Tekrarlar';

  @override
  String get include_danmaku => 'Danmaku\'yu da indir';

  @override
  String get downloading_file => 'Dosya indiriliyor…';

  @override
  String get file_not_downloaded =>
      'Dosya indirilemedi. Bağlantıyı kontrol edip yeniden deneyin.';

  @override
  String book_file_missing(String folder) {
    return 'Dosya “$folder” klasöründe değil: taşınmış, yeniden adlandırılmış veya silinmiş.';
  }

  @override
  String local_title_missing(String folder) {
    return 'Dosyaları “$folder” klasöründe değil: taşınmış, yeniden adlandırılmış veya silinmiş. İlerlemeniz korunur.';
  }

  @override
  String get local_missing_badge => 'Kayıp';

  @override
  String get add_new_books_to => 'Yeni kitapların ekleneceği yer';

  @override
  String get keep_books_downloaded_tip =>
      'iCloud Drive\'daki kitaplar yer açmak için cihazdan kaldırılıp açıldığında yeniden indirilebilir. Cihazda tutmak için Dosyalar\'da klasörü basılı tutup “İndirilmiş Tut”u seçin.';

  @override
  String book_not_added(String folder) {
    return '“$folder” klasörüne ulaşılamıyor, bu yüzden hiçbir şey eklenmedi. Ayarlar, İndirmeler ve depolama altından klasörü yeniden seçin.';
  }

  @override
  String book_folder_not_set_up(String folder) {
    return 'Bu cihazda yok: “$folder” klasörü burada ayarlanmamış. Onu içeren klasörü ekleyin, açılır.';
  }

  @override
  String get book_still_downloading =>
      'iCloud dosyayı hâlâ indiriyor. Birazdan yeniden deneyin.';

  @override
  String get local_icloud_download_failed =>
      'iCloud bu kitabı indiremedi. Bağlantıyı kontrol edip yeniden deneyin.';

  @override
  String book_downloading(String name, String size) {
    return '$name indiriliyor ($size)…';
  }

  @override
  String book_downloading_name(String name) {
    return '$name indiriliyor…';
  }

  @override
  String book_format_unsupported(String format, String message) {
    return '$format kitapları desteklenmiyor: $message';
  }

  @override
  String get set_up_folders => 'Klasörleri ayarla';

  @override
  String get repick_folder => 'Klasörü yeniden seç';

  @override
  String book_already_there(String names) {
    return 'Kitap klasörünüzde zaten var: $names';
  }

  @override
  String get import_volumes_title => 'Tek bir içeriğin ciltleri mi?';

  @override
  String import_volumes_msg(int count, String name) {
    return 'Bu $count dosya “$name” ciltleri gibi görünüyor. Tek içerik olarak mı eklensin, ayrı kitaplar olarak mı kalsın?';
  }

  @override
  String get import_volumes_one => 'Tek içerik';

  @override
  String get import_volumes_separate => 'Ayrı kitaplar';

  @override
  String delete_local_files_msg(String files) {
    return '$files klasöründen silinir. Klasörü paylaşan tüm cihazlardan kaybolur ve bu geri alınamaz.';
  }

  @override
  String get added_to_library => 'Kütüphaneye eklendi';

  @override
  String books_added(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kitap eklendi',
      one: '1 kitap eklendi',
    );
    return '$_temp0';
  }

  @override
  String adding_book(String name) {
    return '$name ekleniyor…';
  }

  @override
  String book_open_failed(String name, String reason) {
    return '$name açılamadı: $reason';
  }

  @override
  String get pick_folder_hint =>
      'Seçicide istediğiniz klasörün içine girip Aç\'a dokunun';

  @override
  String get folders_unavailable => 'Bu kurulumda klasör seçilemiyor';

  @override
  String folders_unavailable_why(String signed, String bundle) {
    return 'İmzalama hizmetiniz Tabiyomi\'yi $signed olarak imzaladı, oysa uygulamanın kendi kimliği $bundle. iOS, bir uygulamanın klasör ve dosyaları yerinde açmasına yalnızca ikisi eşleşince izin verir; bu yüzden burada klasör seçilemez ve Dosyalar\'dan Tabiyomi ile kitap açmak başarısız olur. Bunun yerine kitaplarınızı Tabiyomi\'nin kendi klasörüne koyun (Dosyalar › iPhone\'umda › Tabiyomi › local; uygulama burayı kendisi okur) veya İçe Aktar ile ekleyin.';
  }

  @override
  String get show_in_files => 'Dosyalar\'da göster';

  @override
  String get remove_from_library => 'Kütüphaneden kaldır';

  @override
  String get delete_file_everywhere => 'Dosyayı her yerden sil';

  @override
  String local_files_not_deleted(String titles) {
    return 'Bazı dosyalar silinemedi, bu yüzden bunlar kütüphanede kalıyor: $titles';
  }

  @override
  String get keep_on_this_device => 'Bu cihazda tut';

  @override
  String get also_delete_downloads => 'İndirilen dosyalarını da sil';

  @override
  String get backup_restored => 'Yedek geri yüklendi';

  @override
  String get app_lock_turned_off_no_passcode =>
      'Uygulama kilidi kapalı: bu cihazda artık kilidi açacak parola veya biyometri yok.';

  @override
  String get photos_access_denied =>
      'Tabiyomi\'nin Fotoğraflar\'a ekleme izni yok. Ayarlar > Gizlilik ve Güvenlik > Fotoğraflar\'dan izin verin.';

  @override
  String get picture_not_saved => 'Resim kaydedilemedi';

  @override
  String get picture_not_available => 'Resim henüz yüklenmedi';

  @override
  String get downloads_stay_where_they_are =>
      'Şimdiye kadarki indirmeler bulundukları klasörde kalır. Klasör durduğu sürece uygulama onları orada bulup silebilir. Yeni indirmeler yeni klasöre gider.';

  @override
  String get mark_previous_as_read => 'Öncekileri okundu olarak işaretle';

  @override
  String get already_downloaded_or_queued => 'Zaten indirilmiş veya kuyrukta';

  @override
  String get no_unread_to_download => 'İndirilecek okunmamış bölüm yok';

  @override
  String get no_unwatched_to_download => 'İndirilecek izlenmemiş bölüm yok';

  @override
  String get no_chapters => 'Bölüm yok';

  @override
  String get no_episodes => 'Bölüm yok';

  @override
  String get no_chapters_match_filters => 'Filtrelere uyan bir şey yok';

  @override
  String get clear_filters => 'Filtreleri temizle';

  @override
  String get pull_to_refresh_chapters =>
      'Kaynağa yeniden sormak için aşağı çekin.';

  @override
  String get device_sync_invite_failed =>
      'Eşleştirme açılamadı. Bu cihazın ana cihaz olduğundan emin olup yeniden deneyin.';

  @override
  String tracker_update_pending(String tracker) {
    return '$tracker güncellenemedi. Uygulama açılınca veya ağ gelince yeniden gönderilir.';
  }

  @override
  String get tracker_not_sent_yet =>
      'İlerleme henüz gönderilmedi: uygulama açılınca veya ağ gelince gönderilecek';

  @override
  String tracker_login_failed(String tracker) {
    return '$tracker oturumu açılamadı. Yeniden deneyin.';
  }

  @override
  String get shelf_search_results => 'Arama sonuçları';

  @override
  String get shelf_continue_watching_series => 'Dizileri izlemeye devam et';

  @override
  String get shelf_continue_watching_movies => 'Filmleri izlemeye devam et';

  @override
  String get shelf_watchlist_series => 'İzleme listesi: diziler';

  @override
  String get shelf_watchlist_movies => 'İzleme listesi: filmler';

  @override
  String get shelf_trending_series => 'Gündemdeki diziler';

  @override
  String get shelf_trending_movies => 'Gündemdeki filmler';

  @override
  String get shelf_popular_series => 'Popüler diziler';

  @override
  String get shelf_popular_movies => 'Popüler filmler';

  @override
  String get shelf_top_series => 'Tüm zamanların en iyi dizileri';

  @override
  String get shelf_top_movies => 'Tüm zamanların en iyi filmleri';

  @override
  String get shelf_airing_series => 'Yayındaki diziler';

  @override
  String get shelf_airing_anime => 'Yayındaki animeler';

  @override
  String get shelf_popular_anime => 'Popüler animeler';

  @override
  String get shelf_upcoming_anime => 'Yakında gelecek animeler';

  @override
  String get shelf_latest_anime => 'En yeni animeler';

  @override
  String get shelf_best_rated_anime => 'En yüksek puanlı animeler';

  @override
  String get shelf_trending_anime => 'Gündemdeki animeler';

  @override
  String get shelf_continue_reading => 'Okumaya devam et';

  @override
  String get shelf_popular_manga => 'Popüler mangalar';

  @override
  String get shelf_top_manga => 'En iyi mangalar';

  @override
  String get shelf_top_manhwa => 'En iyi manhwalar';

  @override
  String get shelf_top_manhua => 'En iyi manhualar';

  @override
  String get shelf_upcoming_manga => 'Yakında gelecek mangalar';

  @override
  String get shelf_trending_manga => 'Gündemdeki mangalar';

  @override
  String get shelf_latest_manga => 'En yeni mangalar';

  @override
  String get shelf_best_rated_manga => 'En yüksek puanlı mangalar';

  @override
  String get shelf_trending_novels => 'Gündemdeki romanlar';

  @override
  String get shelf_popular_novels => 'Popüler romanlar';

  @override
  String get shelf_best_rated => 'En yüksek puanlılar';

  @override
  String get shelf_most_read => 'En çok okunanlar';

  @override
  String repositories_not_read(String names) {
    return 'Okunamadı: $names';
  }

  @override
  String extensions_updated(String names) {
    return 'Güncellenen uzantılar: $names';
  }

  @override
  String extensions_not_updated(String names) {
    return 'Güncellenemedi: $names';
  }

  @override
  String get pull_to_refresh_extensions =>
      'Depoları yeniden okumak için aşağı çekin.';

  @override
  String get check_for_extension_updates_subtitle =>
      'Uygulama açılınca depoları okur. Şimdi okumak için Uzantılar sekmesinde aşağı çekin.';

  @override
  String get android_proxy_description =>
      'İsteğe bağlı: Mihon uzantılarını çalıştırmak için M-Extension-Server çalışan bir cihazın adresi.';

  @override
  String get delete_cookies_message =>
      'Bu, uygulamadaki bu kaynağın sitesinden oturumunuzu kapatır.';

  @override
  String get uninstall_extension_detail =>
      'Ayarları ve oturumları kaldırılır. Kütüphanenizdeki içerikler kalır.';

  @override
  String get needs_page_tap_zones =>
      'Bunu kullanmak için “Sayfa çevirmek için kenarlara dokunun” seçeneğini açın.';

  @override
  String get auto_library_update_when =>
      'Uygulama açılınca veya öne gelince, bu süre geçtiyse kütüphanede yeni bölüm arar. Uygulama kapalıyken asla çalışmaz.';

  @override
  String get user_agent_reset_hint => 'Varsayılana dönmek için boş bırakın.';

  @override
  String get paused => 'Duraklatıldı';

  @override
  String get queued => 'Kuyrukta';

  @override
  String get download_empty_chapter => 'Kaynak boş bir bölüm gönderdi';

  @override
  String get drag_to_reorder => 'Sıralamak için sürükleyin';

  @override
  String get bar_mark_read => 'Okundu';

  @override
  String get bar_mark_unread => 'Okunmadı';

  @override
  String get bar_mark_seen => 'İzlendi';

  @override
  String get bar_mark_unseen => 'İzlenmedi';

  @override
  String get bar_mark_previous => 'Öncekiler';

  @override
  String get bar_unbookmark => 'Kaldır';

  @override
  String get bar_buttons_title => 'Çubuktaki düğmeler';

  @override
  String get bar_buttons_help =>
      'Sırayı değiştirmek için sürükleyin. Kapalı olanlar üstteki ⋮ içinde kalır.';

  @override
  String get bar_buttons_help_player =>
      'Sırayı değiştirmek için sürükleyin. Kapalı olanlar Ayarlar\'da kalır.';

  @override
  String get bar_buttons_help_remote =>
      'Sırayı değiştirmek için okları kullanın. Kapalı olanlar üstteki ⋮ içinde kalır.';

  @override
  String get bar_names => 'Düğmelerin altında adlar';

  @override
  String get bar_names_info => 'Okuyucularda ve oynatıcıda';

  @override
  String get bar_always_there => 'hep görünür';

  @override
  String get bar_pages => 'Sayfalar';

  @override
  String get bar_mode => 'Mod';

  @override
  String get bar_crop => 'Kırp';

  @override
  String get bar_double => 'Çift';

  @override
  String get bar_save_page => 'Sayfayı kaydet';

  @override
  String get bar_web => 'Web';

  @override
  String reader_read_from(String group) {
    return '$group çevirisini oku';
  }

  @override
  String get reader_read_copy => 'Diğer kopyayı oku';

  @override
  String get delete_all_downloads => 'Tüm indirmeleri sil';

  @override
  String get delete_all_downloads_message =>
      'İndirilen tüm bölümler bu cihazdan silinir ve indirme kuyruğu boşaltılır. İçerikler kütüphanenizde kalır.';

  @override
  String get downloads_deleted => 'İndirmeler silindi';

  @override
  String get local_folders_read => 'Yerel klasörler yeniden okundu';

  @override
  String local_folder_overlap(String name) {
    return 'Bu, zaten eklenmiş olan $name ile çakışıyor.';
  }

  @override
  String local_folder_access_restored(String name) {
    return '$name erişimi geri geldi.';
  }

  @override
  String get local_folder_cant_reach => 'Ulaşılamıyor';

  @override
  String get local_folder_access_lost => 'Erişim kayboldu';

  @override
  String get local_folder_repick => 'Yeniden seç';

  @override
  String get local_folder_change_location => 'Konumu değiştir';

  @override
  String get remove_local_folder => 'Klasörü kaldır';

  @override
  String remove_local_folder_confirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Klasör yeniden eklenene dek $count içerik gizlenir.',
      one: 'Klasör yeniden eklenene dek 1 içerik gizlenir.',
      zero: 'Hiçbir içerik gizlenmez.',
    );
    return 'Dosyalarınız yerinde kalır. $_temp0';
  }

  @override
  String local_folder_titles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count içerik',
      one: '1 içerik',
    );
    return '$_temp0';
  }

  @override
  String get local_folders_all => 'Tümü';

  @override
  String get local_empty_no_folder => 'Henüz klasör yok';

  @override
  String get local_empty_no_folder_msg =>
      'Kitap, manga veya anime içeren bir klasör ekleyin ya da Dosyalar\'dan bir dosya açın.';

  @override
  String get local_empty_no_titles => 'Klasörlerinizde bir şey bulunamadı';

  @override
  String get local_formats_novel =>
      'Kitaplar EPUB, MOBI, AZW3, FB2 ve TXT dosyalarından okunur: tek dosya ya da her başlık için bir klasör.';

  @override
  String get local_formats_novel_no_web =>
      'Kitaplar EPUB ve TXT dosyalarından okunur: tek dosya ya da her başlık için bir klasör. MOBI, AZW3 ve FB2 desteklenmez.';

  @override
  String get local_formats_manga =>
      'Her içerik bir bölüm klasörüdür: görsel klasörleri veya CBZ, ZIP, CBT ve TAR dosyaları. Görseller JPG, PNG ve WebP olur.';

  @override
  String get local_formats_anime =>
      'Her içerik video dosyaları (MP4, MKV, MOV, AVI, FLV, WMV veya MPEG) ya da ses dosyaları klasörüdür. Tek dosyalık sesli kitap (M4B, MP3, M4A, AAC, OGG, Opus veya FLAC) tek başına da durabilir.';

  @override
  String get local_book_in_icloud =>
      'Bu kitap hâlâ iCloud\'da, henüz bu cihazda değil.';

  @override
  String get local_book_in_icloud_short => 'iCloud\'da';

  @override
  String get local_book_cant_read => 'Okunamıyor';

  @override
  String local_book_unreadable_error(Object name, Object error) {
    return '$name okunamadı: $error';
  }

  @override
  String local_source_summary(int titles, int folders) {
    String _temp0 = intl.Intl.pluralLogic(
      folders,
      locale: localeName,
      other: '$folders klasörde',
      one: '1 klasörde',
    );
    String _temp1 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titles içerik',
      one: '1 içerik',
    );
    return '$_temp0 $_temp1';
  }

  @override
  String get local_source_empty => 'Henüz bir şey bulunamadı';

  @override
  String get local_title_gone => 'Bu içerik artık klasörlerinizde değil.';

  @override
  String local_folder_name_used(String name) {
    return '$name adlı bir klasör zaten var.';
  }

  @override
  String get local_folder_name_invalid => 'Ad / veya \\ içeremez';

  @override
  String get details => 'Ayrıntılar';

  @override
  String get sync_pair_again =>
      'Ana cihaz artık bu cihazı tanımıyor. Ayarlar > Yedekleme ve senkronizasyon\'dan yeniden eşleştirin.';

  @override
  String get book_copy => 'Kopyala';

  @override
  String get book_highlight => 'Vurgula';

  @override
  String get book_note => 'Not';

  @override
  String get book_go_to_note => 'Nota git';

  @override
  String get book_copied => 'Kopyalandı';

  @override
  String get book_lookup_copy_text => 'Seçilen metni kopyala';

  @override
  String book_cannot_open(String message) {
    return 'Bu kitap açılamıyor: $message';
  }

  @override
  String get book_cannot_open_now => 'Bu kitap şu anda açılamıyor.';

  @override
  String get book_format_not_supported =>
      'Bu cihazın okuyucusu yalnızca EPUB ve TXT kitapları açabilir. Burada okumak için kitabı EPUB\'a dönüştürün.';

  @override
  String get book_back => 'Geri';

  @override
  String book_back_to_page(String page) {
    return '$page. sayfaya dön';
  }

  @override
  String get book_back_to_timer => 'Zamanlayıcının başladığı yere dön';

  @override
  String get bar_listen => 'Dinle';

  @override
  String get bar_rotate => 'Döndür';

  @override
  String get bar_scroll => 'Kaydır';

  @override
  String book_page(String page) {
    return 'Sayfa $page';
  }

  @override
  String book_chapter_short(String number) {
    return 'Böl. $number';
  }

  @override
  String get book_contents => 'İçindekiler';

  @override
  String get book_bookmarks => 'Yer imleri';

  @override
  String get book_highlights => 'Vurgular';

  @override
  String get book_look => 'Temalar ve Ayarlar';

  @override
  String book_page_of(String current, String total) {
    return '$current / $total';
  }

  @override
  String book_chapter_of(String current, String total) {
    return 'Bölüm $current / $total';
  }

  @override
  String book_minutes_left(int count) {
    return 'Bölümde $count dk kaldı';
  }

  @override
  String book_pages_left(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bölümde $count sayfa kaldı',
      one: 'Bölümde 1 sayfa kaldı',
    );
    return '$_temp0';
  }

  @override
  String book_time_left_book(String time) {
    return 'Kitapta $time kaldı';
  }

  @override
  String book_hours_minutes(int hours, int minutes) {
    return '$hours sa $minutes dk';
  }

  @override
  String get book_status_cycle => 'Diğer ilerlemeyi göster';

  @override
  String get book_highlight_deleted => 'Vurgu silindi';

  @override
  String get book_bookmark_removed => 'Yer imi kaldırıldı';

  @override
  String get book_incognito_not_saved =>
      'Gizli mod: vurgular ve notlar kaydedilmez.';

  @override
  String get book_underline => 'Altını çiz';

  @override
  String get book_color_yellow => 'Sarı';

  @override
  String get book_color_green => 'Yeşil';

  @override
  String get book_color_blue => 'Mavi';

  @override
  String get book_color_pink => 'Pembe';

  @override
  String get book_color_purple => 'Mor';

  @override
  String get book_search_previous => 'Önceki sonuç';

  @override
  String get book_search_next => 'Sonraki sonuç';

  @override
  String book_search_position(int current, int total) {
    return '$current / $total';
  }

  @override
  String get book_settings_reset => 'Ayarlar sıfırlandı';

  @override
  String get vocabulary_no_match => 'Eşleşen kayıtlı kelime yok';

  @override
  String vocabulary_deleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kelime silindi',
      one: 'Kelime silindi',
    );
    return '$_temp0';
  }

  @override
  String get book_export => 'Dışa aktar';

  @override
  String get book_no_bookmarks =>
      'Henüz yer imi yok. Sayfayı işaretlemek için üstteki yer imine dokunun.';

  @override
  String get book_no_highlights =>
      'Henüz vurgu yok. Vurgulamak veya not eklemek için metin seçin.';

  @override
  String get book_search_hint => 'Bu kitapta ara';

  @override
  String book_go_to_page(String page) {
    return '$page. sayfaya git';
  }

  @override
  String book_go_to_chapter(String number) {
    return '$number. bölüme git';
  }

  @override
  String book_search_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sonuç',
      one: '1 sonuç',
      zero: 'Sonuç yok',
    );
    return '$_temp0';
  }

  @override
  String get book_ios_dictionary => 'iOS Sözlüğü';

  @override
  String get book_translate_into => 'Çeviri dili';

  @override
  String get book_second_language => 'İkinci dil';

  @override
  String book_second_language_for(String language) {
    return 'Zaten $language olan metinler için';
  }

  @override
  String get book_lookup => 'Sözlükte ara';

  @override
  String get book_device_language => 'Cihaz dili';

  @override
  String get book_lookup_speak => 'Seslendir';

  @override
  String get book_lookup_save => 'Kelime listesine kaydet';

  @override
  String get book_lookup_saved => 'Kelime listesine kaydedildi';

  @override
  String get book_lookup_known => 'Zaten kayıtlı';

  @override
  String get book_lookup_saved_empty => 'Anlamsız kaydedildi';

  @override
  String get book_lookup_removed => 'Kelime listesinden kaldırıldı';

  @override
  String get book_lookup_try_part => 'Bir kısmını arayın:';

  @override
  String book_lookup_needs_download(String languages) {
    return 'Çeviri için ($languages) bir kez indirme gerekir, sonra çevrimdışı çalışır.';
  }

  @override
  String get book_lookup_download => 'İndir';

  @override
  String book_lookup_downloading(String languages) {
    return 'Bu cihazda çeviri hazırlanıyor: $languages';
  }

  @override
  String book_lookup_same(String language) {
    return 'Bu zaten $language. Çevirmek için ikinci bir dil seçin.';
  }

  @override
  String get book_lookup_search_languages => 'Dil ara';

  @override
  String get book_lookup_on_device => 'Bu cihazda';

  @override
  String get book_lookup_recent => 'Son kullanılanlar';

  @override
  String get book_lookup_all => 'Tüm diller';

  @override
  String get book_chapter_slow => 'Bu bölümün yüklenmesi çok uzun sürüyor.';

  @override
  String get book_lookup_instant => 'Basılı tutulan kelimenin kartını hemen aç';

  @override
  String get book_lookup_edge => 'Kart konumu';

  @override
  String get book_lookup_auto => 'Otomatik';

  @override
  String get book_lookup_top => 'Üst';

  @override
  String get book_lookup_bottom => 'Alt';

  @override
  String get book_lookup_to_top => 'Kartı üste taşı';

  @override
  String get book_lookup_to_bottom => 'Kartı alta taşı';

  @override
  String get book_lookup_in_sentence => 'Bu cümlede';

  @override
  String get book_lookup_ask_meaning => 'Buradaki anlamını yapay zekâya sor';

  @override
  String get book_lookup_find => 'Bu kitapta bul';

  @override
  String get book_lookup_remove => 'Kelime listesinden kaldır';

  @override
  String get book_translate => 'Çevir';

  @override
  String get book_dictionary => 'Sözlük';

  @override
  String get book_translator => 'Çevirmen';

  @override
  String get book_lookup_translation => 'Çeviri';

  @override
  String get book_lookup_back => 'Geri';

  @override
  String get book_pronunciation => 'Telaffuz';

  @override
  String book_lookup_similar(String words) {
    return 'Benzer: $words';
  }

  @override
  String book_lookup_no_entry(String word) {
    return 'Sözlüklerin hiçbirinde “$word” yok.';
  }

  @override
  String book_lookup_no_entry_in(String word, String dictionary) {
    return '$dictionary sözlüğünde “$word” yok.';
  }

  @override
  String book_lookup_unreachable(String dictionary) {
    return '$dictionary sözlüğüne ulaşılamadı. Bağlantınızı kontrol edin.';
  }

  @override
  String book_lookup_blocked(String dictionary) {
    return '$dictionary isteği reddetti.';
  }

  @override
  String book_lookup_unreadable(String dictionary) {
    return '$dictionary yanıt verdi ama yanıt okunamadı.';
  }

  @override
  String get book_offline_missing =>
      'Çevrimdışı sözlük henüz bu cihazda değil.';

  @override
  String book_lookup_phrase(String phrase) {
    return '“$phrase” ifadesini ara';
  }

  @override
  String book_lookup_needs_key(String name) {
    return '$name için anahtarınız gerekli: sözlük ayarlarında Çevirmen altından ekleyin.';
  }

  @override
  String book_lookup_key_refused(String name, String detail) {
    return '$name anahtarı reddetti$detail.';
  }

  @override
  String book_lookup_quota(String name, String detail) {
    return '$name: çok fazla istek veya kota doldu$detail.';
  }

  @override
  String book_lookup_cannot_reach(String name) {
    return '$name hizmetine ulaşılamadı.';
  }

  @override
  String book_lookup_timeout(String name) {
    return '$name zamanında yanıt vermedi.';
  }

  @override
  String book_lookup_cannot_translate(String name, String languages) {
    return '$name bunu çeviremiyor: $languages.';
  }

  @override
  String book_lookup_translate_error(String name, String detail) {
    return '$name bunu çeviremedi$detail.';
  }

  @override
  String book_lookup_try(String name) {
    return '$name ile dene';
  }

  @override
  String get book_lookup_not_saved => 'Kelime kaydedilemedi.';

  @override
  String get book_dictionary_cambridge_zh => 'Cambridge İngilizce–Çince';

  @override
  String get book_dictionary_cambridge_zh_short => 'Cambridge EN–ZH';

  @override
  String get book_dictionary_about_youdao => 'İki dilli';

  @override
  String get book_dictionary_about_bing => 'İki dilli, örnekli';

  @override
  String get book_dictionary_about_cambridge_zh => 'İki dilli, öğrenenler için';

  @override
  String get book_dictionary_about_offline => 'Çevrimdışı, iki dilli';

  @override
  String get book_dictionary_about_cambridge => 'Öğrenenler için, seviyeli';

  @override
  String get book_dictionary_about_oxford => 'Öğrenenler için';

  @override
  String get book_dictionary_about_longman => 'Öğrenenler için';

  @override
  String get book_dictionary_about_google => 'Kısa tanımlar ve eş anlamlılar';

  @override
  String get book_dictionary_about_vocabulary => 'Sade dille açıklanır';

  @override
  String get book_dictionary_en => 'İngilizce için sözlük';

  @override
  String get book_dictionary_zh => 'Çince için sözlük';

  @override
  String get book_dictionaries => 'Sözlükler';

  @override
  String get book_dictionary_other => 'Diğer diller için sözlük';

  @override
  String get book_dictionaries_order_note =>
      'Açık olan ilk sözlük yanıtlar. Onda kayıt yoksa veya ona ulaşılamazsa diğerleri bu sırayla devreye girer.';

  @override
  String get book_offline_state_missing => 'İndirilmedi';

  @override
  String get book_lookup_card_settings => 'Kart';

  @override
  String book_lookup_not_in(String dictionary, String other) {
    return '$dictionary sözlüğünde yok. $other sözlüğünden:';
  }

  @override
  String book_lookup_from(String why, String dictionary) {
    return '$why $dictionary sözlüğünden:';
  }

  @override
  String book_lookup_no_answer(String dictionaries) {
    return 'Şu sözlüklerden yanıt yok: $dictionaries.';
  }

  @override
  String get book_lookup_none_on => 'Bu kelime için tüm sözlükler kapalı.';

  @override
  String get book_lookup_did_you_mean => 'Bunu mu demek istediniz:';

  @override
  String get book_dictionary_about_apple =>
      'Apple\'ın sözlükleri, iOS Ayarlar\'da açılanlar';

  @override
  String get book_dictionary_about_guifan => 'Standart Çince, İngilizceli';

  @override
  String get book_dictionary_about_moedict =>
      'Tayvan sözlüğü, eski kelimeler de';

  @override
  String get book_dictionary_about_hanying => 'İki dilli';

  @override
  String get book_dictionary_about_cedict =>
      'Çevrimdışı, iki dilli · CC-CEDICT (CC BY-SA 4.0)';

  @override
  String get book_dictionary_about_baike => 'Ansiklopedi';

  @override
  String get book_dictionary_about_wiktionary => 'Özgür, çok dilli';

  @override
  String get book_lookup_google => 'Google\'da ara';

  @override
  String get book_translator_apple => 'Apple Çeviri';

  @override
  String get book_translator_ai => 'Yapay zekâ modeli';

  @override
  String get book_translator_about_google => 'Ücretsiz, anahtar gerekmez';

  @override
  String get book_translator_about_apple =>
      'Bu iPhone\'da: metin cihazdan çıkmaz';

  @override
  String get book_translator_about_deepl =>
      'DeepL API anahtarınız; ücretsiz planda ayda 500.000 karakter';

  @override
  String get book_translator_about_azure =>
      'Azure Translator anahtarınız; ücretsiz katmanda ayda 2 milyon karakter';

  @override
  String get book_translator_about_ai =>
      'Yapay zekâya sor\'un kullandığı hizmet; kelimenin buradaki anlamını da söyler';

  @override
  String get book_translator_key => 'Anahtar';

  @override
  String get book_translator_region => 'Bölge';

  @override
  String get book_translator_url => 'API adresi';

  @override
  String get book_translator_model => 'Model';

  @override
  String get book_translator_keys_stay =>
      'Anahtarlar bu cihazın güvenli depolamasında kalır. Senkronize edilmez; yalnızca parolayla kilitli bir yedek onları taşıyabilir.';

  @override
  String get book_translator_show_key => 'Anahtarı göster';

  @override
  String get book_translator_hide_key => 'Anahtarı gizle';

  @override
  String get book_translator_key_failed =>
      'Anahtar bu cihaza kaydedilemedi. Uygulama kapanana dek çalışır.';

  @override
  String get book_form_possessive => 'iyelik hâli';

  @override
  String get book_form_plural => 'çoğulu';

  @override
  String get book_form_past => 'geçmiş zamanı';

  @override
  String get book_form_past_participle => 'geçmiş zaman ortacı';

  @override
  String get book_form_ing => 'şimdiki zaman ortacı';

  @override
  String get book_form_third => 'üçüncü tekil kişisi';

  @override
  String get book_form_comparative => 'karşılaştırma derecesi';

  @override
  String get book_form_superlative => 'üstünlük derecesi';

  @override
  String book_form_of(String kinds, String base) {
    return '$base: $kinds';
  }

  @override
  String book_form_of_unknown(String base) {
    return '$base sözcüğünün bir biçimi';
  }

  @override
  String get book_lookup_more => 'Daha fazla';

  @override
  String get book_lookup_less => 'Daha az';

  @override
  String get book_offline_dictionary => 'Çevrimdışı sözlük';

  @override
  String book_offline_delete_msg(String size) {
    return 'Çevrimdışı sözlük silinsin mi? Kullanmak için yeniden indirilmesi gerekir ($size).';
  }

  @override
  String get book_offline_delete_failed => 'Sözlük silinemedi.';

  @override
  String book_offline_download(String size) {
    return 'İndir ($size)';
  }

  @override
  String book_offline_downloading(int percent) {
    return 'İndiriliyor… %$percent';
  }

  @override
  String get book_offline_failed => 'Sözlük indirilemedi.';

  @override
  String get book_auto_slower => 'Daha yavaş';

  @override
  String get book_auto_faster => 'Daha hızlı';

  @override
  String book_auto_wpm(int words) {
    return '$words kelime/dk';
  }

  @override
  String get book_translate_paragraphs => 'Paragraf altında çeviri';

  @override
  String get book_translate_paragraphs_about =>
      'Kelime aramak için seçilen çevirmenle';

  @override
  String get book_search_all_chapters => 'Tüm bölümlerde ara';

  @override
  String get book_search_opened_only =>
      'Yalnızca indirilen ve açılmış bölümler arandı; kalanlar kaynaktan alınır';

  @override
  String get book_pictures => 'Resimler';

  @override
  String book_picture_number(int number) {
    return 'Resim $number';
  }

  @override
  String get book_no_pictures => 'Bu kitapta resim yok.';

  @override
  String get book_no_pictures_opened =>
      'Şimdiye dek açılan bölümlerde resim yok.';

  @override
  String get book_pictures_all_chapters => 'Tüm bölümlere bak';

  @override
  String get book_pictures_opened_only =>
      'Yalnızca şimdiye dek açılan bölümlere bakıldı; diğerleri kaynaktan alınır';

  @override
  String get book_show_in_book => 'Kitapta göster';

  @override
  String get vocabulary => 'Kelime listesi';

  @override
  String get vocabulary_empty =>
      'Bir kitabın sözlük kartından kaydettiğiniz kelimeler burada görünür.';

  @override
  String get vocabulary_go_to_place => 'Yerine git';

  @override
  String get vocabulary_book_gone => 'O kitap artık kütüphanenizde değil.';

  @override
  String get vocabulary_all_books => 'Tüm kitaplar';

  @override
  String get vocabulary_review => 'Tekrar et';

  @override
  String vocabulary_review_today(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bugün $count kelime',
      one: 'Bugün 1 kelime',
    );
    return '$_temp0';
  }

  @override
  String get vocabulary_review_nothing => 'Tekrar edilecek kelime yok';

  @override
  String vocabulary_review_waits(String when) {
    return 'Tekrar edilecek kelime yok · sıradaki: $when';
  }

  @override
  String vocabulary_review_next(String when) {
    return 'Sıradaki: $when';
  }

  @override
  String get vocabulary_when_later => 'bugün daha sonra';

  @override
  String get vocabulary_when_tomorrow => 'yarın';

  @override
  String vocabulary_when_day(String day) {
    return '$day';
  }

  @override
  String vocabulary_review_left(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bugün $count tane kaldı',
      one: 'Bugün 1 tane kaldı',
    );
    return '$_temp0';
  }

  @override
  String get vocabulary_review_show => 'Cevabı göster';

  @override
  String get review_again => 'Tekrar';

  @override
  String get review_hard => 'Zor';

  @override
  String get review_good => 'İyi';

  @override
  String get review_easy => 'Kolay';

  @override
  String review_days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gün',
      one: '1 gün',
    );
    return '$_temp0';
  }

  @override
  String get vocabulary_review_done => 'Bugünlük bitti';

  @override
  String vocabulary_review_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kelime tekrar edildi',
      one: '1 kelime tekrar edildi',
    );
    return '$_temp0';
  }

  @override
  String get vocabulary_review_more => 'On tane daha';

  @override
  String get anki_add => 'Anki\'ye ekle';

  @override
  String get anki_export => 'Anki için dışa aktar';

  @override
  String get anki_added => 'Anki\'ye eklendi';

  @override
  String anki_send(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count yeni kelime gönder',
      one: '1 yeni kelime gönder',
    );
    return '$_temp0';
  }

  @override
  String anki_sent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kelime Anki\'ye gönderildi',
      one: '1 kelime Anki\'ye gönderildi',
    );
    return '$_temp0';
  }

  @override
  String get anki_updated => 'Anki\'de güncellendi';

  @override
  String get anki_connect_missing =>
      'Kart eklemek için Anki\'yi AnkiConnect eklentisiyle açın.';

  @override
  String get anki_mobile_missing => 'Kart eklemek için AnkiMobile\'ı yükleyin.';

  @override
  String anki_failed(String error) {
    return 'Anki kartı kabul etmedi: $error';
  }

  @override
  String get anki_settings => 'Anki kartları';

  @override
  String get anki_button => 'Tek dokunuşla kart';

  @override
  String get anki_button_info =>
      'Kelime kartındaki düğme onu hemen Anki\'ye ekler';

  @override
  String get anki_word_audio => 'Kelime sesi';

  @override
  String get anki_picture => 'Resim';

  @override
  String get anki_deck => 'Deste';

  @override
  String get anki_note_type => 'Not türü';

  @override
  String get anki_front_field => 'Ön yüz alanı';

  @override
  String get anki_back_field => 'Arka yüz alanı';

  @override
  String get anki_profile => 'AnkiMobile profili (isteğe bağlı)';

  @override
  String local_scan_failed(String error) {
    return 'Kitap klasörünüz okunamadı: $error';
  }

  @override
  String library_save_failed(String reason) {
    return 'Kütüphaneniz kaydedilemedi: $reason';
  }

  @override
  String local_icloud_waiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count kitap hâlâ iCloud\'da: bölümleri Wi-Fi\'de veya kitapları açınca gelir',
      one: '1 kitap hâlâ iCloud\'da: bölümleri Wi-Fi\'de veya kitabı açınca gelir',
    );
    return '$_temp0';
  }

  @override
  String local_books_unreadable(String names) {
    return 'Okunamadı: $names. Hasarlı veya DRM kilitli';
  }

  @override
  String local_folders_unreachable(String names) {
    return 'Açılamadı: $names. Klasör taşınmış ya da sürücüsü veya iCloud erişimi gitmiş olabilir';
  }

  @override
  String local_folder_unreachable(String names) {
    return '$names açılamıyor: klasöre artık erişilemiyor. Yeniden seçin.';
  }

  @override
  String get book_note_hint => 'Not ekle';

  @override
  String get book_finished => 'Sona geldiniz';

  @override
  String book_next(String name) {
    return 'Sıradaki: $name';
  }

  @override
  String get book_theme_auto => 'Otomatik';

  @override
  String get book_theme_white => 'Beyaz';

  @override
  String get book_theme_paper => 'Kâğıt';

  @override
  String get book_theme_calm => 'Sakin';

  @override
  String get book_theme_focus => 'Odak';

  @override
  String get book_theme_quiet => 'Sessiz';

  @override
  String get book_theme_night => 'Gece';

  @override
  String get book_theme_custom => 'Özel';

  @override
  String get book_font => 'Yazı tipi';

  @override
  String get book_font_original => 'Orijinal';

  @override
  String get book_font_zh => 'Çince kitaplar için yazı tipi';

  @override
  String book_font_delete_msg(String size) {
    return 'Bu yazı tipi silinsin mi? Kullanmak için yeniden indirilmesi gerekir ($size).';
  }

  @override
  String get book_font_failed => 'Yazı tipi indirilemedi.';

  @override
  String get book_view => 'Görünüm';

  @override
  String get book_view_books => 'Kitapların görünümü';

  @override
  String get book_view_web => 'Web romanlarının görünümü';

  @override
  String get book_view_pages => 'Sayfalar';

  @override
  String get book_view_scroll => 'Kaydırma';

  @override
  String get book_stop_at_chapter_ends => 'Bölüm sonlarında dur';

  @override
  String get book_page_turn => 'Sayfa çevirme';

  @override
  String get book_turn_slide => 'Kaydır';

  @override
  String get book_turn_curl => 'Kıvır';

  @override
  String get book_turn_fade => 'Solma';

  @override
  String get book_turn_none => 'Yok';

  @override
  String get book_two_pages => 'Geniş ekranda iki sayfa yan yana';

  @override
  String get book_taps => 'Dokunuşlar';

  @override
  String get book_taps_margins => 'Kenarlar çevirir';

  @override
  String get book_taps_forward => 'İkisi de ileri';

  @override
  String get book_taps_none => 'Yalnız kontroller';

  @override
  String get book_layout => 'Düzen';

  @override
  String get book_line_spacing => 'Satır aralığı';

  @override
  String get book_as_book => 'Kitaptaki';

  @override
  String get book_margins => 'Kenar boşlukları';

  @override
  String get book_line_length => 'Satır uzunluğu';

  @override
  String get book_character_spacing => 'Harf aralığı';

  @override
  String get book_word_spacing => 'Kelime aralığı';

  @override
  String get book_paragraphs => 'Paragraflar';

  @override
  String get book_paragraphs_indent => 'Girintili';

  @override
  String get book_paragraphs_spaced => 'Aralıklı';

  @override
  String get book_justify => 'Metni iki yana yasla';

  @override
  String get book_hyphenate => 'Tireleme';

  @override
  String get book_bold => 'Kalın metin';

  @override
  String get book_publisher_styles => 'Kitabın tasarımı';

  @override
  String get book_horizontal_text => 'Yatay metin';

  @override
  String get book_vertical_text => 'Dikey yazı';

  @override
  String get book_marks => 'İşaretler';

  @override
  String get book_no_marks =>
      'Henüz işaretlenen bir şey yok. Üstteki yer imine dokunun veya vurgulamak için metin seçin.';

  @override
  String get book_no_notes => 'Henüz not yok. Eklemek için metin seçin.';

  @override
  String book_note_line(String note) {
    return 'Not: $note';
  }

  @override
  String book_page_in_chapter(int page, int total) {
    return 'sayfa $page / $total';
  }

  @override
  String get book_other_buttons => 'Diğer düğmeler';

  @override
  String get book_jump_title => 'Şuraya git';

  @override
  String get book_jump_page => 'Sayfa';

  @override
  String get book_jump_chapter => 'Bölüm';

  @override
  String get book_jump_percent => 'Yüzde';

  @override
  String get book_line_guide => 'Satır kılavuzu';

  @override
  String get book_status_line => 'Durum satırı';

  @override
  String get book_show_page => 'Sayfa numarası';

  @override
  String get book_show_place => 'Sayfa veya bölüm numarası';

  @override
  String get book_show_pages_left => 'Bölümde kalan sayfa';

  @override
  String get book_show_time_left => 'Bölümde kalan süre';

  @override
  String get book_show_percent => 'Kitabın yüzdesi';

  @override
  String get book_read_aloud => 'Sesli oku';

  @override
  String get book_nothing_to_read => 'Burada sesli okunacak bir şey yok';

  @override
  String get book_sleep_timer => 'Uyku zamanlayıcısı';

  @override
  String book_sleep_in(int minutes) {
    return '$minutes dk';
  }

  @override
  String get book_sleep_chapter_end => 'Bölüm sonu';

  @override
  String get sleep_episode_end => 'Bölüm sonu';

  @override
  String get sleep_timer_paused => 'Uyku zamanlayıcısı duraklattı';

  @override
  String sleep_timer_again(String length) {
    return 'Uyku zamanlayıcısı yeniden kuruldu: $length';
  }

  @override
  String get sleep_time_left => 'Kalan süre';

  @override
  String get sleep_set_for => 'Ayarlanan';

  @override
  String get sleep_stops_at => 'Durma saati';

  @override
  String sleep_stops_at_time(String time) {
    return '$time saatinde durur';
  }

  @override
  String get sleep_or_at_end => 'Veya şunun sonunda dur';

  @override
  String get sleep_this_chapter => 'bu bölüm';

  @override
  String get sleep_this_file => 'bu dosya';

  @override
  String get sleep_this_episode => 'bu bölüm';

  @override
  String get sleep_the_book => 'kitap';

  @override
  String get sleep_whole_book => 'tüm kitap';

  @override
  String sleep_in(String time) {
    return '$time sonra';
  }

  @override
  String get tts_back_to_voice => 'Okunan metne dön';

  @override
  String get tts_voice_automatic => 'Otomatik';

  @override
  String get tts_voice_system => 'Sistemin sesi';

  @override
  String get book_voice => 'Ses';

  @override
  String get book_voice_premium => 'Premium';

  @override
  String get book_voice_enhanced => 'Geliştirilmiş';

  @override
  String get book_voice_download => 'Daha iyi bir Apple sesi edin';

  @override
  String get book_voice_download_how =>
      'Tabiyomi\'den çıkıp iOS\'un kendi Ayarlar\'ını (gri dişli) açın, ardından Erişilebilirlik › Okuma ve Konuşma › Sesler. Dili seçip Geliştirilmiş veya Premium yazan bir ses indirin. Sonra burada görünür.';

  @override
  String get speech_rules => 'Telaffuz kuralları';

  @override
  String get speech_rules_empty =>
      'Bir kural, bir adı, kelimeyi veya okunuşu herhangi bir ses okumadan önce istenen söyleyişle değiştirir.';

  @override
  String get speech_rule_add => 'Kural ekle';

  @override
  String get speech_rule_edit => 'Kuralı düzenle';

  @override
  String get speech_rule_find => 'Bul';

  @override
  String get speech_rule_replace => 'Şöyle söyle';

  @override
  String get speech_rule_regex => 'Düzenli ifade';

  @override
  String get speech_rule_sample => 'Örnek cümle';

  @override
  String get speech_rule_silent => 'Okunmaz';

  @override
  String speech_rule_sounds(String text) {
    return 'Okunuşu: $text';
  }

  @override
  String get speech_rule_deleted => 'Kural silindi';

  @override
  String get removed_from_library => 'Kütüphaneden kaldırıldı';

  @override
  String titles_removed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count içerik kütüphaneden kaldırıldı',
      one: '1 içerik kütüphaneden kaldırıldı',
    );
    return '$_temp0';
  }

  @override
  String get removed_with_imported_files =>
      'Kütüphaneden kaldırıldı, içe aktarılan dosyalar da';

  @override
  String titles_marked_read(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count içerik okundu olarak işaretlendi',
      one: '1 içerik okundu olarak işaretlendi',
    );
    return '$_temp0';
  }

  @override
  String titles_marked_unread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count içerik okunmadı olarak işaretlendi',
      one: '1 içerik okunmadı olarak işaretlendi',
    );
    return '$_temp0';
  }

  @override
  String get empty_category => 'Bu kategoride henüz bir şey yok';

  @override
  String get empty_category_hint =>
      'Seçmek için kütüphanede bir içeriği basılı tutun, sonra kategorilerini ayarlayın.';

  @override
  String library_update_found(int chapters, int titles) {
    String _temp0 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titles içerikte',
      one: '1 içerikte',
    );
    String _temp1 = intl.Intl.pluralLogic(
      chapters,
      locale: localeName,
      other: '$_temp0 $chapters yeni bölüm',
      one: '1 yeni bölüm',
      zero: 'Yeni bölüm yok',
    );
    return '$_temp1';
  }

  @override
  String library_update_found_episodes(int chapters, int titles) {
    String _temp0 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titles içerikte',
      one: '1 içerikte',
    );
    String _temp1 = intl.Intl.pluralLogic(
      chapters,
      locale: localeName,
      other: '$_temp0 $chapters yeni bölüm',
      one: '1 yeni bölüm',
      zero: 'Yeni bölüm yok',
    );
    return '$_temp1';
  }

  @override
  String library_update_skipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count içerik güncelleme ayarlarınız nedeniyle atlandı',
      one: '1 içerik güncelleme ayarlarınız nedeniyle atlandı',
    );
    return '$_temp0';
  }

  @override
  String get update_errors_cleared => 'Güncelleme hataları temizlendi';

  @override
  String get scale_type_fill_screen => 'Ekranı doldur';

  @override
  String get scale_type_shrink => 'Yalnızca küçült';

  @override
  String get danmaku_outline_thin => 'İnce';

  @override
  String get danmaku_outline_thick => 'Kalın';

  @override
  String get danmaku_no_outline => 'Kontur yok';

  @override
  String get player_finding_video => 'Video aranıyor';

  @override
  String get player_other_servers => 'Başka sunucu dene';

  @override
  String get player_release_to_cancel => 'İptal için bırakın';

  @override
  String get player_video_failed => 'Bu video yüklenmedi';

  @override
  String player_video_failed_from(String source) {
    return '$source videosu yüklenmedi';
  }

  @override
  String get danmaku_no_limit => 'Sınırsız';

  @override
  String get danmaku_white => 'Hepsi beyaz';

  @override
  String get reload_chapter => 'Bölümü yeniden yükle';

  @override
  String get downloads_disk_full =>
      'Depolama alanı yetersiz. İndirmeler duraklatıldı.';

  @override
  String n_chapters_queued_paused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bölüm kuyrukta. İndirmeler duraklatıldı.',
      one: '1 bölüm kuyrukta. İndirmeler duraklatıldı.',
    );
    return '$_temp0';
  }

  @override
  String n_episodes_queued_paused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bölüm kuyrukta. İndirmeler duraklatıldı.',
      one: '1 bölüm kuyrukta. İndirmeler duraklatıldı.',
    );
    return '$_temp0';
  }

  @override
  String get last_backup => 'Son yedekleme';

  @override
  String replace_summary_current_kinds(Object manga, Object anime, num novels) {
    String _temp0 = intl.Intl.pluralLogic(
      novels,
      locale: localeName,
      other: '$novels roman',
      one: '1 roman',
    );
    return 'Şu an kütüphanenizde $manga manga, $anime anime, $_temp0 var.';
  }

  @override
  String get device_sync_leave_message =>
      'Burada da orada da hiçbir şey silinmez. Bu arada burada sildikleriniz, bu cihaz yeniden katılırsa geri gelir.';

  @override
  String get sync_between_devices => 'Cihazların arasında';

  @override
  String get sync_through_storage => 'Kendi depolaman üzerinden';

  @override
  String get sync_pair_with => 'Bir cihaz veya sunucuyla eşleştir';

  @override
  String get sync_pair_with_summary => 'Kodunu tara veya bağlantısını yapıştır';

  @override
  String sync_let_others(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone ile',
      'ipad': 'iPad ile',
      'computer': 'bilgisayarla',
      'other': 'cihazla',
    });
    return 'Başkaları bu $_temp0 eşleşsin';
  }

  @override
  String get sync_let_others_summary => 'Uygulama açıkken kitaplığı o tutar';

  @override
  String get webdav_summary => 'Nextcloud, NAS, kendi sunucun';

  @override
  String get webdav_address => 'Adres';

  @override
  String get webdav_address_invalid => 'Bu bir adres değil';

  @override
  String get webdav_change => 'Adresi değiştir';

  @override
  String get webdav_connect => 'Bağlan';

  @override
  String sync_with_name(String name) {
    return '$name ile';
  }

  @override
  String get sync_other_way => 'Başka yolla eşitle';

  @override
  String get sync_stop_storage_message =>
      'Ne burada ne depolamada hiçbir şey silinmez.';

  @override
  String get storage_away => 'Depolamaya ulaşılamıyor';

  @override
  String get storage_away_help => 'Bağlantıyı ve adresi denetle.';

  @override
  String get storage_certificate => 'Bu cihaz sertifikasına güvenmiyor.';

  @override
  String get storage_sign_in => 'Ad veya parola yanlış.';

  @override
  String get storage_forbidden => 'Bu hesap oraya dosya kaydedemiyor.';

  @override
  String get storage_not_found => 'Bu adreste hiçbir şey yok.';

  @override
  String get storage_not_webdav => 'Bu adres WebDAV olarak yanıt vermiyor.';

  @override
  String get storage_conflict =>
      'Depolama dosyayı oraya koyamadı. Adresi denetle.';

  @override
  String get storage_locked =>
      'Depolamadaki bir dosya kilitli. Sonra yeniden dene.';

  @override
  String get storage_full => 'Depolama dolu.';

  @override
  String get storage_other => 'Depolama bir hatayla yanıt verdi.';

  @override
  String storage_file_damaged(String device) {
    return 'Depolamadaki $device kaynaklı bir dosya bozuk, atlandı.';
  }

  @override
  String storage_file_newer(String device) {
    return '$device daha yeni bir Tabiyomi kullanıyor. Gönderdiklerini almak için bunu güncelle.';
  }

  @override
  String get storage_device_unnamed => 'Başka bir cihaz';

  @override
  String get storage_devices_none => 'Henüz hiçbir cihaz burada eşitlenmedi';

  @override
  String get storage_forget_message =>
      'Dosyaları depolamadan kaldırılır. Eşitledikleri cihazlarında kalır.';

  @override
  String sync_upload_storage_what(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone\'daki',
      'ipad': 'iPad\'deki',
      'computer': 'bilgisayardaki',
      'other': 'cihazdaki',
    });
    return 'Diğer cihazların bu $_temp0 kitaplığını devralır';
  }

  @override
  String sync_download_storage_what(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'bilgisayar',
      'other': 'cihaz',
    });
    return 'Bu $_temp0 her şeyi diğer cihazlarından alır';
  }

  @override
  String get sync_upload_storage_info =>
      'Diğer cihazlarda da olan her şeyin üzerine bu cihazın verisi yazılır. Orada hiçbir şey silinmez.';

  @override
  String get sync_download_storage_info =>
      'Depolamadaki her şeyi alır. Bu cihazda hiçbir şey silinmez.';

  @override
  String get storage_forget_unnamed => 'Diğer cihaz kaldırılsın mı?';

  @override
  String get download_video_quality => 'Video kalitesi';

  @override
  String get download_video_quality_subtitle =>
      'Kaynak birkaç seçenek sunduğunda bölüm indirmede hangi videonun alınacağı.';

  @override
  String get download_video_first => 'Kaynağın ilki';

  @override
  String get download_video_best => 'En iyi';

  @override
  String get download_video_smallest => 'En küçük';

  @override
  String get keep_screen_on_while_downloading => 'İndirirken ekranı açık tut';

  @override
  String get keep_screen_on_while_downloading_subtitle =>
      'iOS 26\'dan itibaren sizin başlattığınız indirmeler ekran kilitliyken de sürer; diğerleri kısa süre sonra durur';

  @override
  String get default_category => 'Varsayılan kategori';

  @override
  String get default_category_description =>
      'Kütüphaneye eklediğiniz içeriğin gideceği yer';

  @override
  String get default_category_ask => 'Her zaman sor';

  @override
  String get default_category_none => 'Kategorisiz';

  @override
  String added_to_category(String name) {
    return '$name kategorisine eklendi';
  }

  @override
  String get change => 'Değiştir';

  @override
  String get mark_all_as_read => 'Tümünü okundu olarak işaretle';

  @override
  String get marked_as_read => 'Okundu olarak işaretlendi';

  @override
  String import_mode_message_kinds(String kinds) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'mangalarınız',
      'anime': 'animeleriniz',
      'other': 'manga ve animeleriniz',
    });
    return 'Bu yedek kütüphanenizle birleştirilsin mi, yoksa $_temp0 onunla mı değiştirilsin?';
  }

  @override
  String import_mode_replace_subtitle_kinds(String kinds) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'Mangalarınızı',
      'anime': 'Animelerinizi',
      'other': 'Manga ve animelerinizi',
    });
    return '$_temp0 siler, yerine bu yedektekileri koyar. Diğer her şey olduğu gibi kalır.';
  }

  @override
  String replace_summary_title_kinds(String kinds) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'Mangalarınız',
      'anime': 'Animeleriniz',
      'other': 'Manga ve animeleriniz',
    });
    return '$_temp0 değiştirilmeye hazır';
  }

  @override
  String replace_summary_message_kinds(
    String kinds,
    int currentCount,
    int backupCount,
  ) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'mangalarınızı',
      'anime': 'animelerinizi',
      'other': 'manga ve animelerinizi',
    });
    return 'Bu, $_temp0 ($currentCount seri) siler ve yerine bu yedekteki $backupCount seriyi koyar. Yerel kitaplar dahil diğer her şey kalır. Yalnızca geri alma ile döndürülebilir.';
  }

  @override
  String replace_result_message_kinds(String kinds, int count) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'Mangalarınız',
      'anime': 'Animeleriniz',
      'other': 'Manga ve animeleriniz',
    });
    return '$_temp0 yedekten $count seriyle değiştirildi.';
  }

  @override
  String get skip_intro_length => 'Atlama süresi';

  @override
  String get danmaku_delay => 'Yorum gecikmesi';

  @override
  String get danmaku_delay_hint =>
      'Erken (+) veya geç (-) gelen yorumlar için. Bu seri için saklanır.';

  @override
  String get fullscreen_phone_info => 'Okurken saati ve pili gizler.';

  @override
  String get restore_kotatsu_warning =>
      'Bu, mangalarınızı ve kategorilerini yedektekilerle değiştirir. Anime, roman ve yerel kitaplar kalır. Bölümler ve okuma ilerlemesi aktarılmaz.';

  @override
  String restore_missing_extensions(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kaynak yüklü değil: $names',
      one: '1 kaynak yüklü değil: $names',
    );
    return '$_temp0';
  }

  @override
  String get ask_ai => 'Yapay zekâya sor';

  @override
  String get ask_grammar => 'Dil bilgisi';

  @override
  String get ask_simpler => 'Daha basit';

  @override
  String get ask_background => 'Arka plan';

  @override
  String get ask_field_hint => 'Kendi sorunuzu sorun';

  @override
  String get ask_send => 'Gönder';

  @override
  String get ask_stop => 'Durdur';

  @override
  String get ask_thinking => 'Düşünüyor…';

  @override
  String ask_asking(String service) {
    return '$service hizmetine soruluyor…';
  }

  @override
  String get ask_this_iphone => 'Bu iPhone';

  @override
  String get ask_my_computer => 'Bilgisayarım';

  @override
  String get ask_other_address => 'Başka adres';

  @override
  String ask_stood_in(String problem) {
    return '$problem Onun yerine bu iPhone yanıtladı.';
  }

  @override
  String get ask_settings => 'Yapay zekâ ayarları';

  @override
  String ask_fail_no_key(String service) {
    return '$service için henüz anahtar yok.';
  }

  @override
  String ask_fail_incomplete(String service) {
    return '$service için adres ve model gerekli.';
  }

  @override
  String ask_fail_key(String service) {
    return '$service anahtarı kabul etmedi.';
  }

  @override
  String ask_fail_credit(String service) {
    return '$service hesabında kredi kalmadı.';
  }

  @override
  String ask_limit_reached(String service) {
    return '$service sınırına ulaştı.';
  }

  @override
  String ask_limit_of(String service, String what, String count) {
    String _temp0 = intl.Intl.selectLogic(what, {
      'tokens_minute': 'dakikada $count token',
      'tokens_day': 'günde $count token',
      'requests_day': 'günde $count istek',
      'other': 'dakikada $count istek',
    });
    return '$service bu modele $_temp0 izni veriyor.';
  }

  @override
  String ask_limit_goes_on(int seconds) {
    return '$seconds sn sonra kendiliğinden sürer.';
  }

  @override
  String ask_limit_try_in(String time) {
    return '$time sonra yeniden deneyin.';
  }

  @override
  String get ask_limit_try_later => 'Daha sonra yeniden deneyin.';

  @override
  String get ask_other_model => 'Başka model';

  @override
  String get ask_other_translator => 'Başka çevirmen';

  @override
  String ask_fail_network(String service) {
    return '$service hizmetine ulaşılamıyor. Bağlantıyı kontrol edin.';
  }

  @override
  String ask_fail_timeout(String service) {
    return '$service yanıt vermekte çok gecikti.';
  }

  @override
  String ask_fail_blocked(String service) {
    return '$service bu soruyu engelledi.';
  }

  @override
  String ask_fail_model(String service, String model) {
    return '$service, $model ile yanıt veremiyor. Başka bir model seçin.';
  }

  @override
  String ask_fail_plan(String service, String model) {
    return '$model için ücretli bir $service hesabı gerekiyor. Başka bir model seçin.';
  }

  @override
  String ask_fail_access(String service, String model) {
    return '$service anahtarınız $model modelini kullanamıyor. Başka bir model seçin.';
  }

  @override
  String ask_fail_too_long(String service) {
    return 'Bu, $service için çok uzun. Daha kısa bir seçim deneyin.';
  }

  @override
  String ask_fail_server(String service) {
    return '$service tarafında bir sorun var. Daha sonra yeniden deneyin.';
  }

  @override
  String ask_fail_empty(String service) {
    return '$service yanıt göndermedi.';
  }

  @override
  String get ask_fail_cut => 'Yanıt uzunluk sınırında kesildi.';

  @override
  String get ask_stopped => 'Durduruldu.';

  @override
  String ask_fail_error(String service, String detail) {
    return '$service yanıt veremedi: $detail';
  }

  @override
  String get ask_device_off =>
      'Modelini kullanmak için iPhone Ayarlar\'ından Apple Intelligence\'ı açın.';

  @override
  String get ask_device_downloading => 'iPhone modelini hâlâ indiriyor.';

  @override
  String get ask_device_ineligible =>
      'Bu iPhone Apple\'ın modelini çalıştıramaz.';

  @override
  String get ask_device_old => 'Apple\'ın modeli iOS 26 gerektirir.';

  @override
  String get ask_device_language => 'Bu iPhone\'un modeli bu dili konuşmuyor.';

  @override
  String get ask_device_about =>
      'Ücretsiz ve çevrimdışı; hiçbir şey iPhone\'dan çıkmaz';

  @override
  String get ask_keyless_note => 'Anahtarsız ücretsiz: dakikada 2 soru.';

  @override
  String ask_sent(String service) {
    return '$service seçimi, cümlesini ve paragrafını, kitabın adını ve yazarını ve sorularınızı alır.';
  }

  @override
  String get ask_sent_device => 'Her şey bu iPhone\'da kalır.';

  @override
  String get ask_sent_gemini =>
      'Google seçimi, cümlesini ve paragrafını, kitabın adını ve yazarını ve sorularınızı alır; ücretsiz anahtarlarla gönderilenleri ürünlerini geliştirmek için kullanabilir.';

  @override
  String get ask_sent_openrouter =>
      'OpenRouter seçimi, cümlesini ve paragrafını, kitabın adını ve yazarını ve sorularınızı modeli çalıştıran şirkete iletir.';

  @override
  String get ask_sent_ovh =>
      'OVHcloud seçimi, cümlesini ve paragrafını, kitabın adını ve yazarını ve sorularınızı alır. Hiçbirini saklamadığını belirtir.';

  @override
  String get ask_sent_own =>
      'Seçim, cümlesi ve paragrafı, kitabın adı ve yazarı ile sorularınız yazdığınız adrese gider.';

  @override
  String get ask_none => 'Ayarlanmadı';

  @override
  String get ask_group_paid => 'Ücretli';

  @override
  String get ask_group_own => 'Kendi hizmetiniz';

  @override
  String get ask_key_optional => 'Anahtar (isterse)';

  @override
  String get ask_get_key => 'Anahtar al';

  @override
  String get ask_choose_model => 'Hizmetin listesinden seç';

  @override
  String get ask_no_models => 'Listede model yok.';

  @override
  String get ask_models_works => 'Çalışanlar';

  @override
  String get ask_models_untried => 'Henüz denetlenmedi';

  @override
  String get ask_models_fail => 'Çalışmıyor';

  @override
  String get ask_models_check => 'Denetle';

  @override
  String ask_models_check_all(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tümünü denetle ($count)',
      one: 'Denetle',
    );
    return '$_temp0';
  }

  @override
  String ask_models_checking(int done, int total) {
    return 'Denetleniyor, $done/$total';
  }

  @override
  String get ask_models_patience => 'Yanıt için süre sınırı';

  @override
  String get ask_models_patience_about =>
      'Daha yavaş modeller “Çalışmıyor” altına girer.';

  @override
  String get ask_models_check_about =>
      'Denetim her modele kısa bir soru sorar.';

  @override
  String get ask_model_credit => 'Kredi gerektirir';

  @override
  String get ask_model_access => 'Anahtarınıza açık değil';

  @override
  String get ask_model_unfit => 'Soruları yanıtlamıyor';

  @override
  String get ask_model_free => 'Ücretsiz';

  @override
  String ask_model_slow(int seconds) {
    return '$seconds sn\'den uzun sürdü';
  }

  @override
  String ask_model_seconds(String seconds) {
    return '$seconds sn';
  }

  @override
  String ask_model_over(int seconds) {
    return '$seconds sn üzeri';
  }

  @override
  String ask_model_score(int score) {
    return '100 üzerinden $score';
  }

  @override
  String ask_model_score_about(int score) {
    return '100 üzerinden ≈$score';
  }

  @override
  String get ask_sort_both => 'En iyi';

  @override
  String get ask_sort_fast => 'En hızlı';

  @override
  String get ask_sort_smart => 'En zeki';

  @override
  String get ask_scores_from =>
      'En zeki: Arena\'nın kör oylamalarında 100 modelden kaçını geçtiği. ≈ yaşı ve fiyatından hesaplandı.';

  @override
  String ask_thinking_for(String model, int seconds) {
    return '$model $seconds sn\'dir düşünüyor.';
  }

  @override
  String get ask_testing => 'Test ediliyor…';

  @override
  String get ask_answer_in => 'Yanıt dili';

  @override
  String get ask_save_note => 'Kelimenin notu olarak kaydet';

  @override
  String get ask_note_saved => 'Kelimenin notuna kaydedildi';

  @override
  String book_lookup_all_senses(int count) {
    return '$count anlamın tümünü göster';
  }

  @override
  String get book_lookup_examples => 'Örnekler';

  @override
  String get book_lookup_has_none => 'madde yok';

  @override
  String get book_lookup_no_reply => 'yanıt yok';

  @override
  String get book_lookup_arrange => 'Sözlükleri düzenle…';

  @override
  String get book_lookup_wants_key => 'anahtar gerekli';

  @override
  String get book_lookup_keys_languages => 'Anahtarlar ve diller…';

  @override
  String get ask_meaning => 'Buradaki anlamı';

  @override
  String get ask_examples => 'Örnekler';

  @override
  String ask_about(String text) {
    return '“$text” hakkında soru sorun';
  }

  @override
  String get ask_again => 'Yeniden sor';

  @override
  String get ask_listen => 'Dinle';

  @override
  String get ask_device_stand_in =>
      'Hizmet yanıt vermediğinde bu iPhone\'u kullan';

  @override
  String get ask_who => 'Kim yanıtlasın?';

  @override
  String get ask_own_key => 'Kendi anahtarınızla';

  @override
  String get ask_own_key_about =>
      'Gemini ve Groq ücretsiz; ya da ChatGPT, Claude, DeepSeek…';

  @override
  String get ask_add_or_change => 'Ekle veya değiştir…';

  @override
  String get ask_who_answers => 'Yanıtlayan';

  @override
  String get ask_ready => 'Hazır';

  @override
  String get ask_not_ready => 'Anahtar gerekli';

  @override
  String get ask_add_service => 'Hizmet ekle';

  @override
  String get ask_add_service_about => 'Ücretsiz, ücretli, kendi bilgisayarınız';

  @override
  String get ask_answers => 'Yanıtlar';

  @override
  String get ask_language => 'Dil';

  @override
  String get ask_language_app => 'Uygulama';

  @override
  String get ask_language_book => 'Kitap';

  @override
  String get ask_length => 'Uzunluk';

  @override
  String get ask_length_short => 'Kısa';

  @override
  String get ask_length_long => 'Uzun';

  @override
  String get ask_at_once => 'Anlamını hemen sor';

  @override
  String get ask_at_once_about => '“Yapay zekâya sor” açılır açılmaz';

  @override
  String get ask_questions_on_card => 'Karttaki sorular';

  @override
  String get ask_own_question => 'Kendi sorunuz';

  @override
  String get ask_own_question_hint => 'Bu kelime nereden geliyor?';

  @override
  String ask_use_service(String service) {
    return '$service kullan';
  }

  @override
  String ask_remove_service(String service) {
    return '$service hizmetini kaldır';
  }

  @override
  String get ask_suggested => 'Önerilen';

  @override
  String ask_works(String service, String seconds) {
    return 'Çalışıyor. $service $seconds sn içinde yanıtladı.';
  }

  @override
  String get ask_get_free_key => 'Ücretsiz anahtar al';

  @override
  String get ask_with_free_key => 'Ücretsiz anahtarla';

  @override
  String get ask_no_key_about => 'Anahtarsız, dakikada 2 soru';

  @override
  String get ask_group_free_all => 'Ücretsiz';

  @override
  String get ask_translator_needs => 'Çeviri için bir hizmet seçin';

  @override
  String ask_removed(String service) {
    return '$service kaldırıldı';
  }

  @override
  String get manga_reader => 'Manga okuyucu';

  @override
  String get downloads_and_storage => 'İndirmeler ve depolama';

  @override
  String get backup_and_sync => 'Yedekleme ve senkronizasyon';

  @override
  String get group_files_sources => 'Dosyalar ve kaynaklar';

  @override
  String get settings_tab_backup => 'Yedekleme';

  @override
  String get settings_tab_pages => 'Sayfalar';

  @override
  String get settings_tab_controls => 'Kontroller';

  @override
  String get settings_tab_page => 'Sayfa';

  @override
  String get settings_tab_controls_screen => 'Kontroller ve ekran';

  @override
  String get settings_library_summary => 'Güncellemeler, kategoriler';

  @override
  String get settings_backup_summary =>
      'Yedekler, cihazlar arası senkronizasyon';

  @override
  String get settings_voice_per_language => 'Her dil için seçilir';

  @override
  String settings_needs_on(String name) {
    return '“$name” açıkken görünür';
  }

  @override
  String settings_needs_off(String name) {
    return '“$name” kapalıyken görünür';
  }

  @override
  String settings_needs_value(String name, String value) {
    return '“$name” değeri “$value” iken görünür';
  }

  @override
  String get settings_needs_dark => 'Koyu temada görünür';

  @override
  String get settings_needs_categories => 'Kategori olunca görünür';

  @override
  String get discard_changes => 'Değişiklikler atılsın mı?';

  @override
  String get discard => 'At';

  @override
  String get settings_needs_change =>
      'Geri alınabilir bir kütüphane değişikliğinden sonra görünür';

  @override
  String get flash_frequency => 'Yanıp sönme sıklığı';

  @override
  String get flash_length => 'Yanıp sönme süresi';

  @override
  String every_n_pages(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n sayfada bir',
      one: 'Her sayfada',
    );
    return '$_temp0';
  }

  @override
  String n_milliseconds(int n) {
    return '$n ms';
  }

  @override
  String get video_decoding => 'Video kod çözme';

  @override
  String get group_scripts => 'Betikler';

  @override
  String get subtitle_appearance => 'Altyazı görünümü';

  @override
  String chapter_numbered(int number) {
    return 'Bölüm $number';
  }

  @override
  String get add_files => 'Dosya ekle';

  @override
  String n_files(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n dosya',
      one: '1 dosya',
    );
    return '$_temp0';
  }

  @override
  String audio_time_left(String time) {
    return '$time kaldı';
  }

  @override
  String get downloads_by_title_info =>
      'Her içeriğin ne kadar yer kapladığını görün, bölümleri silin';

  @override
  String get free_space => 'Yer aç';

  @override
  String get delete_read_downloads => 'Okunan ve izlenenleri sil';

  @override
  String n_downloads(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count indirme',
      one: '1 indirme',
    );
    return '$_temp0';
  }

  @override
  String n_downloads_deleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count indirme silindi',
      one: 'İndirme silindi',
    );
    return '$_temp0';
  }

  @override
  String get sort_largest_first => 'En büyük önce';

  @override
  String page_of(int page, int total) {
    return 'Sayfa $page / $total';
  }

  @override
  String get unfinished => 'Bitmemiş';

  @override
  String get source_check_title => 'Kaynaklarımı denetle';

  @override
  String get source_check_subtitle => 'Yüklü her kaynaktan ilk sayfasını ister';

  @override
  String get source_check_start => 'Yeniden denetle';

  @override
  String get source_check_stop => 'Durdur';

  @override
  String source_check_progress(int done, int total) {
    return 'Denetleniyor: $done / $total yanıt verdi';
  }

  @override
  String source_check_last(String when) {
    return 'Son denetim: $when';
  }

  @override
  String source_check_attention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kaynak kontrol edilmeli',
      one: '1 kaynak kontrol edilmeli',
      zero: 'Yanıt veren her kaynak çalışıyor',
    );
    return '$_temp0';
  }

  @override
  String get source_check_waiting => 'Bekliyor';

  @override
  String get source_check_asking => 'Denetleniyor';

  @override
  String get source_check_unchecked => 'Denetlenmedi';

  @override
  String get source_check_works => 'Çalışıyor';

  @override
  String source_check_slow(int seconds) {
    return 'Çalışıyor ama yavaş ($seconds sn)';
  }

  @override
  String get source_problem_empty => 'Yanıtta içerik yok';

  @override
  String get source_problem_browser => 'Tarayıcıda doğrulama gerekiyor';

  @override
  String get source_problem_refused => 'Site isteği reddetti';

  @override
  String get source_problem_busy => 'Çok sık istendi: biraz bekleyin';

  @override
  String get source_problem_page_missing =>
      'Sayfa bulunamadı: site taşınmış olabilir';

  @override
  String get source_problem_site_not_found => 'Sitenin adresi bulunamadı';

  @override
  String get source_problem_no_connection => 'Bağlanılamadı';

  @override
  String get source_problem_site_down => 'Sitede sorun var';

  @override
  String get source_problem_timed_out => 'Zamanında yanıt yok';

  @override
  String get source_problem_extension => 'Uzantıda hata';

  @override
  String get source_check_open_web => 'Web görünümünde aç';

  @override
  String get source_check_hide => 'Kaynağı gizle';

  @override
  String source_hidden(String name) {
    return '$name gizlendi. Gözat\'taki filtre onu yeniden gösterir.';
  }

  @override
  String get sourceless_title => 'Kaynağı olmayan içerikler';

  @override
  String get sourceless_none => 'Kütüphanenizdeki her içeriğin kaynağı var';

  @override
  String sourceless_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count içerik',
      one: '1 içerik',
    );
    return '$_temp0';
  }

  @override
  String get sourceless_install => 'Yükle';

  @override
  String get sourceless_installing => 'Yükleniyor';

  @override
  String get missing_sources_title => 'Kütüphaneniz geri geldi';

  @override
  String n_manga(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count manga',
      one: '1 manga',
    );
    return '$_temp0';
  }

  @override
  String n_anime(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count anime',
      one: '1 anime',
    );
    return '$_temp0';
  }

  @override
  String n_novels(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count roman',
      one: '1 roman',
    );
    return '$_temp0';
  }

  @override
  String need_n_sources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Açılmaları için $count kaynak gerekiyor:',
      one: 'Açılmaları için bir kaynak gerekiyor:',
    );
    return '$_temp0';
  }

  @override
  String install_n_sources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kaynak yükle',
      one: '1 kaynak yükle',
    );
    return '$_temp0';
  }

  @override
  String installing_n_of(int index, int count) {
    return 'Yükleniyor: $index/$count';
  }

  @override
  String sources_installed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kaynak yüklendi',
      one: '1 kaynak yüklendi',
    );
    return '$_temp0';
  }

  @override
  String install_named(String name) {
    return '$name yükle';
  }

  @override
  String extension_installed(String name) {
    return '$name yüklendi';
  }

  @override
  String get open => 'Aç';

  @override
  String get later => 'Sonra';

  @override
  String missing_sources_unoffered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count içeriğin kaynağını depolarınızın hiçbiri sunmuyor. “Kaynağı olmayan içerikler” altında.',
      one: '1 içeriğin kaynağını depolarınızın hiçbiri sunmuyor. “Kaynağı olmayan içerikler” altında.',
    );
    return '$_temp0';
  }

  @override
  String restored_one(Object first) {
    return '$first.';
  }

  @override
  String restored_two(Object first, Object second) {
    return '$first ve $second.';
  }

  @override
  String restored_three(Object first, Object second, Object third) {
    return '$first, $second ve $third.';
  }

  @override
  String sources_need_repository(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count içeriğin kaynakları gerekiyor. Geldikleri depoları ekleyin.',
      one: '1 içeriğin kaynağı gerekiyor. Geldiği depoyu ekleyin.',
    );
    return '$_temp0';
  }

  @override
  String missing_sources_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kaynak eksik.',
      one: '1 kaynak eksik.',
    );
    return '$_temp0';
  }

  @override
  String missing_sources_waiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count içerik henüz açılmıyor.',
      one: '1 içerik henüz açılmıyor.',
    );
    return '$_temp0';
  }

  @override
  String get creator_search_all => 'Tüm kaynaklarda ara';

  @override
  String get discover => 'Keşfet';

  @override
  String get filter_languages => 'Dilleri filtrele';

  @override
  String get own_files => 'Kendi dosyalarınız';

  @override
  String sources_on_device(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone\'da',
      'ipad': 'iPad\'de',
      'computer': 'bilgisayarda',
      'other': 'cihazda',
    });
    return 'Bu $_temp0';
  }

  @override
  String get shelf_this_season => 'Bu sezon';

  @override
  String get source_advice_browser =>
      'Web görünümünde açıp doğrulamayı geçin, sonra yeniden deneyin.';

  @override
  String site_check_title(String site) {
    return '$site insan olduğunuzu bilmek istiyor';
  }

  @override
  String get site_check_advice =>
      'Denetimi bir kez geçin, ardından bu sayfa kendiliğinden yüklenir.';

  @override
  String get site_check_open => 'Denetimi aç';

  @override
  String site_check_waiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count başlık bunu bekliyor',
      one: '1 başlık bunu bekliyor',
    );
    return '$_temp0';
  }

  @override
  String get source_advice_refused =>
      'Web görünümünde açın: doğrulama veya oturum isteyebilir.';

  @override
  String get source_advice_busy => 'Birkaç dakika bekleyip yeniden deneyin.';

  @override
  String get source_advice_page_missing =>
      'Kaynağın ayarlarındaki adresi kontrol edin veya uzantıyı güncelleyin.';

  @override
  String get source_advice_site_not_found =>
      'Bağlantınızı ve kaynağın ayarlarındaki adresi kontrol edin.';

  @override
  String get source_advice_no_connection =>
      'Bağlantınızı kontrol edip yeniden deneyin.';

  @override
  String get source_advice_site_down => 'Daha sonra yeniden deneyin.';

  @override
  String get source_advice_timed_out =>
      'Yeniden deneyin veya sitenin açık olup olmadığını görmek için web görünümünde açın.';

  @override
  String get source_advice_extension => 'Uzantının güncellemesine bakın.';

  @override
  String source_scrambles_pages(String name) {
    return '$name sayfa görsellerini karıştırıyor ve bu uygulamanın çalıştırmadığı bir adım gerektiriyor';
  }

  @override
  String source_pages_not_pictures(String name, String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'image': 'görüntü verisi',
      'zip': 'ZIP girdisi',
      'other': 'metin',
    });
    return '$name bu uygulamanın henüz gösteremediği sayfalar döndürüyor ($_temp0)';
  }

  @override
  String extension_server_answered(int status) {
    return 'Uzantı sunucusu HTTP $status yanıtını verdi';
  }

  @override
  String extension_server_silent(int status) {
    return 'Uzantı sunucusu hiçbir şey göndermedi (HTTP $status). Ayarlar > Gözat > Uzantı sunucusu altında çalıştığını denetleyin.';
  }

  @override
  String extension_server_unreadable(int status) {
    return 'Uzantı sunucusunun yanıtı okunamadı (HTTP $status)';
  }

  @override
  String get episode_details => 'Bölüm ayrıntıları';

  @override
  String get web_episode_info => 'Web\'den bölüm adları ve resimleri';

  @override
  String get web_episode_info_info =>
      'Yayın günleri, dolgu işaretleri ve puanlar da. Başlığın adını AniList ve AniZip\'e, Çince adı ise Bangumi\'ye gönderir.';

  @override
  String episode_airs(int number, String day, String time) {
    return '$number. bölüm $day, $time yayınlanacak';
  }

  @override
  String episode_airs_today(int number, String time) {
    return '$number. bölüm bugün $time yayınlanacak';
  }

  @override
  String episode_airs_tomorrow(int number, String time) {
    return '$number. bölüm yarın $time yayınlanacak';
  }

  @override
  String chapter_expected(String day) {
    return 'Yeni bölüm $day civarında bekleniyor';
  }

  @override
  String get chapter_expected_today => 'Yeni bölüm bugün bekleniyor';

  @override
  String get chapter_expected_tomorrow => 'Yeni bölüm yarın bekleniyor';

  @override
  String next_release(String day) {
    return 'Sonraki yayın: $day';
  }

  @override
  String get next_release_today => 'Sonraki yayın: bugün';

  @override
  String get next_release_tomorrow => 'Sonraki yayın: yarın';

  @override
  String episode_expected(String day) {
    return 'Yeni bölümün $day civarında gelmesi bekleniyor';
  }

  @override
  String get episode_expected_today => 'Yeni bölüm bugün bekleniyor';

  @override
  String get episode_expected_tomorrow => 'Yeni bölüm yarın bekleniyor';

  @override
  String get blur_unwatched_pictures =>
      'İzlenmemiş bölümlerin resimlerini bulanıklaştır';

  @override
  String get blur_unwatched_pictures_info => 'Sıradaki net kalır';

  @override
  String get stall_title => 'Yükleme uzun sürüyor';

  @override
  String get no_internet => 'İnternet yok';

  @override
  String get lock_stream_ended => 'Yayın kesildi';

  @override
  String get lock_file_gone => 'Dosya artık yok';

  @override
  String get lock_sound_taken => 'Sesi başka bir uygulama aldı';

  @override
  String try_server(String server) {
    return '$server sunucusunu dene';
  }

  @override
  String get keep_waiting => 'Beklemeyi sürdür';

  @override
  String get load_again => 'Yeniden yükle';

  @override
  String get reader_translate_page => 'Sayfayı çevir';

  @override
  String get reader_show_original => 'Özgün metni göster';

  @override
  String get reader_translating => 'Çevriliyor…';

  @override
  String get reader_reading_page => 'Sayfa okunuyor';

  @override
  String reader_words_unread(String name) {
    return '$name sayfayı okuyamadı.';
  }

  @override
  String get reader_load_page_again => 'Bu sayfayı yeniden yükle';

  @override
  String get reader_load_again_failed => 'Bu sayfa yeniden yüklenemedi.';

  @override
  String get reader_go_to_page => 'Sayfaya git';

  @override
  String get torrent_waiting => 'Torrent bekleniyor';

  @override
  String torrent_peers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n eş',
      one: '1 eş',
      zero: 'Henüz eş yok',
    );
    return '$_temp0';
  }

  @override
  String torrent_downloaded(int percent) {
    return '%$percent indirildi';
  }

  @override
  String get torrent_no_peers => 'Bu torrent için hiçbir eş yanıt vermedi';

  @override
  String get scrub_pictures => 'Sararken kare önizlemesi';

  @override
  String get scrub_pictures_info =>
      'Zaman çizgisinde sürüklediğiniz kareyi gösterir; yayından biraz daha fazla veri yükler';

  @override
  String get skip_stream_ads => 'Yayınlardaki reklamları atla';

  @override
  String get skip_stream_ads_info =>
      'Videoya eklenen reklamları oynatırken ve indirirken çıkarır';

  @override
  String subtitle_key_refused(String source) {
    return '$source: anahtar reddedildi';
  }

  @override
  String subtitle_limit_reached(String source) {
    return '$source: sınıra ulaşıldı';
  }

  @override
  String subtitle_no_answer(String source) {
    return '$source: yanıt yok';
  }

  @override
  String subtitle_unreachable(String source) {
    return '$source: ulaşılamıyor';
  }

  @override
  String subtitle_refused(String source) {
    return '$source: reddedildi';
  }

  @override
  String get subtitle_broken => 'Açılamadı';

  @override
  String get subtitle_fragment => 'Yalnızca birkaç satır';

  @override
  String get subtitle_other_language => 'Başka bir dilde';

  @override
  String subtitle_loaded(String source) {
    return 'Altyazı yüklendi: $source';
  }

  @override
  String get cast => 'TV\'ye yayınla';

  @override
  String get cast_searching => 'TV\'ler aranıyor…';

  @override
  String get cast_none_found =>
      'Chromecast veya Google TV bulunamadı. TV aynı Wi-Fi ağında olmalı.';

  @override
  String get cast_local_network =>
      'Tabiyomi için Ayarlar\'da Yerel Ağ\'ın da açık olması gerekiyor.';

  @override
  String get cast_airplay => 'AirPlay';

  @override
  String get cast_airplay_hint => 'Bir Apple TV veya AirPlay TV seçin';

  @override
  String cast_airplay_play(String device) {
    return 'Videoyu $device cihazında oynat';
  }

  @override
  String cast_connecting(String device) {
    return '$device cihazına bağlanılıyor…';
  }

  @override
  String cast_reconnecting(String device) {
    return '$device cihazına yeniden bağlanılıyor…';
  }

  @override
  String cast_loading(String device) {
    return '$device cihazında yükleniyor…';
  }

  @override
  String cast_playing_on(String device) {
    return '$device cihazında oynatılıyor';
  }

  @override
  String get cast_stop => 'Yayını durdur';

  @override
  String get cast_volume => 'TV sesi';

  @override
  String get cast_torrent => 'Torrentler TV\'de oynatılamaz.';

  @override
  String get cast_separate_audio =>
      'Bu ses ayrı bir dosya ve TV onu birlikte oynatamaz. Yayınlamak için videonun kendi sesini seçin.';

  @override
  String cast_format(String device, String format) {
    return '$device, $format video oynatamıyor.';
  }

  @override
  String cast_format_sound(String device, String format) {
    return '$device, $format ses oynatamıyor.';
  }

  @override
  String cast_unreachable(String device) {
    return '$device cihazına bağlanılamadı';
  }

  @override
  String cast_unplayable(String device) {
    return '$device bu videoyu oynatamadı';
  }

  @override
  String cast_lost(String device) {
    return '$device bağlantısı koptu. Hâlâ oynatıyor olabilir.';
  }

  @override
  String cast_ended(String device) {
    return '$device cihazına yayın bitti';
  }

  @override
  String cast_sound_only(String device) {
    return '$device yalnızca ses çalar';
  }

  @override
  String get cast_no_network => 'Yayınlamak için bir Wi-Fi ağına bağlanın';

  @override
  String get backup_copy_to_sync =>
      'Otomatik yedekleri senkronizasyon bilgisayarına kopyala';

  @override
  String get backup_copy_never => 'Henüz yedek kopyalanmadı';

  @override
  String backup_copy_last(String when, String size) {
    return 'Son kopya: $when · $size';
  }

  @override
  String backup_copy_too_large(String size) {
    return 'Son yedek senkronizasyon bilgisayarı için fazla büyüktü (sınır $size)';
  }

  @override
  String get backup_copy_update_host =>
      'Yedekleri orada tutmak için senkronizasyon bilgisayarını güncelleyin';

  @override
  String get backup_copy_needs_auto => 'Otomatik yedekleme kapalı';

  @override
  String get settings_needs_sync_computer =>
      'Bir senkronizasyon bilgisayarıyla eşleşince görünür';

  @override
  String get settings_needs_paired => 'Bu cihaz eşleşince görünür';

  @override
  String get sync_backups_title => 'Senkronizasyon bilgisayarınızda';

  @override
  String get sync_backups_loading => 'Yedekler aranıyor…';

  @override
  String get sync_backups_none => 'Orada henüz yedek yok';

  @override
  String get sync_backups_unreachable =>
      'Senkronizasyon bilgisayarına ulaşılamadı';

  @override
  String sync_backups_this_device(String name) {
    return '$name (bu cihaz)';
  }

  @override
  String get sync_backups_downloading => 'Yedek indiriliyor';

  @override
  String sync_backups_download_progress(String done, String total) {
    return '$done / $total';
  }

  @override
  String sync_backups_download_failed(String error) {
    return 'Yedek indirilemedi: $error';
  }

  @override
  String get sync_backups_gone =>
      'O yedek artık senkronizasyon bilgisayarında yok';

  @override
  String get device_sync_backups_section => 'Burada tutulan yedekler';

  @override
  String get device_sync_backups_info =>
      'Eşleşmiş cihazlar en yeni otomatik yedeklerini buraya kopyalar. Her cihazın son beşi saklanır.';

  @override
  String get device_sync_backup_delete_title => 'Bu yedek silinsin mi?';

  @override
  String device_sync_backup_delete_message(
    String name,
    String when,
    String device,
  ) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'bilgisayar',
      'other': 'cihaz',
    });
    return '$name yedeğinin kopyası ($when) bu $_temp0 üzerinden kaldırılır.';
  }

  @override
  String get notify_new_chapters => 'Yeni bölümleri bildir';

  @override
  String notify_new_chapters_subtitle(String system) {
    return '$system izin verdiğinde günde birkaç kez denetler ve yeni bölümler için sessiz bir bildirim gönderir.';
  }

  @override
  String notify_new_chapters_refused(String system) {
    return 'Tabiyomi için bildirimler kapalı. $system Ayarlar\'ında Tabiyomi altından izin verin.';
  }

  @override
  String get notify_new_chapters_no_refresh =>
      'Arka Planda Uygulama Yenileme iOS Ayarlar\'ında kapalı, bu yüzden uygulama kapalıyken bir şey aranmaz.';

  @override
  String get notify_new_chapters_restricted =>
      'Android, Tabiyomi\'nin pil kullanımını kısıtlıyor, bu yüzden uygulama kapalıyken bir şey aranmaz.';

  @override
  String get open_settings => 'Ayarlar\'ı aç';

  @override
  String get turn_on => 'Aç';

  @override
  String get not_now => 'Şimdi değil';

  @override
  String get new_chapters_title => 'Yeni bölümler';

  @override
  String get new_episodes_title => 'Yeni bölümler';

  @override
  String get new_chapters_and_episodes_title => 'Yeni bölümler';

  @override
  String new_in_n_titles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count içerikte',
      one: '1 içerikte',
    );
    return '$_temp0';
  }

  @override
  String get mute_title_notifications => 'Bu içeriğin bildirimlerini kapat';

  @override
  String get unmute_title_notifications => 'Bu içeriğin bildirimlerini aç';

  @override
  String tv_hidden_categories(String all) {
    return 'Tüm içerikler gizli kategorilerde.\nBirini göstermek için “$all” üzerinde OK\'u basılı tutun.';
  }

  @override
  String get tv_no_match => 'Eşleşen anime yok';

  @override
  String tv_no_match_in(String category) {
    return '“$category” kategorisinde eşleşen anime yok';
  }

  @override
  String get tv_filters_match_none =>
      'Geçerli filtrelerle eşleşen anime yok.\nFiltreleri aramanın yanındaki düğmeden değiştirin.';

  @override
  String get recently_added => 'Son eklenenler';

  @override
  String get tv_category_empty =>
      'Bu kategoride henüz anime yok.\nBir içeriğin ayrıntı sayfasından buraya içerik ekleyin.';

  @override
  String tv_resume_at(String time) {
    return '$time noktasından';
  }

  @override
  String tv_new_count(int count) {
    return '$count yeni';
  }

  @override
  String get decoder_auto_hardware => 'Otomatik (donanım)';

  @override
  String get decoder_software => 'Yazılım (donanımsız)';

  @override
  String source_has_episode(String number) {
    return '$number. bölüm var';
  }

  @override
  String get source_not_there => 'Orada yok';

  @override
  String get source_no_answer => 'Yanıt vermedi';

  @override
  String get source_playing_now => 'Şu an oynuyor';

  @override
  String back_to_source(String source) {
    return '$source kaynağına dön';
  }

  @override
  String get no_other_source_installed => 'Başka kaynak yüklü değil';

  @override
  String get auto_server => 'Sunucuyu kendisi değiştirsin';

  @override
  String get auto_server_info =>
      'Hata olunca ya da 20 saniye görüntü gelmeyince';

  @override
  String player_trying_server(String server) {
    return '$server deneniyor';
  }

  @override
  String get stream_stats => 'Yayın bilgileri';

  @override
  String get stream_stats_info =>
      'Videonun üstünde boyut, kodek, hız ve düşen kareler';

  @override
  String stats_ahead(int seconds) {
    return '$seconds sn ileride';
  }

  @override
  String stats_dropped(int count) {
    return '$count kare düştü';
  }

  @override
  String get mobile_data_quality => 'Mobil veride en yüksek kalite';

  @override
  String get mobile_data_as_given => 'Kaynağın verdiği gibi';

  @override
  String get frame_back => 'Önceki kare';

  @override
  String get frame_forward => 'Sonraki kare';

  @override
  String get skip_mark_start => 'Burada başlar';

  @override
  String get skip_mark_end => 'Burada biter';

  @override
  String skip_mark_at(String time) {
    return 'Görüntü $time';
  }

  @override
  String get skip_left_after => 'Kapanıştan sonra kalan video';

  @override
  String get frame => 'Kare';

  @override
  String get unread_only => 'Yalnızca okunmayanlar';

  @override
  String updates_removed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Güncellemeler\'den $count öge kaldırıldı',
      one: 'Güncellemeler\'den kaldırıldı',
    );
    return '$_temp0';
  }

  @override
  String get not_checked_yet => 'Henüz denetlenmedi';

  @override
  String get checked_just_now => 'Az önce denetlendi';

  @override
  String checked_when(String when) {
    return 'Denetlendi: $when';
  }

  @override
  String get checked_yesterday => 'Dün denetlendi';

  @override
  String n_failed(int count) {
    return '$count başarısız';
  }

  @override
  String get check_now => 'Şimdi denetle';

  @override
  String new_chapters_offer_line(String kind) {
    return 'Yeni bölümleri bildir';
  }

  @override
  String get install_the_source => 'Kaynağı kur';

  @override
  String get change_source => 'Kaynağı değiştir';

  @override
  String get source_not_installed => 'Kaynak kurulu değil';

  @override
  String get show_original => 'Aslını göster';

  @override
  String shown_of_all(int shown, int count) {
    return '$shown/$count';
  }

  @override
  String get description_not_loaded => 'Açıklama yüklenemedi';

  @override
  String retry_n_sources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kaynağı yeniden dene',
      one: '1 kaynağı yeniden dene',
    );
    return '$_temp0';
  }

  @override
  String source_not_installed_named(String source) {
    return '$source kurulu değil';
  }

  @override
  String get no_downloads_hint =>
      'Çevrimdışı okumak veya izlemek için indirdikleriniz burada görünür.';

  @override
  String get delete_watched_downloads => 'İzlenenleri sil';

  @override
  String get delete_read_only_downloads => 'Okunanları sil';

  @override
  String done_of_total(String done, String total) {
    return '$done / $total';
  }

  @override
  String per_second(String size) {
    return '$size/sn';
  }

  @override
  String get not_set_up => 'Ayarlanmadı';

  @override
  String get not_synced_yet => 'Henüz eşitlenmedi';

  @override
  String synced_with(String time, String host) {
    return '$time, $host ile';
  }

  @override
  String n_left(int count) {
    return '$count kaldı';
  }

  @override
  String n_today(int count) {
    return 'Bugün $count';
  }

  @override
  String get titles_tile => 'İçerikler';

  @override
  String get remove_from_continue => 'Devam Et\'ten kaldır';

  @override
  String get removed_from_continue => 'Devam Et\'ten kaldırıldı';

  @override
  String get title_page => 'İçerik sayfası';

  @override
  String remove_n_titles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count içeriği kaldır',
      one: '$count içeriği kaldır',
    );
    return '$_temp0';
  }

  @override
  String search_all_kind_sources(String kind) {
    return 'Tüm $kind kaynaklarında ara';
  }

  @override
  String get search_extensions => 'Uzantı ara';

  @override
  String get reset_filters => 'Filtreleri sıfırla';

  @override
  String pages_left_short(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sayfa kaldı',
      one: '1 sayfa kaldı',
    );
    return '$_temp0';
  }

  @override
  String get book_bilingual => 'İki dilli';

  @override
  String get speech_rules_none => 'Henüz kural yok';

  @override
  String get not_on_this_device => 'Bu cihazda yok';

  @override
  String folder_not_set_up_advice(String folder) {
    return '“$folder” klasörü burada ayarlı değil. Bulunduğu klasörü ekleyin, açılacaktır.';
  }

  @override
  String get cannot_open_title => 'Açılamıyor';

  @override
  String get book_cannot_open_title => 'Bu kitap açılamıyor';

  @override
  String get book_tab_look => 'Görünüm';

  @override
  String get book_tab_words => 'Sözcükler';

  @override
  String get book_by_day => 'Gündüz';

  @override
  String get book_at_night => 'Gece';

  @override
  String get book_all_books => 'Tüm kitaplar';

  @override
  String get book_this_book => 'Bu kitap';

  @override
  String get book_own_look => 'Bu kitabın kendi görünümü var';

  @override
  String get book_use_all_books => 'Tüm kitapların görünümünü kullan';

  @override
  String get book_font_add => 'Yazı tipi ekle';

  @override
  String get book_font_not_one => 'Bu dosya bir yazı tipi değil';

  @override
  String get book_font_remove_msg =>
      'Bu yazı tipi uygulamadan kaldırılsın mı? Kaynak dosya kalır.';

  @override
  String get book_is_finished => 'Bitti';

  @override
  String get books_finished => 'Bitirilen kitaplar';

  @override
  String get book_mark_finished => 'Bitti olarak işaretle';

  @override
  String get book_mark_not_finished => 'Bitmedi olarak işaretle';

  @override
  String get book_marked_finished => 'Bitti olarak işaretlendi';

  @override
  String get book_marked_not_finished => 'Bitmedi olarak işaretlendi';

  @override
  String get book_search_again => 'Yeniden ara';

  @override
  String book_search_not_downloaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bölüm indirilmemiş',
      one: '1 bölüm indirilmemiş',
    );
    return '$_temp0';
  }

  @override
  String book_chapters_not_loaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bölüm yüklenmedi',
    );
    return '$_temp0';
  }

  @override
  String get books_too => 'Kitaplar da';

  @override
  String get books_wifi_only => 'Kitaplar yalnızca Wi-Fi ile';

  @override
  String get books_too_summary =>
      'Yerel kitaplarının dosyaları (EPUB ve metin)';

  @override
  String books_in_storage(int count, String size) {
    return '$count dosya · $size; diğer cihazlar açılınca indirir';
  }

  @override
  String get books_title => 'Depolamandaki kitaplar';

  @override
  String get books_none => 'Depolamanda kitap yok';

  @override
  String books_fetch_all(int count) {
    return 'Tümünü indir ($count)';
  }

  @override
  String get books_fetch => 'İndir';

  @override
  String books_fetching(int done, int total) {
    return '$total dosyadan $done indiriliyor';
  }

  @override
  String get books_remove => 'Depolamadan kaldır';

  @override
  String get books_remove_message =>
      'Depolamandan kaldırılır. Cihazlarındaki dosyalar kalır.';

  @override
  String get books_keep_title => 'Depolamanda da var';

  @override
  String books_keep_message(String name) {
    return '“$name” depolamanda kalıyor. Oradan da kaldırılsın mı?';
  }

  @override
  String get books_keep => 'Orada kalsın';

  @override
  String get books_not_in_library => 'Kütüphanende değil';

  @override
  String get book_in_storage_badge => 'Depolamanda';

  @override
  String get book_in_storage =>
      'Bu cihazda değil. Açınca depolamandan indirilir.';

  @override
  String get drive_summary => 'Google ile oturum aç';

  @override
  String get drive_sign_in_again => 'Yeniden oturum aç';

  @override
  String get drive_signed_out =>
      'Google bu oturumu artık kabul etmiyor. Yeniden oturum aç.';

  @override
  String get drive_busy =>
      'Google yavaşlamanı istiyor. Biraz sonra yeniden dene.';

  @override
  String get drive_not_signed_in => 'Oturum açma tamamlanmadı';

  @override
  String get drive_waiting => 'Tarayıcıda oturum açmayı bitirip geri dön.';

  @override
  String get drive_done_page => 'Oturum açıldı. Bu sayfayı kapatabilirsin.';

  @override
  String place_on_device(String place, String device) {
    return '$device cihazında $place';
  }

  @override
  String place_on_other(String place) {
    return 'Diğer cihazında $place';
  }

  @override
  String get place_go => 'Oraya git';

  @override
  String place_back(String place) {
    return '$place konumuna dön';
  }

  @override
  String books_count(int count, String size) {
    return '$count dosya · $size';
  }

  @override
  String get book_dictionary_ja => 'Japonca sözlüğü';

  @override
  String get dictionary_other_languages => 'Diğerleri';

  @override
  String dictionary_own_about(String size) {
    return 'Sizin · çevrimdışı · $size';
  }

  @override
  String dictionary_own_ranks(String size) {
    return 'Sizin · kelime sıklığı · $size';
  }

  @override
  String get dictionary_add => 'Sözlük ekle';

  @override
  String get dictionary_add_about => 'Bir Yomitan dosyası (.zip)';

  @override
  String dictionary_adding(int percent) {
    return 'Ekleniyor… %$percent';
  }

  @override
  String dictionary_added(String name) {
    return '$name eklendi';
  }

  @override
  String dictionary_removed(String name) {
    return '$name kaldırıldı';
  }

  @override
  String get dictionary_not_zip => 'Bu bir .zip dosyası değil.';

  @override
  String get dictionary_no_index => 'Yomitan sözlüğü değil: index.json yok.';

  @override
  String get dictionary_format => 'Bu Yomitan biçimi desteklenmiyor.';

  @override
  String get dictionary_empty => 'Bu sözlükte kelime veya sıklık yok.';

  @override
  String get dictionary_broken => 'Dosya bozuk.';

  @override
  String get dictionary_not_added => 'Sözlük eklenemedi.';

  @override
  String get dictionary_anki_deck => 'Anki destesi';

  @override
  String get dictionary_ranks => 'Bir kelimenin ne kadar yaygın olduğu';

  @override
  String lookup_top_words(String count) {
    return 'İlk $count';
  }

  @override
  String get dictionary_look_up => 'Bir kelime arayın';

  @override
  String get dictionary_recent => 'Son aranan kelimeler';

  @override
  String get dictionary_recent_none => 'Aradığınız kelimeler burada görünür';

  @override
  String get dictionary_cleared => 'Liste temizlendi';

  @override
  String get download_limits => 'Sınırlar';

  @override
  String get download_room => 'İndirmeler için yer';

  @override
  String get download_room_desc =>
      'Önden ve kendiliğinden indirme burada durur';

  @override
  String get download_hours_only => 'Yalnızca belirli saatlerde';

  @override
  String get download_hours_only_desc =>
      'Kendiliğinden sıraya giren bu saatleri bekler; sizin başlattığınız hemen iner';

  @override
  String get download_hours_from => 'Başlangıç';

  @override
  String get download_hours_to => 'Bitiş';

  @override
  String get waiting_for_room => 'Yer bekliyor';

  @override
  String waiting_until(String time) {
    return '$time saatini bekliyor';
  }

  @override
  String get download_room_full => 'İndirmeler sınırda';

  @override
  String download_room_full_ask(String size) {
    return '$size veya daha fazla yer tutuyor. Yine de indirilsin mi?';
  }

  @override
  String download_room_reached(String size, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count indirme',
      one: '1 indirme',
    );
    return 'İndirmeler $size boyutuna ulaştı. $_temp0 yer bekliyor.';
  }

  @override
  String download_hours_waiting(String from, String to, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count indirme',
      one: '1 indirme',
    );
    return 'Kendiliğinden sıraya giren $from ile $to arasında başlar. $_temp0 bekliyor.';
  }

  @override
  String get download_room_raise => 'Sınırı yükselt';

  @override
  String get download_now => 'Şimdi indir';

  @override
  String get tracker_volumes => 'Ciltler';

  @override
  String get bangumi_token => 'Erişim belirteci';

  @override
  String get bangumi_token_how =>
      'Bangumi sayfasında bir erişim belirteci oluşturun, kopyalayıp buraya yapıştırın. En fazla bir yıl geçerlidir.';

  @override
  String get bangumi_token_open => 'Bangumi belirteç sayfasını aç';

  @override
  String get bangumi_token_refused => 'Bangumi bu belirteci kabul etmedi';

  @override
  String bangumi_token_runs_out(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Bangumi belirtecinizin süresi $days gün sonra doluyor',
      one: 'Bangumi belirtecinizin süresi 1 gün sonra doluyor',
      zero: 'Bangumi belirtecinizin süresi bugün doluyor',
    );
    return '$_temp0';
  }

  @override
  String get bangumi_new_token => 'Yeni belirteç';

  @override
  String tracker_dropped_at(int number) {
    return '$number numarada bırakıldı';
  }

  @override
  String tracker_counted_episode(int number) {
    return '$number. bölüm sayıldı';
  }

  @override
  String tracker_counted_chapter(int number) {
    return '$number. kısım sayıldı';
  }

  @override
  String get tracker_nothing_to_count => 'Sonuna kadar sayılmış';

  @override
  String get danmaku_find => 'Danmaku bul';

  @override
  String get danmaku_other_sites => 'Diğer siteler';

  @override
  String danmaku_comments_count(String count) {
    return '$count yorum';
  }

  @override
  String get danmaku_from_source => 'Kaynaktan';

  @override
  String get danmaku_from_other_sites => 'Diğer sitelerden danmaku';

  @override
  String get danmaku_searching => 'Aranıyor';

  @override
  String get danmaku_not_there => 'Orada yok';

  @override
  String get danmaku_choose => 'Seç';

  @override
  String get danmaku_use_it => 'Bunu kullan';

  @override
  String danmaku_no_answer(String site) {
    return '$site yanıt vermedi';
  }

  @override
  String danmaku_unsure_length(String theirs, String ours) {
    return 'Süresi $theirs, bu video $ours';
  }

  @override
  String get danmaku_unsure_season => 'Emin değil: başka bir sezon olabilir';

  @override
  String danmaku_unsure_name(String name) {
    return 'Emin değil: $name adıyla bulundu';
  }

  @override
  String danmaku_lacks_episode(String show) {
    return '$show var, ama bu bölüm yok';
  }

  @override
  String danmaku_video_length(String length) {
    return 'Bu videonun süresi $length';
  }

  @override
  String get danmaku_choose_show => 'diziyi seçin';

  @override
  String get danmaku_choose_episode => 'bölümü seçin';

  @override
  String get danmaku_choice_stays =>
      'Seçiminiz bu dizi için kalır, sonraki bölümler kendiliğinden gelir.';

  @override
  String get danmaku_search_again => 'Yeniden kendisi arasın';

  @override
  String next_in(int seconds) {
    return '$seconds sn sonra sıradaki';
  }
}
