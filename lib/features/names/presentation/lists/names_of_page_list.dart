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

class NamesOfPageList extends StatelessWidget {
  const NamesOfPageList({
    super.key,
    required this.pageController,
    required this.data,
  });

  final PageController pageController;
  final NamesOfViewData data;

  @override
  Widget build(BuildContext context) {
    final appColors = Theme.of(context).colorScheme;
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    return Column(
      crossAxisAlignment: .stretch,
      children: [
        Expanded(
          child: PageView.builder(
            controller: pageController,
            itemCount: data.names.length,
            itemBuilder: (context, index) {
              final clarification = data.clarifications[index];
              final clarificationId = clarification.clarificationId;
              final namesByClarification = data.names[clarificationId]!;
              final ayahsByClarification = data.ayahs[clarificationId] ?? const [];
              return SingleChildScrollView(
                padding: AppPaddings.withoutTopSmall,
                child: Column(
                  children: [
                    NamesOfList(namesByClarification: namesByClarification),
                    if (ayahsByClarification.isNotEmpty)
                      NamesOfAyahsList(ayahs: ayahsByClarification),
                    Card(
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
          ),
        ),
        Padding(
          padding: AppPaddings.medium.copyWith(
            bottom: Platform.isAndroid ? bottomPadding : AppSpacing.medium,
          ),
          child: Center(
            child: SmoothPageIndicator(
              controller: pageController,
              count: data.clarifications.length,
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
    );
  }
}
