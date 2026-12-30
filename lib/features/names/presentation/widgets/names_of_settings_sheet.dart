import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_constant_values.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_paddings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../state/names_of_state.dart';

/// Шторка настроек чтения толкования.
class NamesOfSettingsSheet extends StatelessWidget {
  const NamesOfSettingsSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<NamesOfState>();
    final appColors = Theme.of(context).colorScheme;
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    return SingleChildScrollView(
      padding: AppPaddings.withoutTopMedium.copyWith(bottom: Platform.isAndroid ? bottomPadding : AppSpacing.medium),
      child: Column(
        mainAxisSize: .min,
        crossAxisAlignment: .stretch,
        spacing: AppSpacing.medium,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  AppStrings.textSize,
                  style: AppTextStyles.medium,
                ),
              ),
              Text(
                '${settings.textSize.round()}',
                style: AppTextStyles.medium.copyWith(
                    color: appColors.primary,
                    fontWeight: .bold
                ),
              ),
            ],
          ),
          Slider(
            padding: AppPaddings.hrSmall,
            value: settings.textSize,
            min: AppConstantValues.minTranslationSize,
            max: AppConstantValues.maxTranslationSize,
            divisions: (AppConstantValues.maxTranslationSize - AppConstantValues.minTranslationSize).round(),
            onChanged: settings.setTextSize,
          ),
          const SizedBox(),
        ],
      ),
    );
  }
}
