import 'package:material_ui/material_ui.dart';

import '../../../../core/routes/names_router.dart';
import '../../../../core/theme/app_paddings.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_shapes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';

class CustomChapterCardItem extends StatelessWidget {
  const CustomChapterCardItem({
    super.key,
    required this.icon,
    required this.title,
    required this.chapterNumber,
    required this.cardColor,
  });

  final IconData icon;
  final String title;
  final int chapterNumber;
  final Color cardColor;

  @override
  Widget build(BuildContext context) {
    final appColors = Theme.of(context).colorScheme;
    return Ink(
      decoration: ShapeDecoration(
        shape: AppShapes.medium,
        gradient: LinearGradient(
          colors: [
            appColors.primaryContainer,
            appColors.tertiaryContainer,
            appColors.secondaryContainer,
          ],
        ),
      ),
      child: InkWell(
        borderRadius: AppRadius.medium,
        onTap: () async {
          if (chapterNumber != 000) {
            await Navigator.pushNamed(
              context,
              NamesRouter.fortressSupplicationsPage,
              arguments: chapterNumber,
            );
          } else {
            await Navigator.pushNamed(
              context,
              NamesRouter.sfQPage,
            );
          }
        },
        child: Padding(
          padding: AppPaddings.small,
          child: Row(
            mainAxisAlignment: .center,
            children: [
              Icon(icon, color: cardColor),
              const SizedBox(width: AppSpacing.small),
              Text(
                title,
                style: AppTextStyles.medium,
                textAlign: .center,
                overflow: .ellipsis,
                maxLines: 1,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
