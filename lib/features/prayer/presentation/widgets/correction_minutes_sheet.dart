import 'dart:async';
import 'dart:io';

import 'package:adhan/adhan.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_prayer_keys.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_paddings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../other/widgets/main_gradient_text.dart';
import '../../state/prayer_state.dart';
import 'prayer_correct_tile.dart';

class CorrectionMinutesSheet extends StatelessWidget {
  const CorrectionMinutesSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final times = context.select<PrayerState, PrayerTimes>((s) => s.prayerTimes);
    final adjustments = context.select<PrayerState, (int, int, int, int, int, int)>(
      (s) => (
        s.fajrAdjustment,
        s.sunriseAdjustment,
        s.dhuhrAdjustment,
        s.asrAdjustment,
        s.maghribAdjustment,
        s.ishaAdjustment,
      ),
    );
    final hasAdjustments = adjustments != (0, 0, 0, 0, 0, 0);
    final state = context.read<PrayerState>();

    final rows = <({String name, DateTime time, int minutes, ValueChanged<int> onChanged})>[
      (
        name: AppStrings.prayerFajr,
        time: times.fajr,
        minutes: adjustments.$1,
        onChanged: (v) => state.fajrAdjustment = v,
      ),
      (
        name: AppStrings.sunrise,
        time: times.sunrise,
        minutes: adjustments.$2,
        onChanged: (v) => state.sunriseAdjustment = v,
      ),
      (
        name: AppStrings.prayerDhuhr,
        time: times.dhuhr,
        minutes: adjustments.$3,
        onChanged: (v) => state.dhuhrAdjustment = v,
      ),
      (
        name: AppStrings.prayerAsr,
        time: times.asr,
        minutes: adjustments.$4,
        onChanged: (v) => state.asrAdjustment = v,
      ),
      (
        name: AppStrings.prayerMaghrib,
        time: times.maghrib,
        minutes: adjustments.$5,
        onChanged: (v) => state.maghribAdjustment = v,
      ),
      (
        name: AppStrings.prayerIsha,
        time: times.isha,
        minutes: adjustments.$6,
        onChanged: (v) => state.ishaAdjustment = v,
      ),
    ];

    return SingleChildScrollView(
      padding: AppPaddings.withoutTopSmall.copyWith(bottom: Platform.isAndroid ? bottomPadding : 0),
      child: Column(
        mainAxisSize: .min,
        crossAxisAlignment: .stretch,
        spacing: AppSpacing.medium,
        children: [
          const MainGradientText(text: AppStrings.correctionMinutes),
          for (final r in rows)
            PrayerCorrectTile(
              label: '${r.name}\n${state.formatTime(r.time)}',
              minutes: r.minutes,
              decrementPressed: r.minutes > -AppPrayerKeys.maxAdjustmentMinutes ? () => r.onChanged(r.minutes - 1) : null,
              incrementPressed: r.minutes < AppPrayerKeys.maxAdjustmentMinutes ? () => r.onChanged(r.minutes + 1) : null,
            ),
          OutlinedButton(
            onPressed: hasAdjustments ? () => unawaited(state.resetAdjustments()) : null,
            child: const Text(
              AppStrings.labelDefault,
              style: AppTextStyles.medium,
            ),
          ),
          const SizedBox(),
        ],
      ),
    );
  }
}
