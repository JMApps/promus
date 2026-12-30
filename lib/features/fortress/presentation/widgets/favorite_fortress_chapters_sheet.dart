import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/routes/names_router.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../items/favorite_fortress_chapter_item.dart';
import '../states/favorite_fortress_chapters_state.dart';
import '../states/fortress_chapters_state.dart';
class FavoriteFortressChaptersSheet extends StatelessWidget {
  const FavoriteFortressChaptersSheet({super.key});

  static Future<void> show(BuildContext context) => showModalBottomSheet(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    builder: (_) => const FavoriteFortressChaptersSheet(),
  );

  @override
  Widget build(BuildContext context) {
    final chapterNumbers = context.watch<FavoriteFortressChaptersState>().chapters;
    final fortressChaptersState = context.read<FortressChapterState>();
    final appColors = Theme.of(context).colorScheme;
    final bottomPadding = MediaQuery.paddingOf(context).bottom;

    if (chapterNumbers.isEmpty) {
      return Column(
        crossAxisAlignment: .stretch,
        mainAxisAlignment: .center,
        spacing: AppSpacing.small,
        children: [
          Icon(
            Icons.bookmark_border_rounded,
            size: AppSpacing.xLarge * 4,
            color: appColors.outline,
          ),
          Text(
            AppStrings.noFavoriteChapters,
            textAlign: .center,
            style: AppTextStyles.medium.copyWith(
              color: appColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.medium),
        ],
      );
    }

    return Scrollbar(
      child: ListView.builder(
        padding: .only(bottom: Platform.isAndroid ? bottomPadding : AppSpacing.medium),
        itemCount: chapterNumbers.length,
        itemBuilder: (context, index) {
          final chapterNumber = chapterNumbers[index];
          final chapter = fortressChaptersState.chapterById(chapterNumber);
          if (chapter == null) return const SizedBox.shrink();
          return FavoriteFortressChapterItem(
            chapter: chapter,
            index: index,
            onTap: () {
              final navigator = Navigator.of(context);
              navigator.pop();
              navigator.pushNamed(
                NamesRouter.fortressSupplicationsPage,
                arguments: chapterNumber,
              );
            },
          );
        },
      ),
    );
  }
}