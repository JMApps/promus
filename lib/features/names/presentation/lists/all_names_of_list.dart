import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_paddings.dart';
import '../../domain/entities/name_of_entity.dart';
import '../items/all_name_of_item.dart';

class AllNamesOfList extends StatelessWidget {
  const AllNamesOfList({
    super.key,
    required this.allNames,
  });

  final List<NameOfEntity> allNames;

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    return Scrollbar(
      child: ListView.builder(
        padding: AppPaddings.withoutTopSmall.copyWith(bottom: Platform.isAndroid ? bottomPadding : 0),
        itemCount: allNames.length,
        itemBuilder: (context, index) {
          final NameOfEntity name = allNames[index];
          return AllNameOfItem(
            name: name,
            index: index,
          );
        },
      ),
    );
  }
}
