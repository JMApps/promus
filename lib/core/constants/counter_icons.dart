import 'package:material_ui/material_ui.dart';

abstract final class CounterIcons {
  static const defaultKey = 'fingerprint';

  static const Map<String, IconData> all = {
    'fingerprint': Icons.fingerprint_rounded,
    'touch_app': Icons.touch_app_rounded,
    'add': Icons.add_rounded,
    'circle': Icons.circle_rounded,
    'favorite': Icons.favorite_rounded,
    'star': Icons.star_rounded,
    'mosque': Icons.mosque_rounded,
    'night': Icons.nightlight_round,
    'spa': Icons.spa_rounded,
    'florist': Icons.local_florist_rounded,
    'diamond': Icons.diamond_rounded,
    'book': Icons.my_library_books_rounded,
  };

  static IconData byKey(String key) => all[key] ?? all[defaultKey]!;
}
