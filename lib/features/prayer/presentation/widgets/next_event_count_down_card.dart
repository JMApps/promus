import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_paddings.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_shapes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../state/prayer_state.dart';
import '../lists/day_events_sheet.dart';

class NextEventCountdownCard extends StatelessWidget {
  const NextEventCountdownCard({super.key});

  @override
  Widget build(BuildContext context) {
    final (:current, :progress, :name, :startTime, :time, :timeLeft) = context.select<PrayerState, ({int current, double progress, String name, String startTime, String time, String timeLeft})>((s) => s.nightTimeline);
    const eventLabels = AppStrings.nightTimelineLabels;
    const eventIcons = AppStrings.nightTimelineIcons;
    final appColors = Theme.of(context).colorScheme;
    final mutedColor = appColors.onSurfaceVariant;
    return Card(
      shape: AppShapes.medium,
      clipBehavior: .antiAlias,
      child: InkWell(
        child: Padding(
          padding: AppPaddings.medium,
          child: Column(
            crossAxisAlignment: .stretch,
            children: [
              Row(
                spacing: AppSpacing.medium,
                children: [
                  Expanded(
                    child: TextButton.icon(
                      onPressed: null,
                      style: TextButton.styleFrom(
                        padding: .zero,
                        minimumSize: .zero,
                        tapTargetSize: .shrinkWrap,
                        alignment: .centerLeft,
                        disabledForegroundColor: appColors.primary,
                      ),
                      label: Text(
                        eventLabels[current],
                        style: AppTextStyles.medium.copyWith(
                          color: appColors.primary,
                        ),
                        maxLines: 1,
                        overflow: .ellipsis,
                      ),
                      icon: Icon(
                        Icons.radio_button_checked,
                        color: appColors.primary,
                      ),
                      iconAlignment: .start,
                    ),
                  ),
                  Text(
                    startTime,
                    style: TextStyle(
                      color: appColors.primary,
                      fontSize: AppSpacing.medium,
                      fontWeight: .bold,
                    ),
                  ),
                ],
              ),
              Row(
                spacing: AppSpacing.medium,
                children: [
                  Expanded(
                    child: TextButton.icon(
                      onPressed: () => DayEventsSheet.show(context),
                      style: TextButton.styleFrom(
                        padding: .zero,
                        minimumSize: .zero,
                        tapTargetSize: .shrinkWrap,
                        alignment: .centerLeft,
                        disabledForegroundColor: appColors.tertiary,
                      ),
                      label: Text(
                        name,
                        style: AppTextStyles.medium.copyWith(
                          color: appColors.tertiary,
                          decoration: .underline,
                        ),
                        maxLines: 1,
                        overflow: .ellipsis,
                      ),
                      icon: Icon(
                        Icons.arrow_forward_rounded,
                        color: appColors.tertiary,
                      ),
                      iconAlignment: .start,
                    ),
                  ),
                  Text(
                    '-$timeLeft',
                    style: TextStyle(
                      color: appColors.tertiary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.medium),
              Row(
                spacing: AppSpacing.small,
                children: [
                  for (var i = 0; i < eventLabels.length; i++)
                    Expanded(
                      child: Column(
                        spacing: AppSpacing.small,
                        children: [
                          Tooltip(
                            message: '${eventLabels[i]}\n${context.read<PrayerState>().nightTimelineTimes[i]}',
                            textAlign: .center,
                            child: Icon(
                              eventIcons[i],
                              color: i == current ? appColors.tertiary : i < current ? appColors.primary : mutedColor.withValues(alpha: 0.4),
                            ),
                          ),
                          LinearProgressIndicator(
                            value: (progress * eventLabels.length - i).clamp(0.0, 1.0),
                            minHeight: 5,
                            borderRadius: AppRadius.medium,
                            color: i == current ? appColors.tertiary : appColors.primary,
                            backgroundColor: appColors.primary.withValues(alpha: 0.12),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
