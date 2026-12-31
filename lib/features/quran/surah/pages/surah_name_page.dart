import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../../core/constants/app_strings.dart';
import '../../../../../core/theme/app_paddings.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/surah_name_entity.dart';
import '../../reader/widgets/favorite_mushaf_pages_sheet.dart';
import '../../search/delegates/search_ayahs_delegate.dart';
import '../lists/last_opened_surah_list.dart';
import '../lists/surah_name_list.dart';
import '../states/surah_name_state.dart';
import '../widgets/random_ayah_bottom_sheet.dart';

class SurahNamePage extends StatelessWidget {
  const SurahNamePage({
    super.key,
    required this.scrollController,
  });

  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    final mqPadding = MediaQuery.paddingOf(context);
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final appColors = Theme.of(context).colorScheme;
    final isLoading = context.select<SurahNameState, bool>((s) => s.isLoading);
    final error = context.select<SurahNameState, Object?>((s) => s.error);
    final allSurahs = context.select<SurahNameState, List<SurahNameEntity>>(
      (s) => s.allSurahs,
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
                title: const Text(AppStrings.titleMushaf),
                actions: [
                  IconButton.filledTonal(
                    onPressed: () => RandomAyahBottomSheet.show(context),
                    tooltip: AppStrings.randomAyah,
                    icon: const Icon(Icons.shuffle_on_rounded),
                  ),
                  IconButton.filledTonal(
                    onPressed: () => FavoriteMushafPagesSheet.show(context),
                    tooltip: AppStrings.favoritePages,
                    icon: const Icon(Icons.bookmarks_rounded),
                  ),
                  IconButton.filledTonal(
                    onPressed: () async {
                      await showSearch<void>(
                        context: context,
                        delegate: SearchAyahsDelegate(),
                      );
                    },
                    tooltip: AppStrings.searchAyahs,
                    icon: const Icon(Icons.search),
                  ),
                ],
              ),
              const SliverToBoxAdapter(
                child: Padding(
                  padding: AppPaddings.hrMedium,
                  child: Text(
                    AppStrings.lastSurahs,
                    style: AppTextStyles.medium,
                  ),
                ),
              ),
              const SliverToBoxAdapter(
                child: Padding(
                  padding: AppPaddings.bottomSmall,
                  child: Divider(
                    indent: AppSpacing.medium,
                    endIndent: AppSpacing.medium,
                    height: AppSpacing.medium,
                    thickness: 1.75,
                  ),
                ),
              ),
              const LastOpenedSurahList(),
              const SliverToBoxAdapter(
                child: Divider(
                  indent: AppSpacing.medium,
                  endIndent: AppSpacing.medium,
                  height: AppSpacing.medium,
                  thickness: 1.75,
                ),
              ),
              const SliverToBoxAdapter(
                child: Padding(
                  padding: AppPaddings.withoutTopLeftMediumOtherSmall,
                  child: Text(
                    AppStrings.surahs,
                    style: AppTextStyles.medium,
                  ),
                ),
              ),
              SliverPadding(
                padding: .only(
                  bottom: bottomPadding,
                ),
                sliver: SurahNameList(surahs: allSurahs),
              ),
            ],
          ),
        ),
      },
    );
  }
}
