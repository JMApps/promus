import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../../core/constants/font_families.dart';
import '../../../../../core/theme/app_paddings.dart';
import '../../../../../core/theme/app_radius.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../core/constants/app_strings.dart';
import '../../domain/entities/mushaf_page_entity.dart';
import '../../reader/states/mushaf_settings_state.dart';
import '../../tafseer/presentation/widgets/tafseer_button.dart';
import '../widgets/ayah_item_option.dart';

class AyahByAyahItem extends StatelessWidget {
  const AyahByAyahItem({
    super.key,
    required this.row,
    required this.index,
  });

  final MushafPageEntity row;
  final int index;

  @override
  Widget build(BuildContext context) {
    final appColors = Theme.of(context).colorScheme;

    final (arabicSize, translationSize, showTranslationKuliev, showTranslationAbuAdel) = context.select<MushafSettingsState, (double, double, bool, bool)>(
          (s) => (s.arabicSize, s.translationSize, s.showTranslationKuliev, s.showTranslationAbuAdel),
    );

    final surahNumber = row.glyphSurahNumber ?? row.surahNumber;
    final ayahNumber = row.glyphAyahNumber;

    final verseKey = surahNumber != null && ayahNumber != null ? '$surahNumber:$ayahNumber' : '';

    return RepaintBoundary(
      child: GestureDetector(
        onLongPress: () async {
          await showModalBottomSheet(
            context: context,
            builder: (ctx) => AyahItemOption(
              ayahId: row.ayahId!,
              wholeAyah: [
                row.arabicAyah,
                if (showTranslationKuliev)
                  '${showTranslationAbuAdel ? '[${AppStrings.kuliev}]\n' : ''}${row.translationKuliev}',
                if (showTranslationAbuAdel)
                  '${showTranslationKuliev ? '[${AppStrings.abuAdel}]\n' : ''}${row.translationAbuAdel}',
              ].join('\n\n'),
              verseKey: verseKey,
              ayahIndex: index,
            ),
          );
        },
        child: Container(
          padding: AppPaddings.hrSmallVrLarge,
          decoration: const BoxDecoration(
            border: .symmetric(
              horizontal: BorderSide(
                width: 0.25,
                color: Colors.grey,
              ),
            ),
          ),
          child: Column(
            crossAxisAlignment: .start,
            children: [
              Row(
                children: [
                  Container(
                    width: 65,
                    padding: AppPaddings.small,
                    alignment: .center,
                    decoration: BoxDecoration(
                      color: appColors.secondaryContainer.withAlpha(155),
                      borderRadius: AppRadius.small,
                    ),
                    child: Text(verseKey),
                  ),
                  if (row.tafseerKey != null) ...[
                    const SizedBox(width: AppSpacing.medium),
                    Tooltip(
                      message: AppStrings.tafseerAsSaadi,
                      child: TafseerButton(
                        tafseerKey: row.tafseerKey!,
                        tafseerTextSize: translationSize,
                        verseKey: verseKey,
                      ),
                    ),
                  ],
                ],
              ),
              if (row.arabicAyah != null && row.arabicAyah!.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.medium),
                Align(
                  alignment: .centerRight,
                  child: Text(
                    row.arabicAyah!,
                    style: TextStyle(
                      fontSize: arabicSize,
                      fontFamily: FontFamilies.uthmanic,
                      height: 2.25,
                      letterSpacing: 0,
                    ),
                    textDirection: .rtl,
                  ),
                ),
              ],
              if (showTranslationKuliev && row.translationKuliev != null && row.translationKuliev!.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.medium),
                if (showTranslationKuliev && showTranslationAbuAdel) ...[
                  Text(
                    '[${AppStrings.kuliev}]',
                    style: TextStyle(
                      fontSize: 7.0,
                      color: appColors.secondary,
                    ),
                  ),
                ],
                Text(
                  row.translationKuliev!,
                  style: TextStyle(
                    fontSize: translationSize,
                    fontFamily: FontFamilies.ptSans,
                  ),
                ),
              ],
              if (showTranslationAbuAdel && row.translationAbuAdel != null && row.translationAbuAdel!.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.medium),
                if (showTranslationKuliev && showTranslationAbuAdel) ...[
                  Text(
                    '[${AppStrings.abuAdel}]',
                    style: TextStyle(
                      fontSize: 7.0,
                      color: appColors.secondary,
                    ),
                  ),
                ],
                Text(
                  row.translationAbuAdel!,
                  style: TextStyle(
                    fontSize: translationSize,
                    fontFamily: FontFamilies.ptSans,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
