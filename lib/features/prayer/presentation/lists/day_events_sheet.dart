import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_paddings.dart';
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
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    const labels = AppStrings.nightTimelineLabels;
    const icons = AppStrings.nightTimelineIcons;
    return Selector<PrayerState, (int, List<String>)>(
      selector: (_, s) => (s.nightTimeline.current, s.nightTimelineTimes),
      shouldRebuild: (a, b) => a.$1 != b.$1 || !listEquals(a.$2, b.$2),
      builder: (context, data, _) {
        final (current, times) = data;
        return ListView.separated(
          padding: AppPaddings.withoutTopSmall.copyWith(bottom: Platform.isAndroid ? bottomPadding + AppSpacing.small : AppSpacing.small),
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
      },
    );
  }
}