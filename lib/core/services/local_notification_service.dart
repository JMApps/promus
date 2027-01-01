import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../constants/notification_keys.dart';
import 'models.dart';

class LocalNotificationService {
  LocalNotificationService._internal();

  static final LocalNotificationService _instance = LocalNotificationService._internal();

  factory LocalNotificationService() => _instance;

  static const RawResourceAndroidNotificationSound _adhanSound = RawResourceAndroidNotificationSound('adhan');
  static const RawResourceAndroidNotificationSound _iqamahSound = RawResourceAndroidNotificationSound('iqamah');

  static const NotificationDetails _prayerDetails = NotificationDetails(
    android: AndroidNotificationDetails(
      NotificationKeys.prayerChannelId,
      NotificationKeys.defaultPrayerChannelName,
      channelDescription: NotificationKeys.defaultPrayerChannelDescription,
      icon: NotificationKeys.appIconName,
      importance: Importance.max,
      priority: Priority.max,
      playSound: true,
      sound: _adhanSound,
    ),
    iOS: DarwinNotificationDetails(
      presentBanner: true,
      presentList: true,
      presentSound: true,
      sound: 'adhan.caf',
      interruptionLevel: InterruptionLevel.timeSensitive,
    ),
  );

  static const NotificationDetails _iqamahDetails = NotificationDetails(
    android: AndroidNotificationDetails(
      NotificationKeys.iqamahChannelId,
      NotificationKeys.defaultIqamahChannelName,
      channelDescription: NotificationKeys.defaultIqamahChannelDescription,
      icon: NotificationKeys.appIconName,
      importance: Importance.max,
      priority: Priority.max,
      playSound: true,
      sound: _iqamahSound,
    ),
    iOS: DarwinNotificationDetails(
      presentBanner: true,
      presentList: true,
      presentSound: true,
      sound: 'iqamah.caf',
      interruptionLevel: InterruptionLevel.timeSensitive,
    ),
  );

  static const NotificationDetails _reminderDetails = NotificationDetails(
    android: AndroidNotificationDetails(
      NotificationKeys.reminderChannelId,
      NotificationKeys.defaultReminderChannelName,
      channelDescription: NotificationKeys.defaultReminderChannelDescription,
      icon: NotificationKeys.appIconName,
      importance: Importance.high,
      priority: Priority.high,
    ),
    iOS: DarwinNotificationDetails(
      presentBanner: true,
      presentList: true,
      presentSound: true,
    ),
  );

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();

  final StreamController<String?> _tapController = StreamController<String?>.broadcast();

  Stream<String?> get onTap => _tapController.stream;

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

  IOSFlutterLocalNotificationsPlugin? get _ios => _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();

  Future<void>? _initFuture;

  /// Инициализирует плагин и каналы один раз. Параллельные вызовы ждут
  /// одну и ту же инициализацию; после ошибки следующий вызов попробует снова.
  Future<void> setupNotification({
    String prayerChannelName = NotificationKeys.defaultPrayerChannelName,
    String prayerChannelDescription = NotificationKeys.defaultPrayerChannelDescription,
    String iqamahChannelName = NotificationKeys.defaultIqamahChannelName,
    String iqamahChannelDescription = NotificationKeys.defaultIqamahChannelDescription,
    String reminderChannelName = NotificationKeys.defaultReminderChannelName,
    String reminderChannelDescription = NotificationKeys.defaultReminderChannelDescription,
  }) {
    return _initFuture ??= () async {
      try {
        tz.initializeTimeZones();
        await refreshTimezone();

        await _plugin.initialize(
          settings: const InitializationSettings(
            android: AndroidInitializationSettings(NotificationKeys.appIconName),
            iOS: DarwinInitializationSettings(
              requestAlertPermission: false,
              requestBadgePermission: false,
              requestSoundPermission: false,
            ),
          ),
          onDidReceiveNotificationResponse: _onResponse,
        );

        final android = _android;
        if (android != null) {
          // Звук канала фиксируется при создании и потом не меняется.
          // Для другого звука нужен канал с другим id.
          await android.createNotificationChannel(
            AndroidNotificationChannel(
              NotificationKeys.prayerChannelId,
              prayerChannelName,
              description: prayerChannelDescription,
              importance: .max,
              playSound: true,
              sound: _adhanSound,
            ),
          );
          await android.createNotificationChannel(
            AndroidNotificationChannel(
              NotificationKeys.iqamahChannelId,
              iqamahChannelName,
              description: iqamahChannelDescription,
              importance: .max,
              playSound: true,
              sound: _iqamahSound,
            ),
          );
          await android.createNotificationChannel(
            AndroidNotificationChannel(
              NotificationKeys.reminderChannelId,
              reminderChannelName,
              description: reminderChannelDescription,
              importance: .high,
            ),
          );
        }
      } catch (_) {
        _initFuture = null;
        rethrow;
      }
    }();
  }

  Future<void> refreshTimezone() async {
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } catch (e) {
      debugPrint('Failed to detect local timezone, keeping current: $e');
    }
  }

  void _onResponse(NotificationResponse response) {
    _tapController.add(response.payload);
  }

  Future<String?> getLaunchPayload() async {
    final details = await _plugin.getNotificationAppLaunchDetails();
    if (details?.didNotificationLaunchApp ?? false) {
      return details?.notificationResponse?.payload;
    }
    return null;
  }

  Future<bool> areNotificationsEnabled() async {
    if (Platform.isAndroid) {
      return await _android?.areNotificationsEnabled() ?? false;
    }
    if (Platform.isIOS) {
      final options = await _ios?.checkPermissions();
      return options?.isEnabled ?? false;
    }
    return false;
  }

  /// Можно ли ставить точные будильники. На iOS такого ограничения нет.
  Future<bool> canScheduleExactAlarms() async {
    if (!Platform.isAndroid) return true;
    return await _android?.canScheduleExactNotifications() ?? true;
  }

  /// Только разрешение на показ уведомлений.
  Future<bool> requestPermissions() async {
    if (Platform.isAndroid) {
      return await _android?.requestNotificationsPermission() ?? false;
    }
    if (Platform.isIOS) {
      return await _ios?.requestPermissions(alert: true, badge: true, sound: true) ?? false;
    }
    return false;
  }

  /// Открывает системный экран разрешения точных будильников (Android 12+).
  /// Вызывайте после своего экрана с объяснением, зачем это нужно.
  Future<void> requestExactAlarmsPermission() async {
    if (!Platform.isAndroid) return;
    final android = _android;
    final canExact = await android?.canScheduleExactNotifications() ?? true;
    if (!canExact) {
      await android?.requestExactAlarmsPermission();
    }
  }

  Future<bool> schedule({
    required NotificationChannelKind channel,
    required int id,
    required String title,
    required String body,
    required DateTime dateTime,
    String? payload,
    bool exact = true,
  }) {
    final (details, preferredMode) = switch (channel) {
    // alarmClock — самый надёжный режим в Doze, но в строке состояния
    // будет значок будильника. Если мешает, замените на exactAllowWhileIdle.
      NotificationChannelKind.prayer => (_prayerDetails, AndroidScheduleMode.alarmClock),
      NotificationChannelKind.iqamah => (_iqamahDetails, AndroidScheduleMode.alarmClock),
      NotificationChannelKind.reminder => (_reminderDetails, AndroidScheduleMode.alarmClock),
    };

    return _schedule(
      id: id,
      title: title,
      body: body,
      dateTime: dateTime,
      payload: payload,
      details: details,
      preferredMode: exact ? preferredMode : AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  Future<bool> _schedule({
    required int id,
    required String title,
    required String body,
    required DateTime dateTime,
    required NotificationDetails details,
    required AndroidScheduleMode preferredMode,
    String? payload,
  }) async {
    try {
      await setupNotification();
    } catch (e) {
      debugPrint('LocalNotificationService init failed, skip #$id: $e');
      return false;
    }

    final scheduled = tz.TZDateTime.from(dateTime, tz.local);

    if (!scheduled.isAfter(tz.TZDateTime.now(tz.local))) {
      return false;
    }

    Future<void> run(AndroidScheduleMode mode) => _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: scheduled,
      notificationDetails: details,
      androidScheduleMode: mode,
      payload: payload,
    );

    try {
      try {
        await run(preferredMode);
      } on PlatformException catch (e) {
        // Разрешение могли отозвать между проверкой и планированием.
        if (e.code != 'exact_alarms_not_permitted') rethrow;
        await run(AndroidScheduleMode.inexactAllowWhileIdle);
      }
      return true;
    } catch (e, st) {
      debugPrint('Failed to schedule notification #$id: $e\n$st');
      return false;
    }
  }

  Future<List<PendingNotificationRequest>> pendingRequests() => _plugin.pendingNotificationRequests();

  /// Внимание: `cancel` убирает уведомление и из шторки, если оно уже показано.
  Future<void> cancelNotifications(Iterable<int> ids) async {
    for (final id in ids) {
      await _plugin.cancel(id: id);
    }
  }

  Future<void> cancelAll() => _plugin.cancelAll();
}