import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../../core/constants/icon_paths.dart';
import '../../../../prayer/presentation/widgets/main_cupertino_button.dart';
import '../state/tafseer_state.dart';
import 'tafseer_sheet.dart';

class TafseerButton extends StatelessWidget {
  const TafseerButton({
    super.key,
    required this.tafseerKey,
    required this.tafseerTextSize,
    required this.verseKey,
  });

  final String tafseerKey;
  final double tafseerTextSize;
  final String verseKey;

  @override
  Widget build(BuildContext context) {
    final appColors = Theme.of(context).colorScheme;
    final tafseerState = context.read<TafseerState>();

    return MainCupertinoButton(
      iconPath: IconPaths.iconDocs,
      iconColor: appColors.secondaryContainer,
      onPressed: () {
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
