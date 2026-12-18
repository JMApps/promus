import 'package:material_ui/material_ui.dart';
import 'package:promus/core/theme/app_text_styles.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/font_families.dart';
import '../../../../core/theme/app_paddings.dart';
import '../../../../core/theme/app_shapes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/name_of_entity.dart';
import '../state/names_of_state.dart';

class AllNameOfItem extends StatelessWidget {
  const AllNameOfItem({
    super.key,
    required this.name,
    required this.index,
  });

  final NameOfEntity name;
  final int index;

  @override
  Widget build(BuildContext context) {
    final appColors = Theme.of(context).colorScheme;
    final textSize = context.select<NamesOfState, double>((s) => s.textSize);
    return Card(
      margin: AppPaddings.bottomMedium,
      shape: AppShapes.medium,
      child: Padding(
        padding: AppPaddings.xSmall,
        child: DecoratedBox(
          decoration: ShapeDecoration(
            shape: RoundedSuperellipseBorder(
              borderRadius: const .all(.circular(11)),
              side: BorderSide(
                color: appColors.primary,
                width: 0.75,
              ),
            ),
          ),
          child: Padding(
            padding: AppPaddings.xSmall,
            child: DecoratedBox(
              decoration: ShapeDecoration(
                shape: RoundedSuperellipseBorder(
                  borderRadius: const .all(.circular(8)),
                  side: BorderSide(
                    color: appColors.primary,
                    width: 0.35,
                  ),
                ),
              ),
              child: Padding(
                padding: AppPaddings.medium,
                child: Column(
                  crossAxisAlignment: .stretch,
                  children: [
                    Text(
                      name.nameArabic,
                      style: TextStyle(
                        fontFamily: FontFamilies.uthmanic,
                        fontSize: textSize * 1.2,
                        color: appColors.primary,
                      ),
                      textAlign: .center,
                    ),
                    Text(
                      name.nameTranscription,
                      style: TextStyle(
                        fontSize: textSize,
                        color: appColors.secondary,
                      ),
                      textAlign: .center,
                    ),
                    Text(
                      name.nameTranslation,
                      style: TextStyle(
                        fontSize: textSize,
                        color: appColors.tertiary,
                      ),
                      textAlign: .center,
                    ),
                    const SizedBox(height: AppSpacing.small),
                    CircleAvatar(
                      radius: AppSpacing.medium,
                      child: Text(
                        '${index + 1}',
                        style: AppTextStyles.small,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
