import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_paddings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';

class MushafTextSizeSlider extends StatelessWidget {
  const MushafTextSizeSlider({
    super.key,
    required this.title,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String title;
  final double value;
  final double min;
  final double max;

  /// null — слайдер неактивен.
  final ValueChanged<double>? onChanged;

  @override
  Widget build(BuildContext context) {
    final appColors = Theme.of(context).colorScheme;
    final disabledColor = onChanged == null ? appColors.onSurface.withAlpha(97) : null;

    return Column(
      crossAxisAlignment: .stretch,
      spacing: AppSpacing.small,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: AppTextStyles.medium.copyWith(color: disabledColor),
              ),
            ),
            Text(
              '${value.round()}',
              style: AppTextStyles.medium.copyWith(
                color: disabledColor ?? appColors.primary,
                fontWeight: .bold,
              ),
            ),
          ],
        ),
        Slider(
          padding: AppPaddings.hrSmall,
          value: value,
          min: min,
          max: max,
          divisions: (max - min).round(),
          onChanged: onChanged,
        ),
      ],
    );
  }
}
