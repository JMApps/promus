import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/citation_entity.dart';
import '../lists/search_gems_list.dart';
import '../states/gems_state.dart';

class SearchGemsDelegate extends SearchDelegate<void> {
  SearchGemsDelegate({required this.gemsState}) : super(
    searchFieldLabel: AppStrings.searchByCitations,
    keyboardType: .text,
    textInputAction: .search,
  );

  final GemsState gemsState;

  @override
  ThemeData appBarTheme(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return theme.copyWith(
      appBarTheme: const AppBarTheme(
        titleSpacing: -AppSpacing.small,
      ),
      inputDecorationTheme: const InputDecorationTheme(
        border: .none,
      ),
    );
  }

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      if (query.isNotEmpty)
        IconButton(
          onPressed: () {
            query = '';
            showSuggestions(context);
          },
          icon: AnimatedIcon(
            icon: AnimatedIcons.menu_close,
            progress: transitionAnimation,
          ),
        ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      onPressed: () => close(context, null),
      padding: .zero,
      alignment: .center,
      icon: const Icon(Icons.arrow_back_ios),
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    final List<CitationEntity> found = gemsState.search(
      query,
    );
    return SearchGemsList(citations: found);
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    final List<CitationEntity> found = gemsState.search(
      query,
    );
    return SearchGemsList(citations: found);
  }
}
