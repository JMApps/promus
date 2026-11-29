import 'package:material_ui/material_ui.dart';
import 'package:promus/core/constants/app_strings.dart';
import 'package:provider/provider.dart';

import '../states/fortress_settings_state.dart';
import 'fortress_settings_sheet.dart';


class FortressSettingsButton extends StatelessWidget {
  const FortressSettingsButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton.filledTonal(
      onPressed: () {
        // Шторка открывается в корневом Navigator, вне MultiProvider страницы,
        // поэтому состояние передаём в неё явно.
        final settings = context.read<FortressSettingsState>();
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          builder: (_) => ChangeNotifierProvider.value(
            value: settings,
            child: const FortressSettingsSheet(),
          ),
        );
      },
      tooltip: AppStrings.settings,
      icon: const Icon(Icons.settings_rounded),
    );
  }
}