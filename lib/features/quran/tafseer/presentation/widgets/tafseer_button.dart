import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../../core/constants/app_strings.dart';
import '../state/tafseer_state.dart';
import 'tafseer_sheet.dart';

class TafseerButton extends StatelessWidget {
  const TafseerButton({
    super.key,
    required this.tafseerKey,
    required this.buttonColor,
    required this.verseKey,
  });

  final String tafseerKey;
  final Color buttonColor;
  final String verseKey;

  @override
  Widget build(BuildContext context) {
    return IconButton.filledTonal(
      icon: const Icon(Icons.auto_stories_outlined),
      tooltip: AppStrings.tafseerAsSaadi,
      padding: .zero,
      onPressed: () async {
        unawaited(context.read<TafseerState>().loadTafseer(tafseerKey: tafseerKey));

        showModalBottomSheet(
          context: context,
          useSafeArea: true,
          isScrollControlled: true,
          builder: (_) => TafseerSheet(verseKey: verseKey),
        );
      },
    );
  }
}
