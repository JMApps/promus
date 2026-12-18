import 'package:material_ui/material_ui.dart';

import '../../domain/entities/name_of_entity.dart';
import '../items/name_of_item.dart';

class NamesOfList extends StatelessWidget {
  const NamesOfList({
    super.key,
    required this.namesByClarification,
  });

  final List<NameOfEntity> namesByClarification;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: .zero,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: namesByClarification.length,
      itemBuilder: (context, index) {
        final NameOfEntity name = namesByClarification[index];
        return NameOfItem(
          name: name,
          index: index,
        );
      },
    );
  }
}
