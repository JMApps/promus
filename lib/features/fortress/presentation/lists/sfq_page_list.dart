import 'package:material_ui/material_ui.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

import '../../../../core/theme/app_paddings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/sfq_entity.dart';
import '../items/sfq_supplication_item.dart';

class SFQPageList extends StatefulWidget {
  const SFQPageList({
    super.key,
    required this.allSupplications,
  });

  final List<SFQEntity> allSupplications;

  @override
  State<SFQPageList> createState() => _SFQPageListState();
}

class _SFQPageListState extends State<SFQPageList> {
  final PageController _pageController = PageController();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appColors = Theme.of(context).colorScheme;
    return SliverFillRemaining(
      hasScrollBody: true,
      child: Column(
        children: [
          Flexible(
            child: PageView.builder(
              controller: _pageController,
              itemCount: widget.allSupplications.length,
              itemBuilder: (context, index) => SFQSupplicationItem(
                supplicationModel: widget.allSupplications[index],
                supplicationsLength: widget.allSupplications.length,
                index: index,
              ),
            ),
          ),
          Padding(
            padding: AppPaddings.withoutTopMedium,
            child: Center(
              child: SmoothPageIndicator(
                controller: _pageController,
                count: widget.allSupplications.length,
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
      ),
    );
  }
}
