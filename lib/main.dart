import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:hive_ce/hive.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_constant_keys.dart';
import 'core/constants/notification_keys.dart';
import 'core/database/fortress_database_helper.dart';
import 'core/database/mushaf_database_helper.dart';
import 'core/database/tafseer_database_helper.dart';
import 'core/services/home_widget_sync.dart';
import 'core/services/local_notification_service.dart';
import 'core/services/notification_scheduler.dart';
import 'features/counter/state/main_counter_state.dart';
import 'features/fortress/data/repositories/fortress_chapter_repository_impl.dart';
import 'features/fortress/data/repositories/fortress_footnote_repository_impl.dart';
import 'features/fortress/presentation/states/favorite_fortress_chapters_state.dart';
import 'features/fortress/presentation/states/fortress_chapters_state.dart';
import 'features/fortress/presentation/states/fortress_footnote_state.dart';
import 'features/main/pages/root_page.dart';
import 'features/main/state/main_settings_state.dart';
import 'features/main/state/main_state.dart';
import 'features/main/state/notification_settings_state.dart';
import 'features/prayer/presentation/widgets/adhan_prayer_times_source.dart';
import 'features/prayer/state/prayer_state.dart';
import 'features/prayer/state/time_state.dart';
import 'features/quran/ayahs/states/ayah_by_ayah_state.dart';
import 'features/quran/data/repositories/ayah_by_ayah_repository_impl.dart';
import 'features/quran/data/repositories/mushaf_page_repository_impl.dart';
import 'features/quran/data/repositories/page_meta_repository_impl.dart';
import 'features/quran/data/repositories/surah_name_repository_impl.dart';
import 'features/quran/reader/states/mushaf_highlight_state.dart';
import 'features/quran/reader/states/mushaf_settings_state.dart';
import 'features/quran/reader/states/reader_app_bar_state.dart';
import 'features/quran/states/favorite_mushaf_pages_state.dart';
import 'features/quran/states/mushaf_page_meta_state.dart';
import 'features/quran/states/mushaf_page_number_state.dart';
import 'features/quran/states/mushaf_page_state.dart';
import 'features/quran/surah/states/surah_bookmark_state.dart';
import 'features/quran/surah/states/surah_name_state.dart';
import 'features/quran/tafseer/data/repositories/tafseer_repository_impl.dart';
import 'features/quran/tafseer/presentation/state/tafseer_state.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  void registerFontLicenses() {
    LicenseRegistry.addLicense(() async* {
      yield LicenseEntryWithLineBreaks(
        ['PT Sans'],
        await rootBundle.loadString('assets/licenses/pt_sans_ofl.txt'),
      );
      yield LicenseEntryWithLineBreaks(
        ['Noto Naskh Arabic'],
        await rootBundle.loadString('assets/licenses/noto_naskh_ofl.txt'),
      );
      yield LicenseEntryWithLineBreaks(
        ['KFGQPC HAFS Uthmanic Script'],
        await rootBundle.loadString('assets/licenses/kfgqpc_hafs.txt'),
      );
      yield LicenseEntryWithLineBreaks(
        ['Surah name v4', 'Juz name', 'QCF Bismillah'],
        await rootBundle.loadString('assets/licenses/qul_fonts.txt'),
      );
    });
  }

  registerFontLicenses();

  final dir = await getApplicationDocumentsDirectory();
  Hive.init(dir.path);

  await Future.wait([
    Hive.openBox(NotificationKeys.keyMainNotificationsBox),
    Hive.openBox(AppConstantKeys.keyMainAppSettingsBox),
    Hive.openBox(AppConstantKeys.keySettingsPrayerTimeBox),
    Hive.openBox(AppConstantKeys.keyBookmarksSurahsBox),
    Hive.openBox(AppConstantKeys.keyFavoriteMushafPagesBox),
    Hive.openBox(AppConstantKeys.keyFavoriteFortressChaptersBox),
    Hive.openBox(AppConstantKeys.keyMushafSettingsBox),
    Hive.openBox(AppConstantKeys.keyFortressSettingsBox),
    Hive.openBox(AppConstantKeys.keyMainCounterBox),
    Hive.openBox(AppConstantKeys.keyNamesOfSettingsBox),
    Hive.openBox(AppConstantKeys.keySFQSettingsBox),
    Hive.openBox(AppConstantKeys.keyGemsSettingsBox),
    Hive.openBox(AppConstantKeys.keyMushafHighlight),
  ]);

  final mainNotificationsBox = Hive.box(NotificationKeys.keyMainNotificationsBox);
  final mainAppSettingsBox = Hive.box(AppConstantKeys.keyMainAppSettingsBox);
  final settingsPrayerTimeBox = Hive.box(AppConstantKeys.keySettingsPrayerTimeBox);
  final bookmarksSurahsBox = Hive.box(AppConstantKeys.keyBookmarksSurahsBox);
  final favoriteMushafPagesBox = Hive.box(AppConstantKeys.keyFavoriteMushafPagesBox);
  final favoriteFortressChaptersBox = Hive.box(AppConstantKeys.keyFavoriteFortressChaptersBox);
  final appCounterBox = Hive.box(AppConstantKeys.keyMainCounterBox);
  final mushafSettingsBox = Hive.box(AppConstantKeys.keyMushafSettingsBox);
  final mushafHighlightBox = Hive.box(AppConstantKeys.keyMushafHighlight);

  final FortressDatabaseHelper fortressDatabaseHelper = FortressDatabaseHelper.instance;
  final MushafDatabaseHelper mushafDatabaseHelper = MushafDatabaseHelper.instance;
  final TafseerDatabaseHelper tafseerDatabaseHelper = TafseerDatabaseHelper.instance;

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => MainSettingsState(
            mainAppSettingsBox: mainAppSettingsBox,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => MainState(),
        ),
        ChangeNotifierProvider(
          create: (_) => NotificationSettingsState(
            mainNotificationsBox: mainNotificationsBox,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => TimeState(
            settingsPrayerTimeBox: settingsPrayerTimeBox,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => PrayerState(
            settingsPrayerTimeBox: settingsPrayerTimeBox,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => SurahNameState(
            SurahNameRepositoryImpl(mushafDatabaseHelper),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) =>
              MushafPageState(MushafPageRepositoryImpl(mushafDatabaseHelper)),
        ),
        ChangeNotifierProvider(
          create: (_) => SurahBookmarkState(bookmarksSurahsBox),
        ),
        ChangeNotifierProvider(
          create: (_) => FavoriteMushafPagesState(favoriteMushafPagesBox),
        ),
        ChangeNotifierProvider(
          create: (_) => MushafPageNumberState(),
        ),
        ChangeNotifierProvider(
          create: (_) => ReaderAppBarState(),
        ),
        ChangeNotifierProvider(
          create: (_) => MushafPageMetaState(
            MushafPageMetaRepositoryImpl(mushafDatabaseHelper),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => MushafSettingsState(mushafSettingsBox),
        ),
        ChangeNotifierProvider(
          create: (_) => AyahByAyahState(
            AyahByAyahRepositoryImpl(mushafDatabaseHelper),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => TafseerState(
            TafseerRepositoryImpl(tafseerDatabaseHelper),
          ),
        ),
        ChangeNotifierProvider(create: (_) => MushafHighlightState(mushafHighlightBox)),
        ChangeNotifierProvider(
          create: (_) => FortressChapterState(
            FortressChapterRepositoryImpl(fortressDatabaseHelper),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => FortressFootnoteState(
            FortressFootnoteRepositoryImpl(fortressDatabaseHelper),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => FavoriteFortressChaptersState(favoriteFortressChaptersBox),
        ),
        ChangeNotifierProvider(
          create: (_) => MainCounterState(appCounterBox: appCounterBox),
        ),

        Provider<NotificationScheduler>(
          lazy: false,
          create: (context) {
            final prayerState = context.read<PrayerState>();
            final timeState = context.read<TimeState>();

            return NotificationScheduler(
              service: LocalNotificationService(),
              notificationsBox: mainNotificationsBox,
              loadPrayerTimes: () => AdhanPrayerTimesSource(
                prayerState.coordinates,
                prayerState.calculationParameters,
              ),
              // Один источник даты хиджры (со смещением) для экрана и уведомлений.
              loadHijri: () => timeState.hijriDateFor,
            )..start(watchBoxes: [settingsPrayerTimeBox]);
          },
          dispose: (_, s) => s.dispose(),
        ),

        Provider<HomeWidgetSync>(
          lazy: false,
          create: (context) {
            final settingsState = context.read<MainSettingsState>();
            final sync = HomeWidgetSync(
              prayerState: context.read<PrayerState>(),
              settingsState: settingsState,
            );
            unawaited(sync.start(
              watchBoxes: [settingsPrayerTimeBox],
              // Смена дня, смещение хиджры, тема и цвет приложения.
              listenables: [context.read<TimeState>(), settingsState],
            ));
            return sync;
          },
          dispose: (_, s) => s.dispose(),
        ),
      ],
      child: const RootPage(),
    ),
  );
}
