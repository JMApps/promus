import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_constant_values.dart';
import '../../../../core/constants/font_families.dart';
import '../../../../core/constants/icon_paths.dart';
import '../../../../core/enums/line_type.dart';
import '../../domain/entities/mushaf_page_entity.dart';
import '../states/mushaf_selection_state.dart';

class MushafLine extends StatelessWidget {
  const MushafLine({
    super.key,
    required this.selectedKey,
    required this.words,
    required this.width,
    required this.fontSize,
    required this.fontFamily,
  });

  final List<MushafPageEntity> words;
  final double width;
  final double fontSize;
  final String fontFamily;
  final String? selectedKey;

  @override
  Widget build(BuildContext context) {
    final line = words.first;
    final appColors = Theme.of(context).colorScheme;
    return switch (line.lineType) {
      LineType.surahName => Stack(
        alignment: .center,
        children: [
          Positioned.fill(
            child: Image.asset(
              IconPaths.iconMainFrame,
              color: appColors.primary,
              colorBlendMode: .srcIn,
              fit: .fill,
            ),
          ),
          FractionallySizedBox(
            widthFactor: 0.45,
            heightFactor: 0.75,
            child: FittedBox(
              child: Text(
                String.fromCharCode(
                  line.surahNumber == 102 ? 0xE102 : 0xE000 + line.surahNumber!,
                ),
                style: TextStyle(
                  fontFamily: FontFamilies.surahNameV2,
                  color: appColors.primary,
                  fontSize: fontSize * 1.75,
                  height: 1,
                ),
              ),
            ),
          ),
        ],
      ),
      LineType.basmallah => Center(
        child: Text(
          'ﲚﲛﲞﲤ',
          textDirection: .ltr,
          style: TextStyle(
            fontSize: fontSize,
            fontFamily: FontFamilies.Qcf_BSML,
            height: 1,
            letterSpacing: 0,
          ),
          textAlign: .center,
        ),
      ),
      LineType.ayah => Transform.translate(
        offset: Offset(
          0,
          MediaQuery.sizeOf(context).shortestSide >= 600 ? fontSize * 0.12 : 0,
        ),
        child: FittedBox(
          fit: .scaleDown,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: width),
            child: Row(
              textDirection: .rtl,
              mainAxisAlignment: line.isCentered ? .center : .spaceBetween,
              children: [
                for (final word in words)
                  Builder(
                    builder: (wordContext) {
                      void select() {
                        final box = wordContext.findRenderObject()! as RenderBox;
                        wordContext.read<MushafSelectionState>().toggle(
                          word,
                          Rect.fromPoints(
                            box.localToGlobal(.zero),
                            box.localToGlobal(box.size.bottomRight(.zero)),
                          ),
                        );
                      }

                      return GestureDetector(
                        behavior: .opaque,
                        onLongPress: select,
                        onTap: selectedKey == null ? null : select,
                        child: ColoredBox(
                          color: MushafSelectionState.keyOf(word) == selectedKey ? appColors.primary.withValues(alpha: 0.15) : Colors.transparent,
                          child: Padding(
                            padding: .symmetric(horizontal: fontSize * 0.06),
                            child: Text(
                              word.glyph ?? '',
                              textDirection: .rtl,
                              style: TextStyle(
                                color: AppConstantValues.ayahNumberRegular.hasMatch(word.word ?? '') ? appColors.primary : appColors.onSurface,
                                fontFamily: fontFamily,
                                fontSize: fontSize,
                                height: 1.5,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    };
  }
}
