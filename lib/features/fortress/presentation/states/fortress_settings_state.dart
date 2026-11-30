import 'dart:async';

import 'package:hive_ce/hive.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constant_keys.dart';
import '../../../../core/constants/app_constant_values.dart';

/// Настройки чтения крепости: перевод и размеры шрифтов. Хранятся в Hive.
class FortressSettingsState extends ChangeNotifier {
  FortressSettingsState(this._box);

  final Box _box;

  late double _arabicSize = _readSize(
    AppConstantKeys.keySupplicationArabicTextSize,
    AppConstantValues.defaultArabicSize,
    AppConstantValues.minArabicSize,
    AppConstantValues.maxArabicSize,
  );

  late double _translationSize = _readSize(
    AppConstantKeys.keySupplicationTranslationTextSize,
    AppConstantValues.defaultTranslationSize,
    AppConstantValues.minTranslationSize,
    AppConstantValues.maxTranslationSize,
  );

  late bool _showTranscription = _box.get(
    AppConstantKeys.keyFortressTranscriptionShow,
    defaultValue: AppConstantValues.defaultShowTranscription,
  ) as bool;

  late bool _pageMode = _box.get(
    AppConstantKeys.keyFortressPageMode,
    defaultValue: AppConstantValues.defaultFortressPageListMode,
  ) as bool;

  double get arabicSize => _arabicSize;
  double get translationSize => _translationSize;
  bool get showTranscription => _showTranscription;

  bool get pageMode => _pageMode;

  /// Всё по умолчанию — кнопка «Сброс» неактивна.
  bool get isDefault => _arabicSize == AppConstantValues.defaultArabicSize && _translationSize == AppConstantValues.defaultTranslationSize && _showTranscription == AppConstantValues.defaultShowTranscription;

  void setArabicSize(double value) {
    final v = value.clamp(AppConstantValues.minArabicSize, AppConstantValues.maxArabicSize).roundToDouble();
    if (v == _arabicSize) return;
    _arabicSize = v;
    unawaited(_box.put(AppConstantKeys.keySupplicationArabicTextSize, v));
    notifyListeners();
  }

  void setTranslationSize(double value) {
    final v = value.clamp(AppConstantValues.minTranslationSize, AppConstantValues.maxTranslationSize).roundToDouble();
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

  void changePageMode() {
    _pageMode = !_pageMode;
    unawaited(_box.put(AppConstantKeys.keyFortressPageMode, _pageMode));
    notifyListeners();
  }

  void reset() {
    if (isDefault) return;
    _arabicSize = AppConstantValues.defaultArabicSize;
    _translationSize = AppConstantValues.defaultTranslationSize;
    _showTranscription = AppConstantValues.defaultShowTranscription;
    unawaited(_box.putAll({
      AppConstantKeys.keySupplicationArabicTextSize: AppConstantValues.defaultArabicSize,
      AppConstantKeys.keySupplicationTranslationTextSize: AppConstantValues.defaultTranslationSize,
      AppConstantKeys.keyFortressTranscriptionShow: AppConstantValues.defaultShowTranscription,
    }));
    notifyListeners();
  }

  double _readSize(String key, double fallback, double min, double max) {
    final value = _box.get(key);
    return value is num ? value.toDouble().clamp(min, max) : fallback;
  }
}