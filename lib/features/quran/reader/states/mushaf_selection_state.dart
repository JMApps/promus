import 'dart:ui';

import 'package:flutter/foundation.dart';

import '../../domain/entities/mushaf_page_entity.dart';

class MushafSelectionState extends ChangeNotifier {
  MushafPageEntity? selected;

  static String keyOf(MushafPageEntity word) => '${word.glyphSurahNumber}:${word.glyphAyahNumber}';

  String? get selectedKey => selected == null ? null : keyOf(selected!);

  Rect? anchor;

  void toggle(MushafPageEntity word, Rect rect) {
    selected = keyOf(word) == selectedKey ? null : word;
    anchor = rect;
    notifyListeners();
  }

  void clear() {
    if (selected == null) return;
    selected = null;
    notifyListeners();
  }
}