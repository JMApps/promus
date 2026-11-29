import 'dart:async';

import 'package:hive_ce/hive.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constant_keys.dart';

/// Настройки чтения крепости: перевод и размеры шрифтов. Хранятся в Hive.
class FortressSettingsState extends ChangeNotifier {
  FortressSettingsState(this._box);

  static const double minArabicSize = 14;
  static const double maxArabicSize = 50;
  static const double defaultArabicSize = 22;

  static const double minTranslationSize = 12;
  static const double maxTranslationSize = 40;
  static const double defaultTranslationSize = 17;

  static const bool defaultShowTranscription = true;

  final Box _box;

  late double _arabicSize = _readSize(
    AppConstantKeys.keySupplicationArabicTextSize,
    defaultArabicSize,
    minArabicSize,
    maxArabicSize,
  );

  late double _translationSize = _readSize(
    AppConstantKeys.keySupplicationTranslationTextSize,
    defaultTranslationSize,
    minTranslationSize,
    maxTranslationSize,
  );

  late bool _showTranscription = _box.get(
    AppConstantKeys.keyFortressTranscriptionShow,
    defaultValue: defaultShowTranscription,
  ) as bool;

  double get arabicSize => _arabicSize;
  double get translationSize => _translationSize;
  bool get showTranscription => _showTranscription;

  /// Всё по умолчанию — кнопка «Сброс» неактивна.
  bool get isDefault => _arabicSize == defaultArabicSize && _translationSize == defaultTranslationSize && _showTranscription == defaultShowTranscription;

  void setArabicSize(double value) {
    final v = value.clamp(minArabicSize, maxArabicSize).roundToDouble();
    if (v == _arabicSize) return;
    _arabicSize = v;
    unawaited(_box.put(AppConstantKeys.keySupplicationArabicTextSize, v));
    notifyListeners();
  }

  void setTranslationSize(double value) {
    final v = value.clamp(minTranslationSize, maxTranslationSize).roundToDouble();
    if (v == _translationSize) return;
    _translationSize = v;
    unawaited(_box.put(AppConstantKeys.keySupplicationTranslationTextSize, v));
    notifyListeners();
  }

  void setShowTranscription(bool value) {
    if (value == _showTranscription) return;
    _showTranscription = value;
    unawaited(_box.put(AppConstantKeys.keyFortressTranscriptionShow, value));
    notifyListeners();
  }

  void reset() {
    if (isDefault) return;
    _arabicSize = defaultArabicSize;
    _translationSize = defaultTranslationSize;
    _showTranscription = defaultShowTranscription;
    unawaited(_box.putAll({
      AppConstantKeys.keySupplicationArabicTextSize: defaultArabicSize,
      AppConstantKeys.keySupplicationTranslationTextSize: defaultTranslationSize,
      AppConstantKeys.keyFortressTranscriptionShow: defaultShowTranscription,
    }));
    notifyListeners();
  }

  double _readSize(String key, double fallback, double min, double max) {
    final value = _box.get(key);
    return value is num ? value.toDouble().clamp(min, max) : fallback;
  }
}