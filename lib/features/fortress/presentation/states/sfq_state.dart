import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:hive_ce/hive_ce.dart';

import '../../../../core/constants/app_constant_keys.dart';
import '../../../../core/constants/app_constant_values.dart';
import '../../../../core/constants/app_strings.dart';
import '../../domain/entities/sfq_entity.dart';
import '../../domain/repositories/sfq_repository.dart';

class SFQState extends ChangeNotifier {
  SFQState(this._sfqRepository, this._sfQSettingsBox) {
    unawaited(_loadAllSupplications());
  }

  final SFQRepository _sfqRepository;
  final Box _sfQSettingsBox;

  List<SFQEntity> _allSupplications = const [];
  bool _isLoading = true;
  bool _isDisposed = false;
  Object? _error;

  List<SFQEntity> get allSupplications => _allSupplications;

  bool get isLoading => _isLoading;

  Object? get error => _error;

  late double _arabicSize = _readSize(
    AppConstantKeys.keySFQArabicTextSize,
    AppConstantValues.defaultArabicSize,
    AppConstantValues.minArabicSize,
    AppConstantValues.maxArabicSize,
  );

  late double _translationSize = _readSize(
    AppConstantKeys.keySFQTranslationTextSize,
    AppConstantValues.defaultTranslationSize,
    AppConstantValues.minTranslationSize,
    AppConstantValues.maxTranslationSize,
  );

  late bool _showTranslation = _sfQSettingsBox.get(AppConstantKeys.keySFQTranslationShow, defaultValue: AppConstantValues.defaultShowTranslation) as bool;

  late bool _pageMode = _sfQSettingsBox.get(AppConstantKeys.keySFQPageMode, defaultValue: AppConstantValues.defaultPageListMode) as bool;

  double get arabicSize => _arabicSize;
  double get translationSize => _translationSize;
  bool get showTranslation => _showTranslation;
  bool get pageMode => _pageMode;

  /// Всё по умолчанию — кнопка «Сброс» неактивна.
  bool get isDefault =>
      _arabicSize == AppConstantValues.defaultArabicSize &&
      _translationSize == AppConstantValues.defaultTranslationSize &&
      _showTranslation == AppConstantValues.defaultShowTranslation;

  void setArabicSize(double value) {
    final v = value.clamp(AppConstantValues.minArabicSize, AppConstantValues.maxArabicSize).roundToDouble();
    if (v == _arabicSize) return;
    _arabicSize = v;
    unawaited(_sfQSettingsBox.put(AppConstantKeys.keySFQArabicTextSize, v));
    notifyListeners();
  }

  void setTranslationSize(double value) {
    final v = value.clamp(AppConstantValues.minTranslationSize, AppConstantValues.maxTranslationSize).roundToDouble();
    if (v == _translationSize) return;
    _translationSize = v;
    unawaited(_sfQSettingsBox.put(AppConstantKeys.keySFQTranslationTextSize, v));
    notifyListeners();
  }

  void setShowTranslation(bool value) {
    if (value == _showTranslation) return;
    _showTranslation = value;
    unawaited(_sfQSettingsBox.put(AppConstantKeys.keySFQTranslationShow, value));
    notifyListeners();
  }

  void changePageMode() {
    _pageMode = !_pageMode;
    unawaited(_sfQSettingsBox.put(AppConstantKeys.keySFQPageMode, _pageMode));
    notifyListeners();
  }

  void reset() {
    if (isDefault) return;
    _arabicSize = AppConstantValues.defaultArabicSize;
    _translationSize = AppConstantValues.defaultTranslationSize;
    _showTranslation = AppConstantValues.defaultShowTranslation;
    unawaited(
      _sfQSettingsBox.putAll({
        AppConstantKeys.keySFQArabicTextSize: _arabicSize,
        AppConstantKeys.keySFQTranslationTextSize: _translationSize,
        AppConstantKeys.keySFQTranslationShow: _showTranslation,
      }),
    );
    notifyListeners();
  }

  double _readSize(String key, double fallback, double min, double max) {
    final value = _sfQSettingsBox.get(key);
    return value is num ? value.toDouble().clamp(min, max) : fallback;
  }

  Future<void> _loadAllSupplications() async {
    try {
      _allSupplications = List.unmodifiable(
        await _sfqRepository.fetchAllSFQ(),
      );
    } catch (e, s) {
      _error = e;
      debugPrint('${AppStrings.errorLoadData}: $e\n$s');
    } finally {
      _isLoading = false;
      if (!_isDisposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
