import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_constant_values.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_paddings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../states/favorite_mushaf_pages_state.dart';
import '../../states/mushaf_page_number_state.dart';
import '../states/reader_app_bar_state.dart';

class ReaderBottomBar extends StatefulWidget {
  const ReaderBottomBar({
    super.key,
    required this.pageController,
  });

  final PageController pageController;

  @override
  State<ReaderBottomBar> createState() => _ReaderBottomBarState();
}

class _ReaderBottomBarState extends State<ReaderBottomBar> {
  @override
  Widget build(BuildContext context) {
    final showBar = context.select<ReaderAppBarState, bool>(
      (s) => s.showAppBar,
    );
    final currentPage = context.select<MushafPageNumberState, int>(
      (s) => s.pageNumber,
    );
    final appColors = Theme.of(context).colorScheme;
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final isFavorite = context.select<FavoriteMushafPagesState, bool>(
      (s) => s.isFavorite(currentPage),
    );
    return Padding(
      padding: .only(bottom: Platform.isAndroid ? bottomPadding : AppSpacing.medium),
      child: AnimatedSlide(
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
              shape: const RoundedRectangleBorder(
                borderRadius: .zero,
              ),
              child: Padding(
                padding: AppPaddings.hrMediumVrSmall,
                child: Column(
                  mainAxisSize: .min,
                  children: [
                    Row(
                      children: [
                        SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            trackHeight: 1.75,
                            inactiveTrackColor: appColors.secondary.withAlpha(75),
                            thumbShape: const RoundSliderThumbShape(
                              enabledThumbRadius: AppSpacing.medium,
                            ),
                          ),
                          child: Directionality(
                            textDirection: .rtl,
                            child: Flexible(
                              child: Slider(
                                allowedInteraction: .slideThumb,
                                showValueIndicator: .onDrag,
                                value: currentPage.toDouble(),
                                label: '${currentPage.round()}',
                                min: 1,
                                max: AppConstantValues.totalMushafPageCount.toDouble(),
                                divisions: AppConstantValues.totalMushafPageCount - 1,
                                onChanged: (v) => {
                                  context.read<MushafPageNumberState>().setPageNumber(v.round()),
                                },
                                onChangeEnd: (v) {
                                  final target = v.round();
                                  context.read<MushafPageNumberState>().setPageNumber(target);
                                  if (widget.pageController.hasClients) {
                                    widget.pageController.jumpToPage(target - 1);
                                  }
                                },
                              ),
                            ),
                          ),
                        ),
                        IconButton.filledTonal(
                          isSelected: isFavorite,
                          onPressed: () => context.read<FavoriteMushafPagesState>().toggle(currentPage),
                          tooltip: AppStrings.favorites,
                          icon: const Icon(Icons.bookmark_border_rounded),
                          selectedIcon: const Icon(Icons.bookmark_rounded),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
