import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:promus/core/theme/app_spacing.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_paddings.dart';
import '../../../../core/theme/app_shapes.dart';
import '../../surah/states/surah_name_state.dart';
import '../../tafseer/presentation/state/tafseer_state.dart';
import '../../tafseer/presentation/widgets/tafseer_sheet.dart';
import '../states/mushaf_selection_state.dart';
import '../states/mushaf_settings_state.dart';
import 'ayah_popup_layout.dart';
import 'translation_sheet.dart';

class AyahPopup extends StatelessWidget {
  const AyahPopup({super.key});

  @override
  Widget build(BuildContext context) {
    final appColors = Theme.of(context).colorScheme;
    final selection = context.watch<MushafSelectionState>();
    final ayah = selection.selected;
    final anchor = selection.anchor;
    if (ayah == null || anchor == null) return const SizedBox.shrink();

    final (showKuliev, showAbuAdel) = context.select<MushafSettingsState, (bool, bool)>(
          (s) => (s.showTranslationKuliev, s.showTranslationAbuAdel),
    );
    final verseKey = '${ayah.glyphSurahNumber}:${ayah.glyphAyahNumber}';
    final source = context.select<SurahNameState, String?>(
      (s) => s.surahByVerseKey(
        AppStrings.surah,
        verseKey,
        AppStrings.ayah.toLowerCase(),
      ),
    );
    final wholeAyah = [
      ayah.arabicAyah,
      if (showKuliev)
        '${showAbuAdel ? '[${AppStrings.kuliev}]\n' : ''}${ayah.translationKuliev ?? ''}',
      if (showAbuAdel)
        '${showKuliev ? '[${AppStrings.abuAdel}]\n' : ''}${ayah.translationAbuAdel ?? ''}',
    ].nonNulls.join('\n\n');
    final text = '$wholeAyah\n\n${source ?? verseKey}';

    return Positioned.fill(
      child: CustomSingleChildLayout(
        delegate: AyahPopupLayout(
          anchor: anchor,
          topLimit: MediaQuery.paddingOf(context).top + kToolbarHeight,
        ),
        child: Card(
          margin: .zero,
          elevation: 5,
          shape: AppShapes.medium,
          child: Padding(
            padding: AppPaddings.hrSmall,
            child: Row(
              mainAxisSize: .min,
              children: [
                Card(
                  elevation: 0,
                  color: appColors.inversePrimary.withAlpha(125),
                  shape: AppShapes.medium,
                  child: Padding(
                    padding: AppPaddings.small,
                    child: Text(verseKey),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.language_rounded),
                  tooltip: AppStrings.translation,
                  visualDensity: .comfortable,
                  onPressed: () {
                    unawaited(
                      showModalBottomSheet<void>(
                        context: context,
                        isScrollControlled: true,
                        useSafeArea: true,
                        builder: (_) => TranslationSheet(
                          verseKey: verseKey,
                          kuliev: ayah.translationKuliev,
                          abuAdel: ayah.translationAbuAdel,
                        ),
                      ),
                    );
                  },
                ),
                if (ayah.tafseerKey != null) ...[
                  IconButton(
                    icon: const Icon(Icons.auto_stories_outlined),
                    tooltip: AppStrings.tafseerAsSaadi,
                    visualDensity: .comfortable,
                    onPressed: () async {
                      final tafseerState = context.read<TafseerState>();
                      unawaited(tafseerState.loadTafseer(tafseerKey: ayah.tafseerKey!));
                      showModalBottomSheet<void>(
                        context: context,
                        useSafeArea: true,
                        isScrollControlled: true,
                        builder: (_) => ChangeNotifierProvider.value(
                          value: tafseerState,
                          child: TafseerSheet(
                            verseKey: verseKey,
                            tafseerTextSize: 22.0,
                          ),
                        ),
                      );
                    },
                  ),
                ],
                IconButton(
                  icon: const Icon(Icons.copy_rounded),
                  tooltip: AppStrings.copy,
                  visualDensity: .comfortable,
                  onPressed: () async {
                    selection.clear();
                    await Clipboard.setData(ClipboardData(text: text));
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.ios_share),
                  tooltip: AppStrings.share,
                  onPressed: () {
                    selection.clear();
                    unawaited(
                      SharePlus.instance.share(
                        ShareParams(text: text, sharePositionOrigin: anchor),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
