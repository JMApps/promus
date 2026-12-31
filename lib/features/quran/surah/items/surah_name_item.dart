import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../../core/constants/app_strings.dart';
import '../../../../../core/routes/names_router.dart';
import '../../../../../core/theme/app_paddings.dart';
import '../../../../../core/theme/app_shapes.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../core/constants/font_families.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../data/args/reader_args.dart';
import '../../domain/entities/surah_name_entity.dart';
import '../../states/mushaf_page_number_state.dart';
import '../../states/mushaf_page_state.dart';

class SurahNameItem extends StatelessWidget {
  const SurahNameItem({
    super.key,
    required this.surah,
    required this.index,
  });

  final SurahNameEntity surah;
  final int index;

  @override
  Widget build(BuildContext context) {
    final appColors = Theme.of(context).colorScheme;
    return Card(
      margin: AppPaddings.withoutTopSmall,
      elevation: 0,
      color: appColors.primary.withAlpha(index.isEven ? 25 : 5),
      child: ListTile(
        onTap: () {
          unawaited(context.read<MushafPageState>().preparePage(surah.startPageNumber));
          if (!context.mounted) return;
          context.read<MushafPageNumberState>().setPageNumber(surah.startPageNumber);
          Navigator.pushNamed(
            context,
            NamesRouter.pageReader,
            arguments: ReaderArgs(pageNumber: surah.startPageNumber),
          );
        },
        shape: AppShapes.medium,
        contentPadding: AppPaddings.hrMedium,
        leading: CircleAvatar(
          radius: 17.5,
          backgroundColor: appColors.inversePrimary.withAlpha(125),
          child: Text(
            surah.surahNumber.toString(),
            style: AppTextStyles.small.copyWith(
              fontSize: 14.0,
            ),
          ),
        ),
        title: Column(
          crossAxisAlignment: .stretch,
          children: [
            Text(
              FontFamilies.glyphForSurahNumber(surah.surahNumber),
              style: TextStyle(
                color: appColors.primary,
                fontFamily: FontFamilies.surahNameV4,
                fontSize: 25.0,
                height: 1,
              ),
            ),
            Row(
              children: [
                Flexible(
                  child: Text(
                    surah.nameTranscription,
                    style: AppTextStyles.medium,
                    maxLines: 1,
                    overflow: .ellipsis,
                  ),
                ),
                Flexible(
                  child: Text(
                    ' (${surah.nameTranslation})',
                    style: AppTextStyles.medium.copyWith(fontSize: AppSpacing.medium),
                    maxLines: 1,
                    overflow: .ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ),
        subtitle: Text(
          '${AppStrings.ayahsCount(surah.ayahsCount)} • ''${surah.revelationPlace == 0 ? AppStrings.mecca : AppStrings.medina}',
          style: AppTextStyles.small,
          maxLines: 1,
          overflow: .ellipsis,
        ),
        trailing: Text(
          '${AppStrings.strShort}\n${surah.startPageNumber}',
          style: AppTextStyles.small.copyWith(
            color: appColors.secondary,
          ),
          textAlign: .center,
        ),
      ),
    );
  }
}