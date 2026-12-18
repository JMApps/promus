import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_paddings.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_shapes.dart';

class MainGalleryItem extends StatelessWidget {
  const MainGalleryItem({
    super.key,
    required this.routeName,
    required this.index,
  });

  final String routeName;
  final int index;

  @override
  Widget build(BuildContext context) {
    final appColors = Theme.of(context).colorScheme;
    return Card(
      margin: .zero,
      shape: AppShapes.medium,
      child: InkWell(
        onTap: () async {
          await HapticFeedback.lightImpact();
          if (context.mounted) {
            await Navigator.pushNamed(context, routeName);
          }
        },
        splashColor: appColors.inversePrimary.withAlpha(125),
        borderRadius: AppRadius.medium,
        child: DecoratedBox(
          decoration: ShapeDecoration(
            shape: RoundedSuperellipseBorder(
              borderRadius: AppRadius.medium,
              side: BorderSide(
                color: appColors.primary,
                width: .75,
              ),
            ),
          ),
          child: Padding(
            padding: AppPaddings.xSmall,
            child: DecoratedBox(
              decoration: ShapeDecoration(
                shape: RoundedSuperellipseBorder(
                  borderRadius: const .all(.circular(11)),
                  side: BorderSide(
                    color: appColors.primary.withValues(alpha: 0.6),
                    width: 0.35,
                  ),
                ),
              ),
              child: Center(
                child: Padding(
                  padding: AppPaddings.small,
                  child: Text(
                    AppStrings.galleryLabels[index],
                    maxLines: 2,
                    overflow: .ellipsis,
                    textAlign: .center,
                    style: TextStyle(
                      color: appColors.primary,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
