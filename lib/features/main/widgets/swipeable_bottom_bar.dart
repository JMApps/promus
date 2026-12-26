import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:promus/core/theme/app_spacing.dart';
import 'package:salomon_bottom_bar/salomon_bottom_bar.dart';

class SwipeableBottomBar extends StatelessWidget {
  const SwipeableBottomBar({
    super.key,
    required this.currentIndex,
    required this.onChanged,
    required this.items,
  });

  final int currentIndex;
  final ValueChanged<int> onChanged;
  final List<SalomonBottomBarItem> items;

  @override
  Widget build(BuildContext context) {
    final appColors = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final itemWidth = (constraints.maxWidth - AppSpacing.small * 2) / items.length;

        return Listener(
          onPointerMove: (event) {
            final x = event.localPosition.dx - AppSpacing.small;
            final index = (x / itemWidth).floor().clamp(0, items.length - 1);

            if (index != currentIndex) {
              unawaited(HapticFeedback.selectionClick());
              onChanged(index);
            }
          },
          child: SalomonBottomBar(
            margin: const EdgeInsets.all(AppSpacing.small),
            selectedItemColor: appColors.primary,
            unselectedItemColor: appColors.onSurface,
            currentIndex: currentIndex,
            onTap: onChanged,
            items: items,
          ),
        );
      },
    );
  }
}
