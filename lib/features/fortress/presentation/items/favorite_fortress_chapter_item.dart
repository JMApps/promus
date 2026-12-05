import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_paddings.dart';
import '../../../../core/theme/app_shapes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/fortress_chapter_entity.dart';
import '../states/favorite_fortress_chapters_state.dart';
import '../widgets/main_html_widget.dart';

class FavoriteFortressChapterItem extends StatelessWidget {
  const FavoriteFortressChapterItem({
    super.key,
    required this.chapter,
    required this.index,
    required this.onTap,
  });

  final FortressChapterEntity chapter;
  final int index;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final appColors = Theme.of(context).colorScheme;
    return Card(
      margin: AppPaddings.withoutTopSmall,
      elevation: 0,
      shape: AppShapes.medium,
      color: appColors.primary.withAlpha(index.isEven ? 25 : 5),
      child: ListTile(
        onTap: onTap,
        horizontalTitleGap: AppSpacing.small,
        shape: AppShapes.medium,
        contentPadding: AppPaddings.hrMedium,
        title: Padding(
          padding: AppPaddings.leftXSmall,
          child: MainHtmlWidget(
            htmlContent: chapter.chapterTitle,
            fontSize: 16.0,
            textAlign: .start,
          ),
        ),
        leading: IconButton.filledTonal(
          isSelected: true,
          onPressed: () => context.read<FavoriteFortressChaptersState>().toggle(chapter.chapterId),
          tooltip: AppStrings.favorites,
          icon: const Icon(Icons.bookmark_border_rounded),
          selectedIcon: const Icon(Icons.bookmark_rounded),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios_rounded,
          size: AppSpacing.medium,
        ),
      ),
    );
  }
}
