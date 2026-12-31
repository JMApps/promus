import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:promus/core/theme/app_radius.dart';
import 'package:promus/core/theme/app_shapes.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/font_families.dart';
import '../../../../core/theme/app_paddings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../ayahs/states/ayah_by_ayah_state.dart';
import '../../domain/entities/ayah_by_ayah_entity.dart';
import '../../reader/states/mushaf_settings_state.dart';
import '../../tafseer/presentation/widgets/tafseer_button.dart';

class RandomAyahBottomSheet extends StatefulWidget {
  const RandomAyahBottomSheet({super.key});

  static Future<void> show(BuildContext context) => showModalBottomSheet(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    builder: (_) => const RandomAyahBottomSheet(),
  );

  @override
  State<RandomAyahBottomSheet> createState() => _RandomAyahBottomSheetState();
}

class _RandomAyahBottomSheetState extends State<RandomAyahBottomSheet> {
  @override
  void initState() {
    super.initState();
    unawaited(context.read<AyahByAyahState>().loadRandomAyah());
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final appColors = Theme.of(context).colorScheme;
    final (arabicSize, translationSize, showTranslationKuliev, showTranslationAbuAdel) = context.select<MushafSettingsState, (double, double, bool, bool)>(
      (s) => (s.arabicSize, s.translationSize, s.showTranslationKuliev, s.showTranslationAbuAdel),
    );
    return Padding(
      padding: AppPaddings.withoutTopMedium.copyWith(
        bottom: Platform.isAndroid ? bottomPadding : AppSpacing.medium,
      ),
      child: Selector<AyahByAyahState, (AyahByAyahEntity?, Object?)>(
        selector: (_, state) => (state.randomAyah, state.randomAyahError),
        builder: (context, data, _) {
          final (ayah, error) = data;

          if (error != null) {
            return const Text(
              AppStrings.errorLoadData,
              textAlign: .center,
            );
          }
          if (ayah == null) {
            return const Center(
              child: CircularProgressIndicator.adaptive(),
            );
          }
          return Column(
            crossAxisAlignment: .stretch,
            mainAxisSize: .min,
            children: [
              Card(
                shape: AppShapes.medium,
                color: appColors.inversePrimary.withAlpha(125),
                elevation: 0,
                child: const Padding(
                  padding: AppPaddings.small,
                  child: Text(
                    AppStrings.randomAyah,
                    style: AppTextStyles.medium,
                    textAlign: .center,
                  ),
                ),
              ),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    key: ValueKey(ayah.verseKey),
                    child: Column(
                      crossAxisAlignment: .start,
                      children: [
                        if (ayah.ayahArabic.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.medium),
                          Align(
                            alignment: .centerRight,
                            child: Text(
                              ayah.ayahArabic,
                              style: TextStyle(
                                fontSize: arabicSize,
                                fontFamily: FontFamilies.uthmanic,
                                height: 2.0,
                                letterSpacing: 0,
                              ),
                              textDirection: .rtl,
                            ),
                          ),
                        ],
                        if (showTranslationKuliev && ayah.translationKuliev != null && ayah.translationKuliev!.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.medium),
                          if (showTranslationKuliev && showTranslationAbuAdel) ...[
                            Text(
                              '[${AppStrings.kuliev}]',
                              style: AppTextStyles.small.copyWith(
                                color: appColors.secondary,
                              ),
                            ),
                          ],
                          Text(
                            ayah.translationKuliev!,
                            style: TextStyle(
                              fontSize: translationSize,
                              fontFamily: FontFamilies.ptSans,
                            ),
                          ),
                        ],
                        if (showTranslationAbuAdel && ayah.translationAbuAdel != null && ayah.translationAbuAdel!.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.medium),
                          if (showTranslationKuliev && showTranslationAbuAdel) ...[
                            Text(
                              '[${AppStrings.abuAdel}]',
                              style: AppTextStyles.small.copyWith(
                                color: appColors.secondary,
                              ),
                            ),
                          ],
                          Text(
                            ayah.translationAbuAdel!,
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
              ),
              const SizedBox(height: AppSpacing.medium),
              Row(
                mainAxisAlignment: .spaceBetween,
                children: [
                  Expanded(
                    child: Container(
                      padding: AppPaddings.small,
                      margin: AppPaddings.hrSmall,
                      decoration: BoxDecoration(
                        borderRadius: AppRadius.small,
                        color: appColors.inversePrimary.withAlpha(125),
                      ),
                      child: Text(
                        ayah.verseKey,
                        textAlign: .center,
                      ),
                    ),
                  ),
                  Visibility(
                    visible: ayah.tafseerKey != null,
                    maintainSize: true,
                    maintainAnimation: true,
                    maintainState: true,
                    child: TafseerButton(
                      tafseerKey: ayah.tafseerKey ?? '',
                      buttonColor: appColors.primary,
                      verseKey: ayah.verseKey,
                    ),
                  ),
                  IconButton.filledTonal(
                    tooltip: AppStrings.share,
                    onPressed: () {
                      final box = context.findRenderObject() as RenderBox?;
                      final origin = box != null ? box.localToGlobal(Offset.zero) & box.size : null;
                      unawaited(
                        SharePlus.instance.share(
                          ShareParams(
                            text: [
                              ayah.ayahArabic,
                              if (showTranslationKuliev)
                                '${showTranslationAbuAdel ? '[${AppStrings.kuliev}]\n' : ''}${ayah.translationKuliev}',
                              if (showTranslationAbuAdel)
                                '${showTranslationKuliev ? '[${AppStrings.abuAdel}]\n' : ''}${ayah.translationAbuAdel}',
                            ].join('\n\n'),
                            sharePositionOrigin: origin,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.ios_share),
                  ),
                  IconButton.filledTonal(
                    tooltip: AppStrings.randomAyah,
                    icon: const Icon(Icons.shuffle_rounded),
                    onPressed: () => unawaited(
                      context.read<AyahByAyahState>().loadRandomAyah(),
                    ),
                  ),
                  IconButton.filledTonal(
                    tooltip: AppStrings.close,
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
