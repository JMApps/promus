import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';

class AyahPopupLayout extends SingleChildLayoutDelegate {
  const AyahPopupLayout({required this.anchor, required this.topLimit});

  final Rect anchor;
  final double topLimit;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) => constraints.loosen().deflate(const EdgeInsets.all(AppSpacing.small));

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final above = anchor.top - childSize.height - AppSpacing.small;
    final maxLeft = size.width - childSize.width - AppSpacing.small;

    return Offset(
      (anchor.center.dx - childSize.width / 2).clamp(AppSpacing.small, maxLeft),
      above < topLimit ? anchor.bottom + AppSpacing.small : above,
    );
  }

  @override
  bool shouldRelayout(AyahPopupLayout oldDelegate) => oldDelegate.anchor != anchor || oldDelegate.topLimit != topLimit;
}
