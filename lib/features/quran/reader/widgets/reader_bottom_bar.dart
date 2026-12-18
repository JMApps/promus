import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_constant_values.dart';
import '../../../../core/theme/app_paddings.dart';
import '../../../../core/theme/app_shapes.dart';
import '../../../../core/theme/app_spacing.dart';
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
    final showBar = context.select<ReaderAppBarState, bool>((s) => s.showAppBar);
    final currentPage = context.select<MushafPageNumberState, int>((s) => s.pageNumber);
    final appColors = Theme.of(context).colorScheme;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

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
              padding: AppPaddings.medium,
              child: Column(
                mainAxisSize: .min,
                children: [
                  SliderTheme(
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
                        allowedInteraction: .slideThumb,
                        padding: .only(
                          left: AppSpacing.medium,
                          bottom: bottomInset,
                          right: AppSpacing.medium,
                        ),
                        showValueIndicator: .alwaysVisible,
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
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
