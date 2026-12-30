import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/font_families.dart';
import '../../../../core/theme/app_paddings.dart';
import '../../../../core/theme/app_shapes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/fortress_supplication_entity.dart';
import '../states/fortress_settings_state.dart';
import '../widgets/fortress_counter_button.dart';
import '../widgets/main_html_widget.dart';
import '../widgets/supplication_option_card.dart';

class FortressSupplicationItem extends StatelessWidget {
  const FortressSupplicationItem({
    super.key,
    required this.supplicationModel,
    required this.supplicationsLength,
    required this.index,
  });

  final FortressSupplicationEntity supplicationModel;
  final int supplicationsLength;
  final int index;

  @override
  Widget build(BuildContext context) {
    final appColors = Theme.of(context).colorScheme;
    final (arabicSize, translationSize, showTranscription) = context.select<FortressSettingsState, (double, double, bool)>(
          (s) => (s.arabicSize, s.translationSize, s.showTranscription),
    );
    return Card(
      margin: AppPaddings.withoutTopSmall,
      color: appColors.surface,
      shape: AppShapes.medium,
      child: Center(
        child: SingleChildScrollView(
          padding: AppPaddings.small,
          child: Column(
            children: [
              if (supplicationModel.hasArabic) ...[
                Text(
                  supplicationModel.arabicText!,
                  style: TextStyle(
                    fontSize: arabicSize,
                    fontFamily: FontFamilies.uthmanic,
                    height: 2.25,
                    letterSpacing: 0,
                  ),
                  textDirection: .rtl,
                  textAlign: .center,
                ),
                const SizedBox(height: AppSpacing.small),
              ],
              if (supplicationModel.hasRepeatCount) ...[
                FortressCounterButton(count: supplicationModel.countNumber),
                const SizedBox(height: AppSpacing.small),
              ],
              if (showTranscription && supplicationModel.hasTranscription) ...[
                Text(
                  supplicationModel.transcriptionText!,
                  style: TextStyle(
                    fontSize: translationSize,
                    fontFamily: FontFamilies.ptSans,
                    color: appColors.secondary,
                  ),
                  textAlign: .center,
                ),
                const SizedBox(height: AppSpacing.medium),
              ],
              MainHtmlWidget(
                htmlContent: supplicationModel.translationHtml,
                fontSize: translationSize,
                textAlign: .center,
              ),
              const SizedBox(height: AppSpacing.medium),
              SupplicationOptionCard(
                supplicationModel: supplicationModel,
                supplicationsLength: supplicationsLength,
                index: index + 1,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
