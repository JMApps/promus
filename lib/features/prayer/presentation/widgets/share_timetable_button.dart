import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../state/prayer_state.dart';
import '../../state/time_state.dart';
import 'timetable_share_sheet.dart';

class ShareTimetableButton extends StatelessWidget {
  const ShareTimetableButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton.filledTonal(
      icon: const Icon(Icons.ios_share_outlined),
      onPressed: () {
        final today = context.read<TimeState>().getDateTime;
        final prayerState = context.read<PrayerState>();
        final days = DateUtils.getDaysInMonth(today.year, today.month);

        final rows = List.generate(days, (index) {
          final times = prayerState.prayerTimeSchedule(
            time: DateTime(today.year, today.month, index + 1),
          );
          return [
            for (final time in [
              times.fajr,
              times.sunrise,
              times.dhuhr,
              times.asr,
              times.maghrib,
              times.isha,
            ])
              prayerState.formatTime(time, compact: true),
          ];
        });

        final colors = Theme.of(context).colorScheme;

        showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          useSafeArea: true,
          builder: (_) => TimetableShareSheet(
            country: prayerState.country,
            city: prayerState.city,
            month: today,
            rows: rows,
            colors: colors,
          ),
        );
      },
    );
  }
}