import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_constant_values.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_paddings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../states/mushaf_settings_state.dart';
import 'mushaf_text_size_slider.dart';
import 'translation_switch_tile.dart';

/// Шторка настроек чтения мусхафа.
class MushafSettingsSheet extends StatelessWidget {
  const MushafSettingsSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final settings = context.watch<MushafSettingsState>();
    final hasTranslation = settings.showTranslationKuliev || settings.showTranslationAbuAdel;
    return SingleChildScrollView(
      padding: AppPaddings.withoutTopMedium.copyWith(bottom: Platform.isAndroid ? bottomPadding : 0),
      child: Column(
        mainAxisSize: .min,
        crossAxisAlignment: .stretch,
        spacing: AppSpacing.medium,
        children: [
          TranslationSwitchTile(
            title: AppStrings.showTranslationKuliev,
            value: settings.showTranslationKuliev,
            onChanged: settings.setShowTranslationKuliev,
          ),
          const Divider(height: 0),
          TranslationSwitchTile(
            title: AppStrings.showTranslationAbuAdel,
            value: settings.showTranslationAbuAdel,
            onChanged: settings.setShowTranslationAbuAdel,
          ),
          const Divider(height: 0),
          MushafTextSizeSlider(
            title: AppStrings.arabicTextSize,
            value: settings.arabicSize,
            min: AppConstantValues.minArabicSize,
            max: AppConstantValues.maxArabicSize,
            onChanged: settings.setArabicSize,
          ),
          const Divider(height: 0),
          MushafTextSizeSlider(
            title: AppStrings.translationTextSize,
            value: settings.translationSize,
            min: AppConstantValues.minTranslationSize,
            max: AppConstantValues.maxTranslationSize,
            onChanged: hasTranslation ? settings.setTranslationSize : null,
          ),
          const Divider(height: 0),
          OutlinedButton(
            onPressed: settings.isDefault ? null : settings.reset,
            child: const Text(AppStrings.reset, style: AppTextStyles.medium),
          ),
          const SizedBox(),
        ],
      ),
    );
  }
}
