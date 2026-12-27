import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_paddings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/sfq_entity.dart';
import '../items/sfq_supplication_item.dart';
import '../states/sfq_state.dart';
import '../widgets/sfq_settings_button.dart';

class SFQPageListPage extends StatefulWidget {
  const SFQPageListPage({
    super.key,
    required this.allSupplications,
  });

  final List<SFQEntity> allSupplications;

  @override
  State<SFQPageListPage> createState() => _SFQPageListPageState();
}

class _SFQPageListPageState extends State<SFQPageListPage> {
  final PageController _pageController = PageController();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final appColors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: const Text(AppStrings.sfQ),
        actions: [
          IconButton.filledTonal(
            onPressed: () {
              context.read<SFQState>().changePageMode();
            },
            tooltip: AppStrings.listMode,
            icon: const Icon(Icons.swap_vertical_circle_rounded),
          ),
          const SFQSettingsButton(),
        ],
      ),
      body: Column(
        crossAxisAlignment: .stretch,
        children: [
          Expanded(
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
            padding: AppPaddings.withoutTopMedium.copyWith(
              bottom: Platform.isAndroid ? bottomPadding : AppSpacing.medium,
            ),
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
          const SizedBox(height: AppSpacing.medium),
        ],
      ),
    );
  }
}
