import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_strings.dart';
import '../widgets/counter_layout.dart';
import '../widgets/counter_settings_sheet.dart';
import '../widgets/reset_current_count.dart';

class CounterMainPage extends StatelessWidget {
  const CounterMainPage({super.key});

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.titleCounter),
        actions: [
          IconButton.filledTonal(
            onPressed: () async {
              await CounterSettingsSheet.showBottomSheet(context);
            },
            icon: const Icon(Icons.settings),
          ),
          const ResetCurrentCount(),
        ],
      ),
      body: Padding(
        padding: .only(bottom: bottomPadding),
        child: OrientationBuilder(
          builder: (context, orientation) => CounterLayout(
            axis: orientation == .portrait ? .vertical : .horizontal,
          ),
        ),
      ),
    );
  }
}
