import 'package:material_ui/material_ui.dart';
import 'package:promus/core/theme/app_shapes.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_constant_values.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_paddings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../states/favorite_mushaf_page_state.dart';
import '../../states/mushaf_page_number_state.dart';
import '../states/reader_app_bar_state.dart';

class ReaderBottomBar extends StatelessWidget {
  const ReaderBottomBar({
    super.key,
    required this.pageController,
  });

  final PageController pageController;

  @override
  Widget build(BuildContext context) {
    final showBar = context.select<ReaderAppBarState, bool>((s) => s.showAppBar);
    final pageNumberState = context.watch<MushafPageNumberState>();
    final isFavorite = context.select<FavoriteMushafPagesState, bool>(
          (s) => s.isFavorite(pageNumberState.pageNumber),
    );
    final appColors = Theme.of(context).colorScheme;
    return AnimatedSlide(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      offset: showBar ? .zero : const Offset(0, 1),
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: showBar ? 1 : 0,
        child: IgnorePointer(
          ignoring: !showBar,
          child: Card(
            elevation: 0,
            shape: AppShapes.medium,
            child: Padding(
              padding: AppPaddings.hrSmallVrMedium,
              child: Column(
                mainAxisSize: .min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Padding(
                          padding: AppPaddings.hrMediumVrSmall,
                          child: SliderTheme(
                            data: SliderTheme.of(context).copyWith(
                              padding: AppPaddings.hrSmall,
                              trackHeight: 1.75,
                              inactiveTrackColor: appColors.secondary.withAlpha(75),
                              thumbShape: const RoundSliderThumbShape(
                                enabledThumbRadius: AppSpacing.medium,
                              ),
                            ),
                            child: Directionality(
                              textDirection: .rtl,
                              child: Slider(
                                showValueIndicator: .alwaysVisible,
                                value: pageNumberState.pageNumber.toDouble(),
                                label: '${pageNumberState.pageNumber}',
                                min: 1,
                                max: AppConstantValues.totalMushafPageCount.toDouble(),
                                divisions: AppConstantValues.totalMushafPageCount - 1,
                                onChanged: (value) => pageNumberState.setPageNumber(value.round()),
                                onChangeEnd: (value) {
                                  if (pageController.hasClients) {
                                    pageController.jumpToPage(value.round() - 1);
                                  }
                                },
                              ),
                            ),
                          ),
                        ),
                      ),
                      IconButton.filledTonal(
                        isSelected: isFavorite,
                        onPressed: () => context.read<FavoriteMushafPagesState>().toggle(pageNumberState.pageNumber),
                        tooltip: AppStrings.favorites,
                        icon: const Icon(Icons.bookmark_border_rounded),
                        selectedIcon: const Icon(Icons.bookmark_rounded),
                      ),
                      const SizedBox(width: AppSpacing.medium),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}