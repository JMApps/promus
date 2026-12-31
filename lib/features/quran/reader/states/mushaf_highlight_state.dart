import 'dart:async';

import 'package:hive_ce/hive_ce.dart';
import 'package:material_ui/material_ui.dart';

class MushafHighlightState extends ChangeNotifier {

  final Box _box;

  MushafHighlightState(this._box);

  static const lightPalette = <Color>[
    Color(0x66FFD54F),
    Color(0x6681C784),
    Color(0x6664B5F6),
    Color(0x66F06262),
  ];

  static const darkPalette = <Color>[
    Color(0x80B28704),
    Color(0x802E7D32),
    Color(0x801565C0),
    Color(0x80AD1414),
  ];

  static List<Color> paletteOf(Brightness brightness) => brightness == Brightness.dark ? darkPalette : lightPalette;

  late Map<String, int> _highlights = Map<String, int>.from(_box.toMap());

  Map<String, int> get highlights => _highlights;

  void setColor(String key, int index) {
    _highlights = {..._highlights, key: index};
    notifyListeners();
    unawaited(_box.put(key, index));
  }

  void remove(String key) {
    _highlights = {..._highlights}..remove(key);
    notifyListeners();
    unawaited(_box.delete(key));
  }
}
