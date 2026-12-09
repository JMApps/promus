import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_paddings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../quran/reader/states/mushaf_settings_state.dart';
import '../../../quran/reader/widgets/mushaf_settings_button.dart';
import '../../domain/entities/sfq_entity.dart';
import '../lists/sfq_list.dart';
import '../lists/sfq_page_list.dart';
import '../states/sfq_state.dart';

class SFQView extends StatefulWidget {
  const SFQView({super.key});

  @override
  State<SFQView> createState() => _SFQViewState();
}

class _SFQViewState extends State<SFQView> {
  final ScrollController _scrollController = ScrollController();

  @override
  Widget build(BuildContext context) {
    final mqPadding = MediaQuery.paddingOf(context);
    final appColors = Theme.of(context).colorScheme;
    final isLoading = context.select<SFQState, bool>((s) => s.isLoading);
    final error = context.select<SFQState, Object?>((s) => s.error);
    final allSupplications = context.select<SFQState, List<SFQEntity>>(
      (s) => s.allSupplications,
    );
    return Scaffold(
      body: switch ((isLoading, error)) {
        (true, _) => const Center(
          child: CircularProgressIndicator.adaptive(),
        ),
        (_, final e?) => Padding(
          padding: AppPaddings.medium,
          child: Center(
            child: Text(
              '$e',
              style: TextStyle(
                color: appColors.error,
              ),
            ),
          ),
        ),
        _ => RawScrollbar(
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
                      context.read<MushafSettingsState>().changePageMode();
                    },
                    isSelected: context.watch<MushafSettingsState>().pageMode,
                    selectedIcon: const Icon(Icons.swap_vert_circle_rounded),
                    icon: const Icon(Icons.swap_horizontal_circle_rounded),
                  ),
                  const MushafSettingsButton(),
                ],
              ),
              SliverPadding(
                padding: const .only(
                  bottom: kBottomNavigationBarHeight + AppSpacing.medium * 1.5,
                ),
                sliver: Selector<MushafSettingsState, bool>(
                  selector: (_, s) => s.pageMode,
                  builder: (context, pageMode, _) => pageMode ? SFQPageList(allSupplications: allSupplications) : SFQList(allSupplications: allSupplications),
                ),
              ),
            ],
          ),
        ),
      },
    );
  }
}
