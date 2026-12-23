import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_strings.dart';
import '../states/sfq_state.dart';
import 'sfq_settings_sheet.dart';

class SFQSettingsButton extends StatelessWidget {
  const SFQSettingsButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton.filledTonal(
      onPressed: () {
        final settings = context.read<SFQState>();
        // Шторка — отдельный маршрут Navigator, она не видит провайдер страницы,
        // поэтому передаём состояние в неё явно.
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          builder: (_) => ChangeNotifierProvider.value(
            value: settings,
            child: const SFQSettingsSheet(),
          ),
        );
      },
      tooltip: AppStrings.settings,
      icon: const Icon(Icons.settings_rounded),
    );
  }
}