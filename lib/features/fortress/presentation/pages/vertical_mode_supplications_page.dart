import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/fortress_chapter_entity.dart';
import '../../domain/entities/fortress_supplication_entity.dart';
import '../lists/fortress_supplications_list.dart';
import '../states/favorite_fortress_chapters_state.dart';
import '../states/fortress_settings_state.dart';
import '../widgets/fortress_chapter_header.dart';
import '../widgets/fortress_settings_button.dart';

/// Мольбы главы одним списком. Только отображение: данные приходят
/// из FortressSupplicationsPage.
class VerticalModeSupplicationsPage extends StatelessWidget {
  const VerticalModeSupplicationsPage({
    super.key,
    required this.chapter,
    required this.isFavoriteChapter,
    required this.supplications,
    required this.hasError,
  });

  final FortressChapterEntity? chapter;
  final bool isFavoriteChapter;
  final List<FortressSupplicationEntity>? supplications;
  final bool hasError;
  @override
  Widget build(BuildContext context) {
    final appColors = Theme.of(context).colorScheme;
    final topPadding = MediaQuery.paddingOf(context).top;
    final chapterModel = chapter;
    final supplicationsList = supplications;
    return Scaffold(
      body: RawScrollbar(
        padding: .only(top: topPadding + kToolbarHeight),
        thickness: 2.75,
        thumbColor: appColors.primary.withAlpha(125),
        radius: const .circular(AppSpacing.medium),
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              floating: true,
              pinned: false,
              titleSpacing: 0,
              title: Text(chapterModel?.chapterNumber ?? ''),
              actions: [
                IconButton.filledTonal(
                  isSelected: isFavoriteChapter,
                  onPressed: () => context.read<FavoriteFortressChaptersState>().toggle(chapter!.chapterId),
                  tooltip: AppStrings.favorites,
                  icon: const Icon(Icons.bookmark_border_rounded),
                  selectedIcon: const Icon(Icons.bookmark_rounded),
                ),
                IconButton.filledTonal(
                  onPressed: () {
                    context.read<FortressSettingsState>().changePageMode();
                  },
                  icon: const Icon(Icons.swap_horizontal_circle_rounded),
                ),
                const FortressSettingsButton(),
              ],
            ),
            if (chapterModel != null)
              SliverToBoxAdapter(
                child: FortressChapterHeader(chapterTitle: chapterModel.chapterTitle),
              ),
            if (supplicationsList != null)
              FortressSupplicationsList(
                fortressChapterSupplications: supplicationsList,
              )
            else
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: hasError ? const Text(AppStrings.errorLoadData) : const CircularProgressIndicator.adaptive(),
                ),
              ),
          ],
        ),
      ),
    );
  }
}