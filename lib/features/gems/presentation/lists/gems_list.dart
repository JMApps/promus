import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/citation_entity.dart';
import '../items/gem_item.dart';
import '../state/gems_state.dart';
import '../widgets/gem_settings_button.dart';
import '../widgets/search_gems_delegate.dart';

class GemsList extends StatelessWidget {
  const GemsList({
    super.key,
    required this.citations,
  });

  final List<CitationEntity> citations;

  @override
  Widget build(BuildContext context) {
    final appColors = Theme.of(context).colorScheme;
    final topPadding = MediaQuery.paddingOf(context).top;
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      body: RawScrollbar(
        padding: .only(top: topPadding + kToolbarHeight),
        thickness: 2.75,
        thumbColor: appColors.primary.withAlpha(125),
        radius: const .circular(AppSpacing.medium),
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              floating: true,
              pinned: false,
              titleSpacing: 0,
              title: const Text(AppStrings.gemsTarifi),
              actions: [
                Consumer<GemsState>(
                  builder: (context, gemsState, _) {
                    return IconButton.filledTonal(
                      onPressed: () async {
                        await showSearch(
                          context: context,
                          delegate: SearchGemsDelegate(
                            gemsState: gemsState,
                          ),
                        );
                      },
                      tooltip: AppStrings.searchByCitations,
                      icon: const Icon(Icons.search),
                    );
                  },
                ),
                IconButton.filledTonal(
                  onPressed: () {
                    context.read<GemsState>().changePageMode();
                  },
                  tooltip: AppStrings.listMode,
                  icon: const Icon(Icons.swap_horizontal_circle_rounded),
                ),
                const GemSettingsButton(),
              ],
            ),
            SliverPadding(
              padding: .only(bottom: Platform.isAndroid ? bottomPadding : 0),
              sliver: SliverList.builder(
                itemCount: citations.length,
                itemBuilder: (context, index) {
                  final citation = citations[index];
                  return GemItem(
                    citationModel: citation,
                    citationLength: citations.length,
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
