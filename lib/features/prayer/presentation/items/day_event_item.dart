import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_shapes.dart';
import '../../../../core/theme/app_text_styles.dart';

class DayEventItem extends StatelessWidget {
  const DayEventItem({
    super.key,
    required this.icon,
    required this.title,
    required this.time,
    required this.isCurrent,
    required this.isPast,
  });

  final IconData icon;
  final String title;
  final String time;
  final bool isCurrent;
  final bool isPast;

  @override
  Widget build(BuildContext context) {
    final appColors = Theme.of(context).colorScheme;
    final accent = isCurrent ? appColors.tertiary : isPast ? appColors.primary : appColors.onSurfaceVariant;
    return ListTile(
      shape: AppShapes.medium,
      visualDensity: .compact,
      selected: isCurrent,
      selectedTileColor: appColors.tertiary.withAlpha(50),
      selectedColor: appColors.tertiary,
      leading: Icon(icon, color: accent),
      title: Text(
        title,
        style: AppTextStyles.medium,
        maxLines: 2,
        overflow: .ellipsis,
      ),
      trailing: Text(
        time,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          color: accent,
          fontWeight: .bold,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}