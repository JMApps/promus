import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';

class LineImageCache extends ChangeNotifier {
  LineImageCache._();
  static final instance = LineImageCache._();

  final _images = <String, ({int page, ui.Image image})>{};

  ui.Image? get(String key) => _images[key]?.image;

  void put(String key, int page, ui.Image image) {
    _images[key]?.image.dispose();
    _images[key] = (page: page, image: image);
    notifyListeners();
  }

  void retain(Set<int> pages) {
    _images.removeWhere((_, entry) {
      if (pages.contains(entry.page)) return false;
      entry.image.dispose();
      return true;
    });
    notifyListeners();
  }
}
