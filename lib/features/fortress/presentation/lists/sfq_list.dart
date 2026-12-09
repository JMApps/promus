import 'package:material_ui/material_ui.dart';

import '../../domain/entities/sfq_entity.dart';
import '../items/sfq_supplication_item.dart';

class SFQList extends StatelessWidget {
  const SFQList({
    super.key,
    required this.allSupplications,
  });

  final List<SFQEntity> allSupplications;

  @override
  Widget build(BuildContext context) {
    return SliverList.builder(
      itemCount: allSupplications.length,
      itemBuilder: (context, index) {
        final supplication = allSupplications[index];
        return SFQSupplicationItem(
          supplicationModel: supplication,
          supplicationsLength: allSupplications.length,
          index: index,
        );
      },
    );
  }
}
