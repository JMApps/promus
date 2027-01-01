import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/icon_paths.dart';
import '../../../../core/theme/app_paddings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/mushaf_page_entity.dart';
import '../../domain/entities/mushaf_page_meta_entity.dart';
import '../../domain/entities/surah_name_entity.dart';
import '../../states/mushaf_page_meta_state.dart';
import '../../surah/states/surah_name_state.dart';
import '../states/mushaf_selection_state.dart';
import '../widgets/mushaf_page_image_view.dart';
import '../widgets/mushaf_page_side.dart';

class MushafPageItem extends StatelessWidget {
  const MushafPageItem({
    super.key,
    required this.lines,
    required this.pageNumber,
  });

  final List<List<MushafPageEntity>> lines;
  final int pageNumber;

  @override
  Widget build(BuildContext context) {
    final appColors = Theme.of(context).colorScheme;
    final selectedKey = context.select<MushafSelectionState, String?>(
      (s) => s.selectedKey,
    );
    final pageMeta = context.select<MushafPageMetaState, MushafPageMetaEntity?>(
      (s) => s.metaByPageNumber(pageNumber),
    );
    final surahName = context.select<SurahNameState, SurahNameEntity?>(
      (s) => pageMeta == null ? null : s.surahByNumber(surahNumber: pageMeta.surahNumber),
    );

    if (pageMeta == null || surahName == null) return const SizedBox.shrink();

    final isRightPage = pageNumber.isOdd;
    final headerStyle = AppTextStyles.small.copyWith(
      color: appColors.onSurfaceVariant,
    );
    return MushafPageSide(
      pageNumber: pageNumber,
      child: Padding(
        padding: AppPaddings.hrSmallVrMedium,
        child: Column(
          children: [
            Padding(
              padding: .only(
                left: isRightPage ? 6 : 0,
                right: isRightPage ? 0 : 6,
              ),
              child: Row(
                children: [
                  // Всегда одна строка, иначе у страниц будет разная высота
                  Expanded(
                    child: Text(
                      '${AppStrings.surah} ${surahName.nameTranscription} \u2022 ${AppStrings.ayahsCount(surahName.ayahsCount)}',
                      maxLines: 1,
                      overflow: .ellipsis,
                      style: headerStyle,
                    ),
                  ),
                  Text(
                    '${AppStrings.juz.toLowerCase()} ${pageMeta.juzNumber}',
                    maxLines: 1,
                    style: headerStyle,
                  ),
                  if (pageMeta.hizbNumber != null)
                    Text(
                      ' \u2022 ${AppStrings.hizb.toLowerCase()} ${pageMeta.hizbNumber}',
                      maxLines: 1,
                      style: headerStyle,
                    ),
                ],
              ),
            ),
            Expanded(
              child: MushafPageImageView(
                pageNumber: pageNumber,
                lines: lines,
                selectedKey: selectedKey,
              ),
            ),
            Row(
              mainAxisAlignment: .center,
              spacing: AppSpacing.small,
              children: [
                Expanded(
                  child: Text(
                    isRightPage ? '' : '${pageMeta.pageNumber}',
                    style: AppTextStyles.small,
                    textAlign: .end,
                  ),
                ),
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Image.asset(
                      IconPaths.iconBookBorder,
                      width: 30,
                      height: 30,
                      fit: .contain,
                      color: appColors.primary.withAlpha(125),
                    ),
                    Image.asset(
                      IconPaths.iconRightPage,
                      width: 30,
                      height: 30,
                      color: isRightPage ? appColors.primary.withAlpha(125) : appColors.onSurface.withAlpha(35),
                    ),
                    Image.asset(
                      IconPaths.iconLeftPage,
                      width: 30,
                      height: 30,
                      color: isRightPage ? appColors.onSurface.withAlpha(35) : appColors.primary.withAlpha(125),
                    ),
                  ],
                ),
                Expanded(
                  child: Text(
                    isRightPage ? '${pageMeta.pageNumber}' : '',
                    style: AppTextStyles.small,
                    textAlign: .start,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
