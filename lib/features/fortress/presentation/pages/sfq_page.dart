import 'package:hive_ce/hive.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_constant_keys.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/database/service/sfq_database_helper.dart';
import '../../../../core/theme/app_paddings.dart';
import '../../../quran/reader/states/mushaf_settings_state.dart';
import '../../data/repositories/sfq_repository_impl.dart';
import '../../domain/entities/sfq_entity.dart';
import '../states/sfq_state.dart';
import 'sfq_list_page.dart';
import 'sfq_page_list_page.dart';

class SFQPage extends StatefulWidget {
  const SFQPage({super.key});

  @override
  State<SFQPage> createState() => _SFQPageState();
}

class _SFQPageState extends State<SFQPage> {
  final _mushafSettingsBox = Hive.box(AppConstantKeys.keyMushafSettingsBox);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => SFQState(
            SFQRepositoryImpl(SFQDatabaseHelper.instance),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => MushafSettingsState(_mushafSettingsBox),
        ),
      ],
      child: Builder(
        builder: (context) {
          final appColors = Theme.of(context).colorScheme;
          final isLoading = context.select<SFQState, bool>((s) => s.isLoading);
          final error = context.select<SFQState, Object?>((s) => s.error);
          final allSupplications = context.select<SFQState, List<SFQEntity>?>(
                (s) => s.allSupplications,
          );
          final pageMode = context.select<MushafSettingsState, bool>(
                (s) => s.pageMode,
          );
          return switch ((isLoading, allSupplications, error)) {
            (true, _, _) || (_, null, null) => const Scaffold(
              body: Center(child: CircularProgressIndicator.adaptive()),
            ),
            (_, null, final e?) => Scaffold(
              appBar: AppBar(title: const Text(AppStrings.sfQ)),
              body: Padding(
                padding: AppPaddings.medium,
                child: Center(
                  child: Text('$e', style: TextStyle(color: appColors.error)),
                ),
              ),
            ),
            (_, final list?, _) => pageMode ? SFQPageListPage(allSupplications: list) : SFQListPage(allSupplications: list),
          };
        },
      ),
    );
  }
}