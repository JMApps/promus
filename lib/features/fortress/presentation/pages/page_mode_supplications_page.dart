import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_paddings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/fortress_chapter_entity.dart';
import '../../domain/entities/fortress_supplication_entity.dart';
import '../items/fortress_supplication_item.dart';
import '../states/favorite_fortress_chapters_state.dart';
import '../states/fortress_settings_state.dart';
import '../widgets/fortress_chapter_header.dart';
import '../widgets/fortress_settings_button.dart';

/// Мольбы главы постранично. Только отображение: данные приходят
/// из FortressSupplicationsPage.
class PageModeSupplicationsPage extends StatefulWidget {
  const PageModeSupplicationsPage({
    super.key,
    required this.chapter,
    required this.isFavoriteChapter,
    required this.supplications,
  });

  final FortressChapterEntity chapter;
  final bool isFavoriteChapter;
  final List<FortressSupplicationEntity> supplications;

  @override
  State<PageModeSupplicationsPage> createState() => _PageModeSupplicationsPageState();
}

class _PageModeSupplicationsPageState extends State<PageModeSupplicationsPage> {
  final PageController _pageController = PageController();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appColors = Theme.of(context).colorScheme;
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final chapterModel = widget.chapter;
    final supplicationsList = widget.supplications;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Text(chapterModel.chapterNumber),
        actions: [
          IconButton.filledTonal(
            isSelected: widget.isFavoriteChapter,
            onPressed: () => context.read<FavoriteFortressChaptersState>().toggle(widget.chapter.chapterId),
            tooltip: AppStrings.favorites,
            icon: const Icon(Icons.bookmark_border_rounded),
            selectedIcon: const Icon(Icons.bookmark_rounded),
          ),
          IconButton.filledTonal(
            onPressed: () {
              context.read<FortressSettingsState>().changePageMode();
            },
            icon: const Icon(Icons.swap_vertical_circle_rounded),
          ),
          const FortressSettingsButton(),
        ],
      ),
      body: Column(
        crossAxisAlignment: .stretch,
        children: [
          FortressChapterHeader(chapterTitle: chapterModel.chapterTitle),
          ...[
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: supplicationsList.length,
                itemBuilder: (context, index) {
                  final supplication = supplicationsList[index];
                  return FortressSupplicationItem(
                    supplicationModel: supplication,
                    supplicationsLength: supplicationsList.length,
                    index: index,
                  );
                },
              ),
            ),
            Padding(
              padding: AppPaddings.withoutTopMedium.copyWith(
                bottom: Platform.isAndroid ? bottomPadding : AppSpacing.medium,
              ),
              child: Center(
                child: SmoothPageIndicator(
                  controller: _pageController,
                  count: supplicationsList.length,
                  effect: ScrollingDotsEffect(
                    maxVisibleDots: 5,
                    activeDotColor: appColors.primary,
                    dotHeight: AppSpacing.medium,
                    dotWidth: AppSpacing.small,
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.medium)
        ],
      ),
    );
  }
}
