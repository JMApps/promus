import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:hive_ce/hive.dart';
import 'package:home_widget/home_widget.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/main/state/main_settings_state.dart';
import '../../features/prayer/state/prayer_state.dart';
import '../constants/app_strings.dart';
import 'notification_planner.dart';

/// Готовит данные для виджетов на экране «Домой» и передаёт их в App Group.
///
/// Виджет сам ничего не считает: приложение кладёт список событий на
/// [horizonDays] дней вперёд (время уже с методом расчёта, поправками,
/// правилом для высоких широт и полярным запасным расчётом), а виджет
/// показывает первое событие позже текущего момента.
class HomeWidgetSync with WidgetsBindingObserver {
  HomeWidgetSync({
    required this._prayerState,
    required this._settingsState,
    this.horizonDays = 30,
    this.debounce = const Duration(milliseconds: 500),
  });

  static const String appGroupId = 'group.taqweem.apps.promus';
  static const String dataKey = 'widget_events';

  /// kind виджетов в Swift — должны совпадать с `let kind` в расширении.
  static const String prayersWidgetKind = 'PrayersWidget';
  static const String sunnahWidgetKind = 'SunnahWidget';

  static const String prayersAndroidName = 'PrayerWidgetProvider';
  static const String sunnahAndroidName = 'SunnahWidgetProvider';

  /// Формат данных. Меняйте вместе с декодером в Swift.
  static const int _formatVersion = 1;

  final PrayerState _prayerState;
  final MainSettingsState _settingsState;

  /// На сколько дней вперёд класть события. Если приложение не открывали
  /// дольше, виджет покажет «Откройте приложение».
  final int horizonDays;
  final Duration debounce;

  final List<StreamSubscription<BoxEvent>> _subscriptions = [];
  final List<Listenable> _listenables = [];
  Timer? _debounceTimer;
  String? _lastPayload;
  bool _started = false;

  /// [watchBoxes] — боксы настроек расчёта (метод, город, поправки, формат времени).
  /// [listenables] — то, что меняется без записи в бокс: смена дня, тема.
  Future<void> start({
    required List<Box> watchBoxes,
    required List<Listenable> listenables,
  }) async {
    // Пока только iOS: на Android нет провайдера виджета, и updateWidget упадёт.
    if (!(Platform.isIOS || Platform.isAndroid) || _started) return;
    _started = true;

    if (Platform.isIOS) await HomeWidget.setAppGroupId(appGroupId);

    await HomeWidget.setAppGroupId(appGroupId);
    // Не перезагружаем виджеты на каждый запуск, если данные не изменились.
    _lastPayload = await HomeWidget.getWidgetData<String>(dataKey);

    for (final box in watchBoxes) {
      _subscriptions.add(box.watch().listen((_) => _schedule()));
    }
    for (final l in listenables) {
      l.addListener(_schedule);
      _listenables.add(l);
    }
    WidgetsBinding.instance.addObserver(this);

    _schedule();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == .resumed) _schedule();
  }

  void _schedule() {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(debounce, () => unawaited(_sync()));
  }

  Future<void> _sync() async {
    try {
      final payload = _buildPayload();
      if (payload == _lastPayload) return;
      _lastPayload = payload;

      await HomeWidget.saveWidgetData<String>(dataKey, payload);
      await HomeWidget.updateWidget(iOSName: prayersWidgetKind, androidName: prayersAndroidName);
      await HomeWidget.updateWidget(iOSName: sunnahWidgetKind, androidName: sunnahAndroidName);
      debugPrint('[HomeWidgetSync] updated, ${payload.length} bytes');
    } catch (e, st) {
      debugPrint('[HomeWidgetSync] failed: $e\n$st');
    }
  }

  /// Окно начинается со вчерашнего дня: последняя треть вчерашней ночи
  /// наступает уже сегодня после полуночи. Окно привязано к дате, а не к
  /// текущей минуте, поэтому данные меняются только при смене дня или настроек.
  String _buildPayload() {
    final now = DateTime.now();
    final first = DateTime(now.year, now.month, now.day - 1);
    final duhaAfterSunrise = const NotificationPlanner().duhaAfterSunrise;

    final prayers = <Map<String, Object>>[];
    final sunnah = <Map<String, Object>>[];

    Map<String, Object> event(String key, String name, DateTime at) => {
      // Ключ события — по нему виджет выбирает иконку.
      'k': key,
      'n': name,
      't': at.millisecondsSinceEpoch ~/ 1000,
      // Время строкой — в формате пользователя (12/24 ч), как в приложении.
      's': _prayerState.formatTime(at.toLocal()),
    };

    for (var d = 0; d <= horizonDays + 1; d++) {
      final day = _prayerState.dayFor(DateTime(first.year, first.month, first.day + d));
      final t = day.times;
      final s = day.sunnah;

      prayers
        ..add(event('fajr', AppStrings.prayerFajr, t.fajr))
        ..add(event('dhuhr', AppStrings.prayerDhuhr, t.dhuhr))
        ..add(event('asr', AppStrings.prayerAsr, t.asr))
        ..add(event('maghrib', AppStrings.prayerMaghrib, t.maghrib))
        ..add(event('isha', AppStrings.prayerIsha, t.isha));

      sunnah
        ..add(event('sunrise', AppStrings.sunrise, t.sunrise))
        ..add(event('duha', AppStrings.prayerDuha, t.sunrise.add(duhaAfterSunrise)))
        ..add(event('midnight', AppStrings.midnight, s.middleOfTheNight))
        ..add(event('lastThird', AppStrings.lastThirdNight, s.lastThirdOfTheNight));
    }

    // Один список по времени: «после 'Иши — Фаджр сегодня или завтра»
    // и 'Иша после полуночи на севере решаются сами собой.
    int byTime(Map<String, Object> a, Map<String, Object> b) => (a['t']! as int).compareTo(b['t']! as int);
    prayers.sort(byTime);
    sunnah.sort(byTime);

    return jsonEncode({
      'v': _formatVersion,
      'theme': {
        'mode': _settingsState.themeMode.name,
        'light': _palette(.light),
        'dark': _palette(.dark),
      },
      'prayers': prayers,
      'sunnah': sunnah,
    });
  }

  /// Те же цвета, что у приложения: ColorScheme.fromSeed от выбранного цвета.
  Map<String, String> _palette(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: _settingsState.themeColor,
      brightness: brightness,
    );
    String hex(Color c) => '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
    return {
      'bg': hex(scheme.surfaceContainerLow),
      'fg': hex(scheme.onSurface),
      'accent': hex(scheme.primary),
      'muted': hex(scheme.onSurfaceVariant),
      // Оставшееся время: красный из схемы темы. Он подобран по тону под
      // светлую и тёмную тему, поэтому хорошо читается на фоне виджета.
      'timer': hex(scheme.error),
    };
  }

  void dispose() {
    _debounceTimer?.cancel();
    for (final s in _subscriptions) {
      unawaited(s.cancel());
    }
    for (final l in _listenables) {
      l.removeListener(_schedule);
    }
    WidgetsBinding.instance.removeObserver(this);
  }
}
