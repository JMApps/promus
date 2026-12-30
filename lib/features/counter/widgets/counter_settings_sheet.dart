import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:promus/core/theme/app_spacing.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/constants/counter_icons.dart';
import '../../../core/theme/app_paddings.dart';
import '../state/main_counter_state.dart';

class CounterSettingsSheet extends StatelessWidget {
  const CounterSettingsSheet({super.key});

  static Future<void> showBottomSheet(BuildContext context) {
    final state = context.read<MainCounterState>();
    return showModalBottomSheet(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (_) => ChangeNotifierProvider.value(
        value: state,
        child: const CounterSettingsSheet(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final state = context.read<MainCounterState>();
    final iconKey = context.select<MainCounterState, String>((s) => s.iconKey);
    final vibrateEveryEnabled = context.select<MainCounterState, bool>((s) => s.vibrateEveryEnabled);
    final vibrateEvery = context.select<MainCounterState, int>((s) => s.vibrateEvery);

    return SingleChildScrollView(
      child: Padding(
        padding: AppPaddings.withoutTopMedium.copyWith(bottom: Platform.isAndroid ? bottomPadding : AppSpacing.small),
        child: Column(
          mainAxisSize: .min,
          crossAxisAlignment: .stretch,
          children: [
            Wrap(
              spacing: AppSpacing.small,
              runSpacing: AppSpacing.small,
              alignment: .center,
              children: [
                for (final entry in CounterIcons.all.entries)
                  IconButton.filledTonal(
                    isSelected: entry.key == iconKey,
                    icon: Icon(entry.value),
                    onPressed: () => state.setIcon(entry.key),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.medium),
            const Divider(height: 0),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text(AppStrings.vibrateEvery),
              subtitle: const Text(AppStrings.vibrateEveryHint),
              value: vibrateEveryEnabled,
              onChanged: state.setVibrateEveryEnabled,
            ),
            const SizedBox(height: AppSpacing.small),
            SegmentedButton<int>(
              showSelectedIcon: false,
              segments: [
                for (final value in MainCounterState.vibrateEveryOptions)
                  ButtonSegment(value: value, label: Text('$value')),
              ],
              selected: {vibrateEvery},
              onSelectionChanged: vibrateEveryEnabled ? (selection) => state.setVibrateEvery(selection.first) : null,
            ),
            const SizedBox(height: AppSpacing.small),
          ],
        ),
      ),
    );
  }
}