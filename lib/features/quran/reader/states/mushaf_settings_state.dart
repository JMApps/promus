import 'dart:async';

import 'package:hive_ce/hive.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constant_keys.dart';

/// Настройки чтения мусхафа: перевод и размеры шрифтов. Хранятся в Hive.
class MushafSettingsState extends ChangeNotifier {
  MushafSettingsState(this._box);

  static const double minArabicSize = 14;
  static const double maxArabicSize = 50;
  static const double defaultArabicSize = 22;

  static const double minTranslationSize = 12;
  static const double maxTranslationSize = 40;
  static const double defaultTranslationSize = 17;

  static const bool defaultShowTranslation = true;

  final Box _box;

  late double _arabicSize = _readSize(
    AppConstantKeys.keyMushafArabicTextSize,
    defaultArabicSize,
    minArabicSize,
    maxArabicSize,
  );

  late double _translationSize = _readSize(
    AppConstantKeys.keyMushafTranslationTextSize,
    defaultTranslationSize,
    minTranslationSize,
    maxTranslationSize,
  );

  late bool _showTranslation = _box.get(
    AppConstantKeys.keyMushafTranslationShow,
    defaultValue: defaultShowTranslation,
  ) as bool;

  double get arabicSize => _arabicSize;
  double get translationSize => _translationSize;
  bool get showTranslation => _showTranslation;

  /// Всё по умолчанию — кнопка «Сброс» неактивна.
  bool get isDefault => _arabicSize == defaultArabicSize && _translationSize == defaultTranslationSize && _showTranslation == defaultShowTranslation;

  void setArabicSize(double value) {
    final v = value.clamp(minArabicSize, maxArabicSize).roundToDouble();
    if (v == _arabicSize) return;
    _arabicSize = v;
    unawaited(_box.put(AppConstantKeys.keyMushafArabicTextSize, v));
    notifyListeners();
  }

  void setTranslationSize(double value) {
    final v = value.clamp(minTranslationSize, maxTranslationSize).roundToDouble();
    if (v == _translationSize) return;
    _translationSize = v;
    unawaited(_box.put(AppConstantKeys.keyMushafTranslationTextSize, v));
    notifyListeners();
  }

  void setShowTranslation(bool value) {
    if (value == _showTranslation) return;
    _showTranslation = value;
    unawaited(_box.put(AppConstantKeys.keyMushafTranslationShow, value));
    notifyListeners();
  }

  void reset() {
    if (isDefault) return;
    _arabicSize = defaultArabicSize;
    _translationSize = defaultTranslationSize;
    _showTranslation = defaultShowTranslation;
    unawaited(_box.putAll({
      AppConstantKeys.keyMushafArabicTextSize: defaultArabicSize,
      AppConstantKeys.keyMushafTranslationTextSize: defaultTranslationSize,
      AppConstantKeys.keyMushafTranslationShow: defaultShowTranslation,
    }));
    notifyListeners();
  }

  double _readSize(String key, double fallback, double min, double max) {
    final value = _box.get(key);
    return value is num ? value.toDouble().clamp(min, max) : fallback;
  }
}