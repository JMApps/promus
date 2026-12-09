import 'package:hive_ce/hive.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_constant_keys.dart';
import '../../../../core/database/service/sfq_database_helper.dart';
import '../../../quran/reader/states/mushaf_settings_state.dart';
import '../../data/repositories/sfq_repository_impl.dart';
import '../states/sfq_state.dart';
import 'sfq_view.dart';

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
      child: const SFQView(),
    );
  }
}
