import 'package:adhan/adhan.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_stepper/easy_stepper.dart';
import 'package:flutter/material.dart' as fm;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/font_families.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../state/prayer_state.dart';

class PrayerTimesStepper extends StatelessWidget {
  const PrayerTimesStepper({super.key});

  @override
  Widget build(BuildContext context) {
    final (:times, :step, use24: _) = context.select<PrayerState, ({PrayerTimes times, int step, bool use24})>(
          (s) => (
            times: s.prayerTimes,
            step: s.currentPrayerStep,
            use24: s.use24HourFormat,
          ),
        );
    final prayerState = context.read<PrayerState>();
    final appColors = Theme.of(context).colorScheme;

    EasyStep stepOf(int index, Prayer prayer, IconData icon, String name) {
      final time = times.timeForPrayer(prayer)!;
      return EasyStep(
        customStep: Selector<PrayerState, String>(
          selector: (_, s) => s.prayerTimeLeftText(prayer),
          builder: (_, timeLeft, child) => Tooltip(
            message: timeLeft,
            triggerMode: TooltipTriggerMode.tap,
            showDuration: const Duration(seconds: 3),
            child: child,
          ),
          child: SizedBox.square(
            dimension: AppSpacing.large * 2,
            child: Icon(
              icon,
              size: AppSpacing.large,
              color: index < step ? appColors.onPrimary : index == step ? appColors.primaryContainer : appColors.secondaryContainer,
            ),
          ),
        ),
        customTitle: Text(
          '$name\n${prayerState.formatTime(time)}',
          style: TextStyle(
            color: appColors.onSurface,
            fontFamily: FontFamilies.ptSans,
          ),
        ),
      );
    }

    return fm.Material(
      type: fm.MaterialType.transparency,
      child: EasyStepper(
        verticalAlignment: .start,
        activeStep: step,
        direction: .vertical,
        showTitle: true,
        enableStepTapping: true,
        showLoadingAnimation: false,
        stepRadius: AppSpacing.large,
        finishedStepBackgroundColor: appColors.primary,
        activeStepBackgroundColor: appColors.tertiary,
        unreachedStepBorderColor: appColors.secondaryContainer,
        activeStepBorderColor: Colors.transparent,
        unreachedStepIconColor: appColors.secondaryContainer,
        activeStepIconColor: appColors.primaryContainer,
        finishedStepIconColor: appColors.onPrimary,
        borderThickness: 3.5,
        activeStepBorderType: .normal,
        unreachedStepBorderType: .normal,
        titleTextStyle: TextStyle(
          color: appColors.surface,
        ),
        lineStyle: LineStyle(
          lineType: .dotted,
          unreachedLineType: .dotted,
          defaultLineColor: appColors.inversePrimary,
          finishedLineColor: appColors.primary,
        ),
        steps: [
          stepOf(
            0,
            Prayer.fajr,
            CupertinoIcons.sparkles,
            AppStrings.prayerFajr,
          ),
          stepOf(
            1,
            Prayer.dhuhr,
            CupertinoIcons.sun_max_fill,
            AppStrings.prayerDhuhr,
          ),
          stepOf(
            2,
            Prayer.asr,
            CupertinoIcons.sun_min_fill,
            AppStrings.prayerAsr,
          ),
          stepOf(
            3,
            Prayer.maghrib,
            CupertinoIcons.sunset_fill,
            AppStrings.prayerMaghrib,
          ),
          stepOf(
            4,
            Prayer.isha,
            CupertinoIcons.moon_stars_fill,
            AppStrings.prayerIsha,
          ),
        ],
      ),
    );
  }
}
