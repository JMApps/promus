import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:hive_ce/hive_ce.dart';

import '../../../../core/constants/app_constant_keys.dart';
import '../../../../core/constants/app_constant_values.dart';
import '../../../../core/constants/app_strings.dart';
import '../../domain/entities/citation_entity.dart';
import '../../domain/repositories/citation_repository.dart';

class GemsState extends ChangeNotifier {
  GemsState(
    this._gemsSettingsBox,
    this._citationRepository,
  ) {
    unawaited(_loadAllCitations());
  }

  final Box _gemsSettingsBox;
  final CitationRepository _citationRepository;

  List<CitationEntity> _citations = const [];

  List<String> _index = const [];

  bool _isLoading = true;

  Object? _error;

  List<CitationEntity> get citations => _citations;

  bool get isLoading => _isLoading;

  Object? get error => _error;

  late double _textSize = _readSize(
    AppConstantKeys.keyGemTextSize,
    AppConstantValues.defaultTranslationSize,
    AppConstantValues.minTranslationSize,
    AppConstantValues.maxTranslationSize,
  );

  double get textSize => _textSize;

  void setTextSize(double value) {
    final v = value.clamp(AppConstantValues.minTranslationSize, AppConstantValues.maxTranslationSize).roundToDouble();
    if (v == _textSize) return;
    _textSize = v;
    unawaited(_gemsSettingsBox.put(AppConstantKeys.keyGemTextSize, v));
    notifyListeners();
  }

  late bool _pageMode = _gemsSettingsBox.get(
    AppConstantKeys.keyGemPageMode,
    defaultValue: AppConstantValues.defaultPageListMode,
  ) as bool;

  bool get pageMode => _pageMode;

  void changePageMode() {
    _pageMode = !_pageMode;
    unawaited(_gemsSettingsBox.put(AppConstantKeys.keyGemPageMode, _pageMode));
    notifyListeners();
  }

  late int _lastGemPage = _gemsSettingsBox.get(
    AppConstantKeys.keyGemLastPage,
    defaultValue: 0,
  );

  int get lastGemPage => _lastGemPage;

  void setLastPage(int page) {
    _lastGemPage = page;
    unawaited(_gemsSettingsBox.put(AppConstantKeys.keyGemLastPage, _lastGemPage));
  }

  Future<void> _loadAllCitations() async {
    try {
      _citations = List.unmodifiable(
        await _citationRepository.fetchAllCitations(),
      );
      _index = [
        for (final c in _citations)
          c.citation.replaceAll(RegExp(r'<[^>]*>'), '').toLowerCase()
      ];
    } catch (e, s) {
      _error = e;
      debugPrint('${AppStrings.errorLoadData}: $e\n$s');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  List<CitationEntity> search(String query) {
    final q = query.toLowerCase().trim();
    if (q.isEmpty) return _citations;
    return [
      for (int i = 0; i < _citations.length; i++)
        if (_index[i].contains(q)) _citations[i],
    ];
  }

  double _readSize(String key, double fallback, double min, double max) {
    final value = _gemsSettingsBox.get(key);
    return value is num ? value.toDouble().clamp(min, max) : fallback;
  }
}
