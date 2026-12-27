import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_paddings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/citation_entity.dart';
import '../items/gem_item.dart';
import '../state/gems_state.dart';
import '../widgets/gem_settings_button.dart';

class GemsPageList extends StatefulWidget {
  const GemsPageList({
    super.key,
    required this.initialPage,
    required this.citations,
  });

  final int initialPage;
  final List<CitationEntity> citations;

  @override
  State<GemsPageList> createState() => _GemsPageListState();
}

class _GemsPageListState extends State<GemsPageList> {
  late final PageController _pageController;

  @override
    void initState() {
      super.initState();
      _pageController = PageController(initialPage: widget.initialPage);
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
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: const Text(AppStrings.gemsTarifi),
        actions: [
          IconButton.filledTonal(
            onPressed: () {
              context.read<GemsState>().changePageMode();
            },
            tooltip: AppStrings.pageMode,
            icon: const Icon(Icons.swap_vertical_circle_rounded),
          ),
          const GemSettingsButton(),
        ],
      ),
      body: Column(
        crossAxisAlignment: .stretch,
        children: [
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              itemCount: widget.citations.length,
              itemBuilder: (context, index) {
                final citation = widget.citations[index];
                return GemItem(
                  citationModel: citation,
                  citationLength: widget.citations.length,
                  index: index,
                );
              },
              onPageChanged: (int page) {
                context.read<GemsState>().setLastPage(page);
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
                count: widget.citations.length,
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
      ),
    );
  }
}
