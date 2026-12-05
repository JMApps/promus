import 'dart:collection';

import 'package:hive_ce/hive.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constant_keys.dart';

class FavoriteMushafPagesState extends ChangeNotifier {
  FavoriteMushafPagesState(this._box) : _pages = SplayTreeSet.of(
    (_box.get(AppConstantKeys.keyFavoriteMushafPages, defaultValue: const <int>[]) as List).cast<int>(),
  );

  final Box _box;
  final SplayTreeSet<int> _pages;

  List<int> get pages => _pages.toList().reversed.toList(growable: false);

  bool get isEmpty => _pages.isEmpty;

  bool isFavorite(int page) => _pages.contains(page);

  Future<void> toggle(int page) async {
    if (!_pages.remove(page)) _pages.add(page);
    notifyListeners();
    await _box.put(AppConstantKeys.keyFavoriteMushafPages, _pages.toList());
  }

  Future<void> remove(int page) async {
    if (!_pages.remove(page)) return;
    notifyListeners();
    await _box.put(AppConstantKeys.keyFavoriteMushafPages, _pages.toList());
  }
}