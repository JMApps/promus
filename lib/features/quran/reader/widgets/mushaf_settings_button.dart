import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_strings.dart';
import '../states/mushaf_settings_state.dart';
import 'mushaf_settings_sheet.dart';

class MushafSettingsButton extends StatelessWidget {
  const MushafSettingsButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton.filledTonal(
      onPressed: () {
        // Шторка открывается в корневом Navigator, вне MultiProvider страницы,
        // поэтому состояние передаём в неё явно.
        final settings = context.read<MushafSettingsState>();
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          builder: (_) => ChangeNotifierProvider.value(
            value: settings,
            child: const MushafSettingsSheet(),
          ),
        );
      },
      tooltip: AppStrings.settings,
      icon: const Icon(Icons.settings_rounded),
    );
  }
}