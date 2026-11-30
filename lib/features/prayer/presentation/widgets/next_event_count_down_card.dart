import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_paddings.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../state/prayer_state.dart';

class NextEventCountdownCard extends StatelessWidget {
  const NextEventCountdownCard({super.key});

  @override
  Widget build(BuildContext context) {
    final (:current, :progress, :name, :time, :timeLeft) = context.select<PrayerState, ({int current, double progress, String name, String time, String timeLeft})>((s) => s.nightTimeline);    const eventLabels = AppStrings.nightTimelineLabels;
    final appColors = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: AppPaddings.medium,
        child: Column(
          crossAxisAlignment: .stretch,
          children: [
            const Text(AppStrings.nextEvent),
            Row(
              crossAxisAlignment: .end,
              children: [
                Expanded(
                  child: Text(
                    name,
                    maxLines: 1,
                    overflow: .ellipsis,
                    style: AppTextStyles.medium.copyWith(
                      fontSize: 21.0,
                      fontWeight: .bold,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.small),
                Column(
                  crossAxisAlignment: .end,
                  children: [
                    Text(
                      time,
                      style: AppTextStyles.medium.copyWith(
                        color: appColors.secondary,
                        fontWeight: .bold,
                      ),
                    ),
                    Text(
                      '–$timeLeft',
                      style: AppTextStyles.small,
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.small),
            Row(
              spacing: AppSpacing.small,
              children: [
                for (final (i, value) in [
                  for (var i = 0; i < eventLabels.length; i++)
                    (i, (progress * eventLabels.length - i).clamp(0.0, 1.0)),
                ])
                  Expanded(
                    child: Stack(
                      alignment: .center,
                      children: [
                        LinearProgressIndicator(
                          value: value,
                          minHeight: 28,
                          color: i == current ? appColors.tertiary : appColors.primary,
                          borderRadius: AppRadius.medium,
                          backgroundColor: appColors.primary.withValues(
                            alpha: 0.15,
                          ),
                        ),
                        Icon(
                          AppStrings.nightTimelineIcons[i],
                          size: AppSpacing.medium * 1.25,
                          color: i < current ? appColors.primaryContainer : i == current ? (value < 0.5 ? appColors.onSurface : appColors.tertiaryContainer) : appColors.onSurface,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
