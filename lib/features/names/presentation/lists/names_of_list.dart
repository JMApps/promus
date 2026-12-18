import 'package:material_ui/material_ui.dart';

import '../../domain/entities/name_of_entity.dart';
import '../items/name_of_item.dart';

class NamesOfList extends StatelessWidget {
  const NamesOfList({
    super.key,
    required this.names,
  });

  final List<NameOfEntity> names;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: .zero,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: names.length,
      itemBuilder: (context, index) {
        final NameOfEntity name = names[index];
        return NameOfItem(
          name: name,
          index: index,
        );
      },
    );
  }
}
