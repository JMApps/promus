import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import 'mushaf_settings_sheet.dart';

class MushafSettingsButton extends StatelessWidget {
  const MushafSettingsButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton.filledTonal(
      onPressed: () {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          builder: (_) => const MushafSettingsSheet(),
        );
      },
      tooltip: AppStrings.settings,
      icon: const Icon(Icons.settings_rounded),
    );
  }
}