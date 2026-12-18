import 'package:material_ui/material_ui.dart';

import '../../domain/entities/name_of_ayah_entity.dart';
import '../items/ayah_item.dart';

class NamesOfAyahsList extends StatelessWidget {
  const NamesOfAyahsList({
    super.key,
    required this.ayahs,
  });

  final List<NameOfAyahEntity> ayahs;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: .zero,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: ayahs.length,
      itemBuilder: (context, index) {
        final NameOfAyahEntity ayah = ayahs[index];
        return AyahItem(
          ayah: ayah,
          index: index,
        );
      },
    );
  }
}
