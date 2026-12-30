import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_constant_values.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_paddings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../states/sfq_state.dart';
import 'sfq_text_size_slider.dart';
import 'sfq_translation_switch_tile.dart';

/// Шторка настроек чтения Мольбы из Корана.
class SFQSettingsSheet extends StatelessWidget {
  const SFQSettingsSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SFQState>();
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    return SingleChildScrollView(
      padding: AppPaddings.withoutTopMedium.copyWith(bottom: Platform.isAndroid ? bottomPadding : 0),
      child: Column(
        mainAxisSize: .min,
        crossAxisAlignment: .stretch,
        spacing: AppSpacing.medium,
        children: [
          SFQTranslationSwitchTile(
            title: AppStrings.showTranslation,
            value: settings.showTranslation,
            onChanged: settings.setShowTranslation,
          ),
          const Divider(height: 0),
          SFQTextSizeSlider(
            title: AppStrings.arabicTextSize,
            value: settings.arabicSize,
            min: AppConstantValues.minArabicSize,
            max: AppConstantValues.maxArabicSize,
            onChanged: settings.setArabicSize,
          ),
          const Divider(height: 0),
          SFQTextSizeSlider(
            title: AppStrings.translationTextSize,
            value: settings.translationSize,
            min: AppConstantValues.minTranslationSize,
            max: AppConstantValues.maxTranslationSize,
            onChanged: settings.showTranslation ? settings.setTranslationSize : null,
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
