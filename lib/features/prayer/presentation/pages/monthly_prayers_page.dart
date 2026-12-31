import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../lists/monthly_prayers_list.dart';
import '../widgets/monthly_prayers_header.dart';
import '../widgets/share_timetable_button.dart';

class MonthlyPrayersPage extends StatelessWidget {
  const MonthlyPrayersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: const Text(AppStrings.monthlySchedule),
        actions: const [
          ShareTimetableButton(),
        ],
      ),
      body: const Column(
        children: [
          MonthlyPrayersHeader(),
          Divider(height: 0),
          Expanded(
            child: MonthlyPrayersList(),
          ),
        ],
      ),
    );
  }
}
