import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:promus/core/theme/app_paddings.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/sfq_entity.dart';
import '../items/sfq_supplication_item.dart';
import '../states/sfq_state.dart';
import '../widgets/sfq_settings_button.dart';

class SFQListPage extends StatefulWidget {
  const SFQListPage({
    super.key,
    required this.allSupplications,
  });

  final List<SFQEntity> allSupplications;

  @override
  State<SFQListPage> createState() => _SFQListPageState();
}

class _SFQListPageState extends State<SFQListPage> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mqPadding = MediaQuery.paddingOf(context);
    final bottomPadding = mqPadding.bottom;
    final appColors = Theme.of(context).colorScheme;
    final allSupplications = widget.allSupplications;
    return Scaffold(
      body: RawScrollbar(
        controller: _scrollController,
        padding: .only(
          top: mqPadding.top + kToolbarHeight,
          bottom: mqPadding.bottom,
        ),
        thickness: 2.75,
        thumbColor: appColors.primary.withAlpha(125),
        radius: const .circular(AppSpacing.medium),
        child: CustomScrollView(
          controller: _scrollController,
          slivers: [
            SliverAppBar(
              floating: true,
              pinned: false,
              titleSpacing: 0,
              title: const Text(AppStrings.sfQ),
              actions: [
                IconButton.filledTonal(
                  onPressed: () {
                    context.read<SFQState>().changePageMode();
                  },
                  tooltip: AppStrings.pageMode,
                  icon: const Icon(Icons.swap_horizontal_circle_rounded),
                ),
                const SFQSettingsButton(),
              ],
            ),
            SliverPadding(
              padding: AppPaddings.verticalSmall.copyWith(bottom: Platform.isAndroid ? bottomPadding : AppSpacing.small),
              sliver: SliverList.builder(
                itemCount: allSupplications.length,
                itemBuilder: (context, index) {
                  final supplication = allSupplications[index];
                  return SFQSupplicationItem(
                    supplicationModel: supplication,
                    supplicationsLength: allSupplications.length,
                    index: index,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
