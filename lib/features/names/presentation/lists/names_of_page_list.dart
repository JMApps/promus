import 'dart:io';

import 'package:flutter_html/flutter_html.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

import '../../../../core/theme/app_paddings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../state/names_of_state.dart';
import '../widgets/names_of_view_data.dart';
import 'names_of_ayahs_list.dart';
import 'names_of_list.dart';

class NamesOfPageList extends StatefulWidget {
  const NamesOfPageList({
    super.key,
    required this.data,
  });

  final NamesOfViewData data;

  @override
  State<NamesOfPageList> createState() => _NamesOfPageListState();
}

class _NamesOfPageListState extends State<NamesOfPageList> {
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: widget.data.lastNamesOfPage);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appColors = Theme.of(context).colorScheme;
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    return Column(
      crossAxisAlignment: .stretch,
      children: [
        Expanded(
          child: PageView.builder(
            controller: _pageController,
            itemCount: widget.data.names.length,
            itemBuilder: (context, index) {
              final clarification = widget.data.clarifications[index];
              final clarificationId = clarification.clarificationId;
              final namesByClarification = widget.data.names[clarificationId]!;
              final ayahsByClarification = widget.data.ayahs[clarificationId] ?? const [];
              return SingleChildScrollView(
                padding: AppPaddings.small,
                child: Column(
                  children: [
                    NamesOfList(namesByClarification: namesByClarification),
                    if (ayahsByClarification.isNotEmpty)
                      NamesOfAyahsList(ayahs: ayahsByClarification),
                    Card(
                      margin: .zero,
                      child: Selector<NamesOfState, double>(
                        selector: (_, state) => state.textSize,
                        builder: (context, textSize, _) {
                          return Html(
                            data: clarification.clarificationContent,
                            style: {
                              '#': Style(
                                textAlign: .justify,
                                fontSize: FontSize(textSize),
                              ),
                              'small': Style(
                                fontSize: FontSize(textSize * 0.7),
                              ),
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              );
            },
            onPageChanged: (int page) {
              context.read<NamesOfState>().setLastPage(page);
            },
          ),
        ),
        Padding(
          padding: AppPaddings.verticalSmall.copyWith(
            bottom: Platform.isAndroid ? bottomPadding : AppSpacing.small,
          ),
          child: Center(
            child: SmoothPageIndicator(
              controller: _pageController,
              count: widget.data.clarifications.length,
              effect: ScrollingDotsEffect(
                maxVisibleDots: 5,
                activeDotColor: appColors.primary,
                dotHeight: AppSpacing.medium,
                dotWidth: AppSpacing.small,
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.small),
      ],
    );
  }
}
