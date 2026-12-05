import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../../core/constants/app_strings.dart';
import '../../../../../core/constants/font_families.dart';
import '../../../../../core/theme/app_paddings.dart';
import '../../../../../core/theme/app_shapes.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/mushaf_page_meta_entity.dart';
import '../../domain/entities/surah_name_entity.dart';
import '../../states/favorite_mushaf_page_state.dart';

class FavoriteSurahNameItem extends StatelessWidget {
  const FavoriteSurahNameItem({
    super.key,
    required this.surah,
    required this.meta,
    required this.page,
    required this.index,
    required this.onTap,
  });

  final SurahNameEntity surah;
  final MushafPageMetaEntity meta;
  final int page;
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
        shape: AppShapes.medium,
        contentPadding: AppPaddings.hrMedium,
        onTap: onTap,
        leading: IconButton.filledTonal(
          isSelected: true,
          onPressed: () => context.read<FavoriteMushafPagesState>().toggle(page),
          tooltip: AppStrings.favorites,
          icon: const Icon(Icons.bookmark_border_rounded),
          selectedIcon: const Icon(Icons.bookmark_rounded),
        ),
        title: Column(
          crossAxisAlignment: .stretch,
          children: [
            Semantics(
              label: surah.nameTranscription,
              excludeSemantics: true,
              child: Text(
                FontFamilies.glyphForSurahNumber(surah.surahNumber),
                style: TextStyle(
                  color: appColors.primary,
                  fontFamily: FontFamilies.surahHeader,
                  fontSize: 25.0,
                  height: 1,
                ),
              ),
            ),
            Text.rich(
              maxLines: 1,
              overflow: .ellipsis,
              TextSpan(
                text: surah.nameTranscription,
                style: AppTextStyles.medium,
                children: [
                  TextSpan(
                    text: ' (${surah.nameTranslation})',
                    style: AppTextStyles.small,
                  ),
                ],
              ),
            ),
          ],
        ),
        subtitle: Text(
          '${AppStrings.page} $page \u2022 ${AppStrings.juz.toLowerCase()} ${meta.juzNumber}',
          style: AppTextStyles.small,
          maxLines: 1,
          overflow: .ellipsis,
        ),
        trailing: Text(
          '${AppStrings.strShort}\n$page',
          textAlign: .center,
          style: AppTextStyles.small.copyWith(color: appColors.secondary),
        ),
      ),
    );
  }
}