import 'package:material_ui/material_ui.dart';
import 'package:promus/features/quran/reader/widgets/mushaf_page_side.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_paddings.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/mushaf_page_entity.dart';
import '../../domain/entities/mushaf_page_meta_entity.dart';
import '../../domain/entities/surah_name_entity.dart';
import '../../states/mushaf_page_meta_state.dart';
import '../../surah/states/surah_name_state.dart';
import '../states/mushaf_selection_state.dart';
import '../widgets/mushaf_page_image_view.dart';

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
    final isRightPage = pageNumber.isOdd;
    return MushafPageSide(
      pageNumber: pageNumber,
      child: Padding(
        padding: AppPaddings.hrSmallVrMedium,
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.only(
                left: isRightPage ? 6 : 0,
                right: isRightPage ? 0 : 6,
              ),
              child: Row(
                mainAxisAlignment: .spaceBetween,
                children: [
                  Row(
                    children: [
                      Text(
                        '${AppStrings.juz.toLowerCase()} ${pageMeta!.juzNumber}',
                        style: AppTextStyles.small.copyWith(
                          color: appColors.onSurfaceVariant,
                        ),
                      ),
                      if (pageMeta.hizbNumber != null)
                        Text(
                          ' \u2022 ${AppStrings.hizb.toLowerCase()} ${pageMeta.hizbNumber}',
                          style: AppTextStyles.small.copyWith(
                            color: appColors.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                  Text(
                    '${AppStrings.surah} ${surahName?.nameTranscription ?? ''}',
                    style: AppTextStyles.small.copyWith(
                      color: appColors.onSurfaceVariant,
                    ),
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
            Text(
              pageNumber.toString(),
              style: AppTextStyles.small.copyWith(
                color: appColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
