import 'dart:async';

import 'package:hive_ce/hive.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constant_keys.dart';
import '../../../../core/constants/app_constant_values.dart';

/// Настройки чтения мусхафа: перевод и размеры шрифтов. Хранятся в Hive.
class MushafSettingsState extends ChangeNotifier {
  MushafSettingsState(this._box);

  final Box _box;

  late double _arabicSize = _readSize(
    AppConstantKeys.keyMushafArabicTextSize,
    AppConstantValues.defaultArabicSize,
    AppConstantValues.minArabicSize,
    AppConstantValues.maxArabicSize,
  );

  late double _translationSize = _readSize(
    AppConstantKeys.keyMushafTranslationTextSize,
    AppConstantValues.defaultTranslationSize,
    AppConstantValues.minTranslationSize,
    AppConstantValues.maxTranslationSize,
  );

  late bool _showTranslation = _box.get(
    AppConstantKeys.keyMushafTranslationShow,
    defaultValue: AppConstantValues.defaultShowTranslation,
  ) as bool;

  late bool _pageMode = _box.get(
      AppConstantKeys.keyFortressPageMode,
      defaultValue: AppConstantValues.defaultPageListMode
  ) as bool;

  double get arabicSize => _arabicSize;
  double get translationSize => _translationSize;
  bool get showTranslation => _showTranslation;

  bool get pageMode => _pageMode;

  /// Всё по умолчанию — кнопка «Сброс» неактивна.
  bool get isDefault => _arabicSize == AppConstantValues.defaultArabicSize && _translationSize == AppConstantValues.defaultTranslationSize && _showTranslation == AppConstantValues.defaultShowTranslation;

  void setArabicSize(double value) {
    final v = value.clamp(AppConstantValues.minArabicSize, AppConstantValues.maxArabicSize).roundToDouble();
    if (v == _arabicSize) return;
    _arabicSize = v;
    unawaited(_box.put(AppConstantKeys.keyMushafArabicTextSize, v));
    notifyListeners();
  }

  void setTranslationSize(double value) {
    final v = value.clamp(AppConstantValues.minTranslationSize, AppConstantValues.maxTranslationSize).roundToDouble();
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

  void changePageMode() {
    _pageMode = !_pageMode;
    unawaited(_box.put(AppConstantKeys.keyFortressPageMode, _pageMode));
    notifyListeners();
  }

  void reset() {
    if (isDefault) return;
    _arabicSize = AppConstantValues.defaultArabicSize;
    _translationSize = AppConstantValues.defaultTranslationSize;
    _showTranslation = AppConstantValues.defaultShowTranslation;
    unawaited(_box.putAll({
      AppConstantKeys.keyMushafArabicTextSize: AppConstantValues.defaultArabicSize,
      AppConstantKeys.keyMushafTranslationTextSize: AppConstantValues.defaultTranslationSize,
      AppConstantKeys.keyMushafTranslationShow: AppConstantValues.defaultShowTranslation,
    }));
    notifyListeners();
  }

  double _readSize(String key, double fallback, double min, double max) {
    final value = _box.get(key);
    return value is num ? value.toDouble().clamp(min, max) : fallback;
  }
}