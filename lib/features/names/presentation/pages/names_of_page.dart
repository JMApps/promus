import 'package:hive_ce/hive.dart';
import 'package:material_ui/material_ui.dart';
import 'package:promus/features/names/presentation/lists/all_names_of_list.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/constants/app_constant_keys.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/database/names_of_database_helper.dart';
import '../../data/repositories/names_of_repository_impl.dart';
import '../lists/names_of_page_list.dart';
import '../state/names_of_state.dart';
import '../widgets/names_of_settings_sheet.dart';
import '../widgets/names_of_view_data.dart';

class NamesOfPage extends StatefulWidget {
  const NamesOfPage({super.key});

  @override
  State<NamesOfPage> createState() => _NamesOfPageState();
}

class _NamesOfPageState extends State<NamesOfPage> {
  final Box _namesOfSettingsBox = Hive.box(AppConstantKeys.keyNamesOfSettingsBox);
  final PageController _pageController = PageController();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<NamesOfState>(
      create: (_) => NamesOfState(
        _namesOfSettingsBox,
        NamesOfRepositoryImpl(NamesOfDatabaseHelper.instance),
      ),
      child: Selector<NamesOfState, NamesOfViewData>(
        selector: (_, state) => (
          isLoading: state.isLoading,
          error: state.error,
          allNames: state.names,
          names: state.namesByClarification,
          ayahs: state.ayahsByClarification,
          clarifications: state.clarifications,
        ),
        builder: (context, data, _) {
          if (data.isLoading) {
            return Scaffold(
              appBar: AppBar(
                titleSpacing: 0,
                title: const Text(AppStrings.namesOf),
              ),
              body: const Center(child: CircularProgressIndicator()),
            );
          }
          if (data.error != null) {
            return Scaffold(
              appBar: AppBar(
                titleSpacing: 0,
                title: const Text(AppStrings.namesOf),
              ),
              body: Center(child: Text('${data.error}')),
            );
          }
          return Scaffold(
            appBar: AppBar(
              titleSpacing: 0,
              title: const Text(AppStrings.namesOf),
              actions: [
                IconButton.filledTonal(
                  onPressed: () {
                    final state = context.read<NamesOfState>();
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      useSafeArea: true,
                      builder: (_) => ChangeNotifierProvider.value(
                        value: state,
                        child: AllNamesOfList(allNames: data.allNames),
                      ),
                    );
                  },
                  tooltip: AppStrings.namesOf,
                  icon: const Icon(Icons.format_list_numbered_rtl_rounded),
                ),
                Builder(
                  builder: (buttonContext) => IconButton.filledTonal(
                    onPressed: () async {
                      // Номер страницы берём в момент нажатия.
                      final index = _pageController.hasClients ? (_pageController.page?.round() ?? 0) : 0;

                      final clarification = data.clarifications[index];
                      final clarificationId = clarification.clarificationId;
                      final ayahs = data.ayahs[clarificationId] ?? const [];
                      final names = data.names[clarificationId]!;

                      final clarificationText = clarification.clarificationContent.replaceAll(RegExp(r'<br\s*/?>'), '\n').replaceAll('</p>', '\n').replaceAll(RegExp(r'<[^>]*>'), '').replaceAll('&nbsp;', ' ').replaceAll(RegExp(r'[ \t]+\n'), '\n').replaceAll(RegExp(r'\n{3,}'), '\n\n').trim();

                      final content = [
                        for (final n in names)
                          [n.nameArabic, n.nameTranscription, n.nameTranslation].map((s) => s.trim()).where((s) => s.isNotEmpty).join('\n'),
                        for (final a in ayahs)
                          [a.ayahArabic, a.ayahTranslation, a.ayahSource].map((s) => s.trim()).where((s) => s.isNotEmpty).join('\n'),
                        if (clarificationText.isNotEmpty) clarificationText,
                      ].join('\n\n');

                      final box = buttonContext.findRenderObject() as RenderBox?;

                      await SharePlus.instance.share(
                        ShareParams(
                          text: content,
                          sharePositionOrigin: box != null ? box.localToGlobal(Offset.zero) & box.size : null,
                        ),
                      );
                    },
                    tooltip: AppStrings.share,
                    icon: const Icon(Icons.ios_share_rounded),
                  ),
                ),
                IconButton.filledTonal(
                  onPressed: () {
                    // Шторка открывается в корневом Navigator, вне MultiProvider страницы,
                    // поэтому состояние передаём в неё явно.
                    final settings = context.read<NamesOfState>();
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      builder: (_) => ChangeNotifierProvider.value(
                        value: settings,
                        child: const NamesOfSettingsSheet(),
                      ),
                    );
                  },
                  tooltip: AppStrings.settings,
                  icon: const Icon(Icons.settings_rounded),
                ),
              ],
            ),
            body: NamesOfPageList(
              pageController: _pageController,
              data: data,
            ),
          );
        },
      ),
    );
  }
}
