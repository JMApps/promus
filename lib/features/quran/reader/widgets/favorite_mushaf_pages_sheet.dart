import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/routes/names_router.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../data/args/reader_args.dart';
import '../../states/favorite_mushaf_pages_state.dart';
import '../../states/mushaf_page_meta_state.dart';
import '../../states/mushaf_page_number_state.dart';
import '../../surah/items/favorite_surah_name_item.dart';
import '../../surah/states/surah_name_state.dart';

class FavoriteMushafPagesSheet extends StatelessWidget {
  const FavoriteMushafPagesSheet({super.key});

  static Future<void> show(BuildContext context) => showModalBottomSheet(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    builder: (_) => const FavoriteMushafPagesSheet(),
  );

  @override
  Widget build(BuildContext context) {
    final pages = context.watch<FavoriteMushafPagesState>().pages;
    final appColors = Theme.of(context).colorScheme;
    final metaState = context.read<MushafPageMetaState>();
    final surahState = context.read<SurahNameState>();
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    if (pages.isEmpty) {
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
            AppStrings.noFavoritePages,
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
        padding: .only(bottom: Platform.isAndroid ? bottomInset : 0),
        itemCount: pages.length,
        itemBuilder: (context, index) {
          final page = pages[index];
          final meta = metaState.metaByPageNumber(page);
          if (meta == null) return const SizedBox.shrink();
          final surah = surahState.surahByNumber(surahNumber: meta.surahNumber);
          if (surah == null) return const SizedBox.shrink();

          return FavoriteSurahNameItem(
            surah: surah,
            meta: meta,
            page: page,
            index: index,
            onTap: () {
              final navigator = Navigator.of(context);
              context.read<MushafPageNumberState>().setPageNumber(page);
              navigator.pop();
              navigator.pushNamed(
                NamesRouter.pageReader,
                arguments: ReaderArgs(pageNumber: page),
              );
            },
          );
        },
      ),
    );
  }
}