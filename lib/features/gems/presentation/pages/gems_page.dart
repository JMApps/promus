import 'package:hive_ce/hive_ce.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_constant_keys.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/database/gems_database_helper.dart';
import '../../data/repositories/citation_repository_impl.dart';
import '../lists/gems_list.dart';
import '../lists/gems_page_list.dart';
import '../states/gems_state.dart';
import '../widgets/gems_view_data.dart';

class GemsPage extends StatefulWidget {
  const GemsPage({super.key});

  @override
  State<GemsPage> createState() => _GemsPageState();
}

class _GemsPageState extends State<GemsPage> {
  final Box _gemsSettingsBox = Hive.box(AppConstantKeys.keyGemsSettingsBox);
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => GemsState(
        _gemsSettingsBox,
        CitationRepositoryImpl(GemsDatabaseHelper.instance),
      ),
      child: Selector<GemsState, GemsViewData>(
        selector: (_, state) => (
          isLoading: state.isLoading,
          error: state.error,
          citations: state.citations,
          pageMode: state.pageMode,
          lastGemPage: state.lastGemPage,
        ),
        builder: (context, data, _) {
          if (data.isLoading) {
            return Scaffold(
              appBar: AppBar(
                titleSpacing: 0,
                title: const Text(AppStrings.gemsTarifi),
              ),
              body: const Center(child: CircularProgressIndicator()),
            );
          }
          if (data.error != null) {
            return Scaffold(
              appBar: AppBar(
                titleSpacing: 0,
                title: const Text(AppStrings.gemsTarifi),
              ),
              body: Center(child: Text('${data.error}')),
            );
          }
          return data.pageMode ? GemsPageList(
            citations: data.citations,
            initialPage: data.lastGemPage,
          ) : GemsList(
            citations: data.citations,
          );
        },
      ),
    );
  }
}
