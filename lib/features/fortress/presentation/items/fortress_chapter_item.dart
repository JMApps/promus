import 'package:material_ui/material_ui.dart';

import '../../../../core/routes/names_router.dart';
import '../../../../core/theme/app_paddings.dart';
import '../../../../core/theme/app_shapes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/fortress_chapter_entity.dart';
import '../widgets/main_html_widget.dart';

class FortressChapterItem extends StatelessWidget {
  const FortressChapterItem({
    super.key,
    required this.fortressChapterModel,
    required this.index,
  });

  final FortressChapterEntity fortressChapterModel;
  final int index;

  @override
  Widget build(BuildContext context) {
    final appColors = Theme.of(context).colorScheme;
    final itemOddColor = appColors.primary.withAlpha(25);
    final itemEvenColor = appColors.primary.withAlpha(05);
    return Card(
      margin: AppPaddings.withoutTopSmall,
      elevation: 0,
      color: index.isOdd ? itemEvenColor : itemOddColor,
      child: ListTile(
        onTap: () {
          Navigator.pushNamed(
            context,
            NamesRouter.fortressSupplicationsPage,
            arguments: fortressChapterModel.chapterId,
          );
        },
        horizontalTitleGap: 8,
        shape: AppShapes.medium,
        contentPadding: AppPaddings.hrMedium,
        title: Padding(
          padding: AppPaddings.leftXSmall,
          child: MainHtmlWidget(
            htmlContent: fortressChapterModel.chapterTitle,
            fontSize: 16.0,
            textAlign: .start,
          ),
        ),
        leading: CircleAvatar(
          radius: 17.5,
          backgroundColor: appColors.inversePrimary,
          child: Text(
            fortressChapterModel.chapterId.toString(),
            style: AppTextStyles.small.copyWith(
              fontSize: 14.0,
            ),
          ),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios_rounded,
          size: AppSpacing.medium,
        ),
      ),
    );
  }
}
