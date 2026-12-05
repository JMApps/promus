import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../state/prayer_state.dart';
import '../items/day_event_item.dart';

class DayEventsSheet extends StatelessWidget {
  const DayEventsSheet({super.key});

  static Future<void> show(BuildContext context) => showModalBottomSheet(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => const DayEventsSheet(),
  );

  @override
  Widget build(BuildContext context) {
    final state = context.watch<PrayerState>();
    final current = state.nightTimeline.current;
    final times = state.nightTimelineTimes;
    const labels = AppStrings.nightTimelineLabels;
    const icons = AppStrings.nightTimelineIcons;

    return ListView.separated(
      padding: .only(
        left: AppSpacing.small,
        bottom: MediaQuery.paddingOf(context).bottom,
        right: AppSpacing.small,
      ),
      shrinkWrap: true,
      itemCount: labels.length,
      separatorBuilder: (_, _) => const Divider(
        indent: AppSpacing.medium,
        endIndent: AppSpacing.medium,
      ),
      itemBuilder: (_, i) => DayEventItem(
        icon: icons[i],
        title: labels[i],
        time: times[i],
        isCurrent: i == current,
        isPast: i < current,
      ),
    );
  }
}