import 'package:flutter/foundation.dart';

import '../../domain/entities/tafseer_entity.dart';
import '../../domain/repositories/tafseer_repository.dart';

class TafseerState extends ChangeNotifier {
  TafseerState(this._tafseerRepository);

  final TafseerRepository _tafseerRepository;
  final Map<String, TafseerEntity> _cache = {};

  String? _currentKey;
  TafseerEntity? _tafseerEntity;
  bool _isLoading = false;
  Object? _error;

  TafseerEntity? get tafseerEntity => _tafseerEntity;
  bool get isLoading => _isLoading;
  Object? get error => _error;

  Future<void> loadTafseer({required String tafseerKey}) async {
    _currentKey = tafseerKey;
    _error = null;

    final cached = _cache[tafseerKey];
    if (cached != null) {
      _tafseerEntity = cached;
      _isLoading = false;
      notifyListeners();
      return;
    }

    _tafseerEntity = null;
    _isLoading = true;
    notifyListeners();

    try {
      final result = await _tafseerRepository.fetchTafseerByAyah(tafseerKey: tafseerKey);
      if (result != null) _cache[tafseerKey] = result;
      if (_currentKey == tafseerKey) _tafseerEntity = result;
    } catch (e, s) {
      if (_currentKey == tafseerKey) _error = e;
      debugPrint('Error loading tafseer: $e\n$s');
    } finally {
      if (_currentKey == tafseerKey) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  void clear() {
    _currentKey = null;
    _tafseerEntity = null;
    _error = null;
    _isLoading = false;
    notifyListeners();
  }
}