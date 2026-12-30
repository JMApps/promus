import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_constant_values.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_paddings.dart';
import '../../../../core/theme/app_shapes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../states/fortress_settings_state.dart';

/// Шторка настроек чтения мусхафа.
class FortressSettingsSheet extends StatelessWidget {
  const FortressSettingsSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<FortressSettingsState>();
    final appColors = Theme.of(context).colorScheme;
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    return SingleChildScrollView(
      padding: AppPaddings.withoutTopMedium.copyWith(bottom: Platform.isAndroid ? bottomPadding : 0),
      child: Column(
        mainAxisSize: .min,
        crossAxisAlignment: .stretch,
        spacing: AppSpacing.medium,
        children: [
          SwitchListTile(
            contentPadding: AppPaddings.hrSmall,
            shape: AppShapes.small,
            visualDensity: .compact,
            title: const Text(
              AppStrings.showTranscription,
              style: AppTextStyles.medium,
            ),
            value: settings.showTranscription,
            onChanged: settings.setShowTranscription,
          ),
          const Divider(height: 0),
          Row(
            children: [
              const Expanded(
                child: Text(
                  AppStrings.arabicTextSize,
                  style: AppTextStyles.medium,
                ),
              ),
              Text(
                '${settings.arabicSize.round()}',
                style: AppTextStyles.medium.copyWith(
                    color: appColors.primary,
                    fontWeight: .bold
                ),
              ),
            ],
          ),
          Slider(
            padding: AppPaddings.hrSmall,
            value: settings.arabicSize,
            min: AppConstantValues.minArabicSize,
            max: AppConstantValues.maxArabicSize,
            divisions: (AppConstantValues.maxArabicSize - AppConstantValues.minArabicSize).round(),
            onChanged: settings.setArabicSize,
          ),
          const Divider(height: 0),
          Row(
            children: [
              const Expanded(
                child: Text(
                  AppStrings.translationTextSize,
                  style: AppTextStyles.medium,
                ),
              ),
              Text(
                '${settings.translationSize.round()}',
                style: AppTextStyles.medium.copyWith(
                    color: appColors.primary,
                    fontWeight: .bold
                ),
              ),
            ],
          ),
          Slider(
            padding: AppPaddings.hrSmall,
            value: settings.translationSize,
            min: AppConstantValues.minTranslationSize,
            max: AppConstantValues.maxTranslationSize,
            divisions: (AppConstantValues.maxTranslationSize - AppConstantValues.minTranslationSize).round(),
            onChanged: settings.setTranslationSize,
          ),
          const Divider(height: 0),
          OutlinedButton(
            onPressed: settings.isDefault ? null : settings.reset,
            child: const Text(
              AppStrings.reset,
              style: AppTextStyles.medium,
            ),
          ),
          const SizedBox(),
        ],
      ),
    );
  }
}
