import 'package:hive_ce/hive.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_constant_keys.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/database/sfq_database_helper.dart';
import '../../../../core/theme/app_paddings.dart';
import '../../data/repositories/sfq_repository_impl.dart';
import '../states/sfq_state.dart';
import 'sfq_list_page.dart';
import 'sfq_page_list_page.dart';

class SFQPage extends StatelessWidget {
  const SFQPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => SFQState(
        SFQRepositoryImpl(SFQDatabaseHelper.instance),
        Hive.box(AppConstantKeys.keySFQSettingsBox),
      ),
      builder: (context, _) {
        final (isLoading, error, supplications, pageMode) = context.select(
              (SFQState s) => (s.isLoading, s.error, s.allSupplications, s.pageMode),
        );

        return switch ((isLoading, error)) {
          (true, _) => const Scaffold(
            body: Center(child: CircularProgressIndicator.adaptive()),
          ),
          (false, final e?) => Scaffold(
            appBar: AppBar(title: const Text(AppStrings.sfQ)),
            body: Padding(
              padding: AppPaddings.medium,
              child: Center(
                child: Text(
                  '$e',
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            ),
          ),
          (false, null) => pageMode ? SFQPageListPage(allSupplications: supplications) : SFQListPage(allSupplications: supplications),
        };
      },
    );
  }
}