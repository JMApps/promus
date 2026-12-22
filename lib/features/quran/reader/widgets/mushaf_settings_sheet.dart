import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_constant_values.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_paddings.dart';
import '../../../../core/theme/app_shapes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../states/mushaf_settings_state.dart';

/// Шторка настроек чтения мусхафа.
class MushafSettingsSheet extends StatelessWidget {
  const MushafSettingsSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<MushafSettingsState>();
    final appColors = Theme.of(context).colorScheme;

    return SingleChildScrollView(
      padding: AppPaddings.withoutTopMedium,
      child: Column(
        mainAxisSize: .min,
        crossAxisAlignment: .stretch,
        spacing: AppSpacing.small,
        children: [
          SwitchListTile(
            contentPadding: AppPaddings.hrSmall,
            shape: AppShapes.small,
            title: const Text(
              AppStrings.showTranslationKuliev,
              style: AppTextStyles.medium,
            ),
            value: settings.showTranslationKuliev,
            onChanged: settings.setShowTranslationKuliev,
          ),
          const Divider(height: 0),
          SwitchListTile(
            contentPadding: AppPaddings.hrSmall,
            shape: AppShapes.small,
            title: const Text(
              AppStrings.showTranslationAbuAdel,
              style: AppTextStyles.medium,
            ),
            value: settings.showTranslationAbuAdel,
            onChanged: settings.setShowTranslationAbuAdel,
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
              Expanded(
                child: Text(
                  AppStrings.translationTextSize,
                  style: AppTextStyles.medium.copyWith(
                    color: settings.showTranslationKuliev ? null : appColors.onSurface.withAlpha(97),
                  ),
                ),
              ),
              Text(
                '${settings.translationSize.round()}',
                style: AppTextStyles.medium.copyWith(
                  color: settings.showTranslationKuliev ? appColors.primary : appColors.onSurface.withAlpha(97),
                  fontWeight: .bold,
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
            onChanged: settings.showTranslationKuliev && settings.showTranslationAbuAdel ? settings.setTranslationSize : null,
          ),
          const Divider(height: 0),
          OutlinedButton(
            onPressed: settings.isDefault ? null : settings.reset,
            child: const Text(
              AppStrings.reset,
              style: AppTextStyles.medium,
            ),
          ),
        ],
      ),
    );
  }
}
