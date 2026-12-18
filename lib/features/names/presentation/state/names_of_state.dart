import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:hive_ce/hive_ce.dart';

import '../../../../core/constants/app_constant_keys.dart';
import '../../../../core/constants/app_constant_values.dart';
import '../../../../core/constants/app_strings.dart';
import '../../domain/entities/name_of_ayah_entity.dart';
import '../../domain/entities/name_of_clarification_entity.dart';
import '../../domain/entities/name_of_content_entity.dart';
import '../../domain/entities/name_of_entity.dart';
import '../../domain/repositories/names_of_repository.dart';

class NamesOfState extends ChangeNotifier {
  NamesOfState(this._settingsBox, this._repository) {
    unawaited(_loadAll());
  }

  final Box _settingsBox;
  final NamesOfRepository _repository;
  List<NameOfEntity> _names = const [];
  Map<int, List<NameOfEntity>> _namesByClarification = const {};
  Map<int, List<NameOfAyahEntity>> _ayahsByClarification = const {};
  List<NameOfClarificationEntity> _clarifications = const [];
  List<NameOfContentEntity> _contents = const [];
  Map<int, NameOfEntity> _nameById = const {};
  Map<int, NameOfClarificationEntity> _clarificationById = const {};

  bool _isLoading = true;
  Object? _error;

  List<NameOfEntity> get names => _names;
  Map<int, List<NameOfEntity>> get namesByClarification => _namesByClarification;

  Map<int, List<NameOfAyahEntity>> get ayahsByClarification => _ayahsByClarification;

  List<NameOfClarificationEntity> get clarifications => _clarifications;

  List<NameOfContentEntity> get contents => _contents;

  NameOfEntity? nameById(int id) => _nameById[id];

  NameOfClarificationEntity? clarificationById(int id) => _clarificationById[id];

  bool get isLoading => _isLoading;

  Object? get error => _error;

  late double _textSize = _readSize(
    AppConstantKeys.keyNamesOfTextSize,
    AppConstantValues.defaultTranslationSize,
    AppConstantValues.minTranslationSize,
    AppConstantValues.maxTranslationSize,
  );

  double get textSize => _textSize;

  void setTextSize(double value) {
    final v = value.clamp(AppConstantValues.minTranslationSize, AppConstantValues.maxTranslationSize).roundToDouble();
    if (v == _textSize) return;
    _textSize = v;
    unawaited(_settingsBox.put(AppConstantKeys.keyNamesOfTextSize, v));
    notifyListeners();
  }

  late int _lastNamesOfPage = _settingsBox.get(
    AppConstantKeys.keyNamesOfLastPage,
    defaultValue: 0,
  );

  int get lastNamesOfPage => _lastNamesOfPage;

  void setLastPage(int page) {
    _lastNamesOfPage = page;
    unawaited(_settingsBox.put(AppConstantKeys.keyNamesOfLastPage, _lastNamesOfPage));
  }

  Future<void> _loadAll() async {
    try {
      final (names, clarifications, contents) = await (
      _repository.fetchAllNames(),
      _repository.fetchAllClarifications(),
      _repository.fetchAllContents(),
      ).wait;

      _names = List.unmodifiable(names);
      _clarifications = List.unmodifiable(clarifications);
      _contents = List.unmodifiable(contents);

      final ayahLists = await Future.wait([
        for (final c in _clarifications)
          _repository.fetchAyahsByClarification(clarificationId: c.clarificationId),
      ]);

      _ayahsByClarification = {
        for (var i = 0; i < _clarifications.length; i++)
          _clarifications[i].clarificationId: List.unmodifiable(ayahLists[i]),
      };

      final namesList = await Future.wait([
        for (final c in _clarifications)
          _repository.fetchNamesByClarification(clarificationId: c.clarificationId),
      ]);

      _namesByClarification = {
        for (var i = 0; i < _clarifications.length; i++)
          _clarifications[i].clarificationId: List.unmodifiable(namesList[i]),
      };

      _nameById = {for (final n in _names) n.nameId: n};
      _clarificationById = {for (final c in _clarifications) c.clarificationId: c};
    } catch (e, s) {
      _error = e;
      debugPrint('${AppStrings.errorLoadData}: $e\n$s');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  double _readSize(String key, double fallback, double min, double max) {
    final value = _settingsBox.get(key);
    return value is num ? value.toDouble().clamp(min, max) : fallback;
  }
}