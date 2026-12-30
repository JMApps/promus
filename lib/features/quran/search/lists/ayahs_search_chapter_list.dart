import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../domain/entities/ayah_by_ayah_entity.dart';
import '../items/search_ayah_item.dart';

class AyahSearchList extends StatelessWidget {
  const AyahSearchList({
    super.key,
    required this.searchResultList,
    required this.query,
  });

  final List<AyahByAyahEntity> searchResultList;
  final String query;

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    return ListView.builder(
      padding: .only(bottom: Platform.isAndroid ? bottomPadding : 0),
      itemCount: searchResultList.length,
      itemBuilder: (context, index) {
        final ayah = searchResultList[index];
        return SearchAyahItem(
          ayah: ayah,
          index: index,
          query: query,
          key: ValueKey(ayah.ayahId),
        );
      },
    );
  }
}
