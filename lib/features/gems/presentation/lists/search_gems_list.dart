import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_paddings.dart';
import '../../../other/widgets/search_is_empty_widget.dart';
import '../../domain/entities/citation_entity.dart';
import '../items/search_gem_item.dart';

class SearchGemsList extends StatelessWidget {
  const SearchGemsList({
    super.key,
    required this.citations,
  });

  final List<CitationEntity> citations;

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    if (citations.isEmpty) {
      return const SearchIsEmptyWidget();
    }
    return Scrollbar(
      child: ListView.builder(
        padding: AppPaddings.small.copyWith(bottom: bottomPadding),
        itemCount: citations.length,
        itemBuilder: (context, index) {
          final citation = citations[index];
          return SearchGemItem(
            citationModel: citation,
            citationLength: citations.length,
            index: index + 1,
          );
        },
      ),
    );
  }
}
