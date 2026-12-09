import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../../core/constants/app_strings.dart';
import '../../domain/entities/sfq_entity.dart';
import '../../domain/repositories/sfq_repository.dart';

class SFQState extends ChangeNotifier {
  SFQState(this._sfqRepository) {
    unawaited(_loadAllSupplications());
  }

  final SFQRepository _sfqRepository;

  List<SFQEntity> _allSupplications = const [];
  bool _isLoading = true;
  bool _isDisposed = false;
  Object? _error;

  List<SFQEntity> get allSupplications => _allSupplications;

  bool get isLoading => _isLoading;

  Object? get error => _error;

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