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
    required this.tafseerTextSize,
    required this.buttonColor,
    required this.verseKey,
  });

  final String tafseerKey;
  final double tafseerTextSize;
  final Color buttonColor;
  final String verseKey;

  @override
  Widget build(BuildContext context) {
    final tafseerState = context.read<TafseerState>();
    final appColors = Theme.of(context).colorScheme;
    return IconButton(
      icon: Icon(
        Icons.auto_stories_outlined,
        color: appColors.primary,
      ),
      tooltip: AppStrings.tafseerAsSaadi,
      padding: .zero,
      onPressed: () async {
        unawaited(tafseerState.loadTafseer(tafseerKey: tafseerKey));

        showModalBottomSheet(
          context: context,
          useSafeArea: true,
          isScrollControlled: true,
          builder: (_) => ChangeNotifierProvider.value(
            value: tafseerState,
            child: TafseerSheet(
              verseKey: verseKey,
              tafseerTextSize: tafseerTextSize,
            ),
          ),
        );
      },
    );
  }
}
