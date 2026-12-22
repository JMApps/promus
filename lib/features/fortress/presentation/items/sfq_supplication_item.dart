import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/font_families.dart';
import '../../../../core/theme/app_paddings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../quran/reader/states/mushaf_settings_state.dart';
import '../../domain/entities/sfq_entity.dart';
import '../widgets/sfq_option_card.dart';

class SFQSupplicationItem extends StatelessWidget {
  const SFQSupplicationItem({
    super.key,
    required this.supplicationModel,
    required this.supplicationsLength,
    required this.index,
  });

  final SFQEntity supplicationModel;
  final int supplicationsLength;
  final int index;

  @override
  Widget build(BuildContext context) {
    final appColors = Theme.of(context).colorScheme;
    final (arabicSize, translationSize, showTranscription) = context.select<MushafSettingsState, (double, double, bool)>(
          (s) => (s.arabicSize, s.translationSize, s.showTranslationKuliev),
    );
    return Card(
      margin: AppPaddings.withoutTopSmallBottomMedium,
      color: appColors.surface,
      clipBehavior: .antiAlias,
      child: Center(
        child: SingleChildScrollView(
          padding: AppPaddings.small,
          child: Column(
            children: [
              Text(
                supplicationModel.ayahArabic,
                style: TextStyle(
                  fontSize: arabicSize,
                  fontFamily: FontFamilies.uthmanic,
                  height: 2.25,
                  letterSpacing: 0,
                ),
                textDirection: .rtl,
                textAlign: .center,
              ),
              if (showTranscription) ...[
                const SizedBox(height: AppSpacing.small),
                Text(
                  supplicationModel.ayahTranslation,
                  style: TextStyle(
                    fontSize: translationSize,
                    fontFamily: FontFamilies.ptSans,
                    color: appColors.onSurfaceVariant,
                  ),
                  textAlign: .center,
                ),
              ],
              const SizedBox(height: AppSpacing.medium),
              Text(
                supplicationModel.ayahSource,
                style: TextStyle(
                  fontSize: 12.0,
                  fontFamily: FontFamilies.ptSans,
                  color: appColors.onSurfaceVariant,
                ),
                textAlign: .center,
              ),
              const SizedBox(height: AppSpacing.medium),
              SFQOptionCard(
                sfQModel: supplicationModel,
                sfQLength: supplicationsLength,
                index: index + 1,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
