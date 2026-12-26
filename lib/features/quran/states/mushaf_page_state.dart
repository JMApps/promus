import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constant_values.dart';
import '../domain/entities/mushaf_page_entity.dart';
import '../domain/repositories/mushaf_page_repository.dart';
import '../reader/widgets/Qcf_font_loader.dart';
import 'mushaf_page_load_state.dart';

class MushafPageState extends ChangeNotifier {
  MushafPageState(this._pageRepository);

  final MushafPageRepository _pageRepository;

  final Map<int, MushafPageLoadState> _pages = {};
  final Map<int, Future<void>> _runningLoads = {};

  int _windowGeneration = 0;

  static const int _windowRadius = 1;

  Set<int> _activeWindow = const {};

  MushafPageLoadState getPageState(int page) {
    return _pages[page] ?? const MushafPageLoadState.initial();
  }

  List<MushafPageEntity>? getPageData(int page) {
    return _pages[page]?.data;
  }

  bool isPageLoaded(int page) {
    return _pages[page]?.loaded ?? false;
  }

  bool isPageLoading(int page) {
    return _pages[page]?.loading ?? false;
  }

  Object? getPageError(int page) {
    return _pages[page]?.error;
  }

  Future<void> loadPage(int page) {
    if (!_isValidPage(page) || isPageLoaded(page)) {
      return Future.value();
    }

    final running = _runningLoads[page];
    if (running != null) {
      _pages.putIfAbsent(page, () => const MushafPageLoadState.loading());
      return running;
    }

    final future = _loadPageInternal(page);
    _runningLoads[page] = future;
    return future;
  }

  Future<void> loadWindow(int page) async {
    if (!_isValidPage(page)) return;

    final generation = ++_windowGeneration;
    final window = _buildWindow(page);
    _activeWindow = window.toSet();

    _pages.removeWhere((pageNumber, _) => !_activeWindow.contains(pageNumber));
    notifyListeners();

    for (final pageNumber in window) {
      if (generation != _windowGeneration) return; // пользователь уже перелистнул
      await loadPage(pageNumber);
    }
  }

  Future<void> prefetchFonts(int page) async {
    for (final next in [page + 2, page - 2]) {
      if (!_isValidPage(next)) continue;
      try {
        await QcfFontLoader.load(next);
      } catch (_) {
        // повторится в loadPage
      }
    }
  }

  Future<void> preparePage(int page) {
    unawaited(loadWindow(page));
    return loadPage(page);
  }

  Future<void> _loadPageInternal(int page) async {
    _pages[page] = const MushafPageLoadState.loading();
    notifyListeners();

    try {
      await QcfFontLoader.load(page);
      final data = await _pageRepository.fetchMushafPageData(pageNumber: page);

      if (!_activeWindow.contains(page)) return;

      _pages[page] = MushafPageLoadState.loaded(data);
    } catch (e) {
      if (_activeWindow.contains(page)) {
        _pages[page] = MushafPageLoadState.error(e);
      }
    } finally {
      unawaited(_runningLoads.remove(page));
      if (_activeWindow.contains(page)) notifyListeners();
    }
  }

  /// Порядок важен: текущая, затем ближайшие — следующая раньше предыдущей
  /// (вперёд листают чаще): 10, 11, 9, 12, 8.
  List<int> _buildWindow(int page) {
    return [
      page,
      for (var offset = 1; offset <= _windowRadius; offset++) ...[
        if (_isValidPage(page + offset)) page + offset,
        if (_isValidPage(page - offset)) page - offset,
      ],
    ];
  }

  bool _isValidPage(int page) {
    return page >= 1 && page <= AppConstantValues.totalMushafPageCount;
  }

  void clear() {
    _pages.clear();
    _activeWindow = const {};
    notifyListeners();
  }
}
