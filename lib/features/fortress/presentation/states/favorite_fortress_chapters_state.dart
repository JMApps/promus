import 'dart:collection';

import 'package:hive_ce/hive.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constant_keys.dart';

class FavoriteFortressChaptersState extends ChangeNotifier {
  FavoriteFortressChaptersState(this._box) : _chapters = SplayTreeSet.of(
    (_box.get(AppConstantKeys.keyFavoriteFortressChapter, defaultValue: const <int>[]) as List).cast<int>(),
  );

  final Box _box;
  final SplayTreeSet<int> _chapters;

  List<int> get chapters => _chapters.toList().reversed.toList(growable: false);

  bool get isEmpty => _chapters.isEmpty;

  bool isFavorite(int chapter) => _chapters.contains(chapter);

  Future<void> toggle(int chapter) async {
    if (!_chapters.remove(chapter)) _chapters.add(chapter);
    notifyListeners();
    await _box.put(AppConstantKeys.keyFavoriteFortressChapter, _chapters.toList());
  }

  Future<void> remove(int chapter) async {
    if (!_chapters.remove(chapter)) return;
    notifyListeners();
    await _box.put(AppConstantKeys.keyFavoriteFortressChapter, _chapters.toList());
  }
}