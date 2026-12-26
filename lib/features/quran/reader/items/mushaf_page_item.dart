import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/enums/line_type.dart';
import '../../../../core/theme/app_paddings.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/mushaf_page_entity.dart';
import '../../domain/entities/mushaf_page_meta_entity.dart';
import '../../domain/entities/surah_name_entity.dart';
import '../../states/mushaf_page_meta_state.dart';
import '../../surah/states/surah_name_state.dart';
import '../states/mushaf_selection_state.dart';
import '../widgets/Qcf_font_loader.dart';
import '../widgets/cached_mushaf_line.dart';
import '../widgets/mushaf_line.dart';

class MushafPageItem extends StatelessWidget {
  const MushafPageItem({
    super.key,
    required this.rows,
    required this.pageNumber,
    this.captureLines = false,
  });

  final List<MushafPageEntity> rows;
  final int pageNumber;
  final bool captureLines;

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
    final sortedRows = [...rows]
      ..sort((a, b) {
        final lineCompare = a.lineNumber.compareTo(b.lineNumber);
        if (lineCompare != 0) return lineCompare;

        return (a.glyphId ?? 0).compareTo(b.glyphId ?? 0);
      });

    final lines = <int, List<MushafPageEntity>>{};
    for (final row in sortedRows) {
      (lines[row.lineNumber] ??= []).add(row);
    }

    return Padding(
      padding: AppPaddings.hrSmallVrMedium,
      child: Column(
        children: [
          Padding(
            padding: AppPaddings.hrSmallVrMedium,
            child: Row(
              mainAxisAlignment: .spaceBetween,
              children: [
                Text(
                  '${AppStrings.juz.toLowerCase()} ${pageMeta!.juzNumber}',
                  style: AppTextStyles.small.copyWith(
                    color: appColors.onSurfaceVariant,
                  ),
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
            child: LayoutBuilder(
              builder: (context, constraints) {
                const linesPerPage = 15;
                const fontRatio = 0.065;
                const maxLineRatio = 0.1325;
                const minLineRatio = 0.11;

                final scale = pageNumber <= 2 ? 0.85 : 1.0;

                final width = math.min(
                  constraints.maxWidth / 1.05,
                  constraints.maxHeight / (linesPerPage * minLineRatio),
                );
                final lineHeight = math.min(
                  width * maxLineRatio,
                  constraints.maxHeight / linesPerPage,
                );

                return Column(
                  mainAxisAlignment: .center,
                  children: [
                    for (final words in lines.values)
                      SizedBox(
                        width: width,
                        height: lineHeight * scale,
                        child: words.first.lineType == LineType.ayah ? CachedMushafLine(
                          cacheKey: '$pageNumber:${words.first.lineNumber}:$width: ${width * fontRatio * scale}:${lineHeight * scale}: ${appColors.primary}:${appColors.onSurface}: ${MediaQuery.devicePixelRatioOf(context)}',
                          page: pageNumber,
                          capture: captureLines,
                          live: words.any((w) => MushafSelectionState.keyOf(w) == selectedKey),
                          child: MushafLine(
                            selectedKey: selectedKey,
                            words: words,
                            width: width,
                            fontSize: width * fontRatio * scale,
                            fontFamily: QcfFontLoader.family(pageNumber),
                          ),
                        ) : MushafLine(
                          selectedKey: selectedKey,
                          words: words,
                          width: width,
                          fontSize: width * fontRatio * scale,
                          fontFamily: QcfFontLoader.family(pageNumber),
                        ),
                      ),
                  ],
                );
              },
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
    );
  }
}
