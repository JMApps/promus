import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_paddings.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_shapes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../state/prayer_state.dart';

class NextEventCountdownCard extends StatelessWidget {
  const NextEventCountdownCard({super.key});

  @override
  Widget build(BuildContext context) {
    final (:current, :progress, :name, :time, :timeLeft) = context.select<PrayerState, ({int current, double progress, String name, String time, String timeLeft})>((s) => s.nightTimeline);

    const eventLabels = AppStrings.nightTimelineLabels;
    const eventIcons = AppStrings.nightTimelineIcons;
    final appColors = Theme.of(context).colorScheme;
    final mutedColor = appColors.onSurfaceVariant;

    return Card(
      shape: AppShapes.medium,
      child: Padding(
        padding: AppPaddings.medium,
        child: Column(
          crossAxisAlignment: .stretch,
          children: [
            Row(
              crossAxisAlignment: .start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: .start,
                    children: [
                      Text(
                        AppStrings.nextEvent.toUpperCase(),
                        style: AppTextStyles.small.copyWith(
                          color: mutedColor,
                          fontSize: 11.0,
                          fontWeight: .w600,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        name,
                        maxLines: 2,
                        overflow: .ellipsis,
                        style: AppTextStyles.medium.copyWith(
                          fontSize: 22.0,
                          fontWeight: .w700,
                          height: 1.15,
                          letterSpacing: -0.2,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.medium),
                Column(
                  crossAxisAlignment: .end,
                  children: [
                    Text(
                      '-$timeLeft',
                      style: AppTextStyles.small.copyWith(
                        color: mutedColor,
                        letterSpacing: 0.4,
                      ),
                    ),
                    Text(
                      time,
                      style: AppTextStyles.medium.copyWith(
                        fontSize: 34.0,
                        height: 1.0,
                        letterSpacing: -0.5,
                        color: appColors.tertiary,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.small),
            const Divider(),
            Row(
              spacing: AppSpacing.small,
              children: [
                for (var i = 0; i < eventLabels.length; i++)
                  Expanded(
                    child: Column(
                      spacing: 8,
                      children: [
                        Icon(
                          eventIcons[i],
                          color: i == current ? appColors.tertiary : i < current ? appColors.primary : mutedColor.withValues(alpha: 0.4),
                        ),
                        LinearProgressIndicator(
                          value: (progress * eventLabels.length - i).clamp(
                            0.0,
                            1.0,
                          ),
                          minHeight: 6,
                          borderRadius: AppRadius.medium,
                          color: i == current ? appColors.tertiary : appColors.primary,
                          backgroundColor: appColors.primary.withValues(
                            alpha: 0.12,
                          ),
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
