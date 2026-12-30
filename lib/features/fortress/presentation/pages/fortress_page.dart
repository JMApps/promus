import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_paddings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/fortress_chapter_entity.dart';
import '../lists/custom_chapters_list.dart';
import '../lists/fortress_chapter_list.dart';
import '../states/fortress_chapters_state.dart';
import '../widgets/favorite_fortress_chapters_sheet.dart';
import '../widgets/search_chapters_delegate.dart';

class FortressPage extends StatelessWidget {
  const FortressPage({
    super.key,
    required this.scrollController,
  });

  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    final mqPadding = MediaQuery.paddingOf(context);
    final bottomPadding = mqPadding.bottom;
    final appColors = Theme.of(context).colorScheme;
    final isLoading = context.select<FortressChapterState, bool>((s) => s.isLoading);
    final error = context.select<FortressChapterState, Object?>((s) => s.error);
    final chapters = context.select<FortressChapterState, List<FortressChapterEntity>>(
      (s) => s.fortressChapters,
    );
    return Scaffold(
      body: switch ((isLoading, error)) {
        (true, _) => const Center(
          child: CircularProgressIndicator.adaptive(),
        ),
        (_, final e?) => Padding(
          padding: AppPaddings.medium,
          child: Center(
            child: Text(
              '$e',
              style: TextStyle(
                color: appColors.error,
              ),
            ),
          ),
        ),
        _ => RawScrollbar(
          controller: scrollController,
          padding: .only(
            top: mqPadding.top + kToolbarHeight,
            bottom: mqPadding.bottom,
          ),
          thickness: 2.75,
          thumbColor: appColors.primary.withAlpha(125),
          radius: const .circular(AppSpacing.medium),
          child: CustomScrollView(
            controller: scrollController,
            slivers: [
              SliverAppBar(
                floating: true,
                pinned: false,
                title: const Text(AppStrings.titleFortress),
                actions: [
                  IconButton.filledTonal(
                    onPressed: () => FavoriteFortressChaptersSheet.show(context),
                    tooltip: AppStrings.favoriteChapters,
                    icon: const Icon(Icons.bookmarks_rounded),
                  ),
                  IconButton.filledTonal(
                    onPressed: () async {
                      await showSearch(
                        context: context,
                        delegate: SearchChaptersDelegate(
                          fortressChaptersState: context.read<FortressChapterState>(),
                        ),
                      );
                    },
                    tooltip: AppStrings.searchByChapters,
                    icon: const Icon(Icons.search),
                  ),
                ],
              ),
              const SliverToBoxAdapter(
                child: Column(
                  children: [
                    Padding(
                      padding: AppPaddings.withoutBottomSmall,
                      child: CustomChaptersList(),
                    ),
                    Divider(
                      indent: AppSpacing.medium,
                      endIndent: AppSpacing.medium,
                    ),
                  ],
                ),
              ),
              SliverPadding(
                padding: .only(bottom: bottomPadding + AppSpacing.small),
                sliver: FortressChapterList(fortressChapters: chapters),
              ),
            ],
          ),
        ),
      },
    );
  }
}
