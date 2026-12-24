import 'package:material_ui/material_ui.dart';
import 'package:promus/core/constants/icon_paths.dart';

import '../../../../core/constants/font_families.dart';
import '../../../../core/enums/line_type.dart';
import '../../domain/entities/mushaf_page_entity.dart';

// + импорт FontFamilies

class MushafLine extends StatelessWidget {
  const MushafLine({
    super.key,
    required this.words,
    required this.width,
    required this.fontSize,
    required this.fontFamily,
  });

  final List<MushafPageEntity> words;
  final double width;
  final double fontSize;
  final String fontFamily;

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
            widthFactor: 0.45, // ширина окна в рамке
            heightFactor: 0.75, // высота окна в рамке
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
      LineType.ayah => FittedBox(
        fit: .scaleDown,
        child: ConstrainedBox(
          constraints: BoxConstraints(minWidth: width),
          child: Row(
            textDirection: .rtl,
            mainAxisAlignment: line.isCentered ? .center : .spaceBetween,
            spacing: fontSize * 0.12,
            children: [
              for (final word in words)
                Text(
                  word.glyph ?? '',
                  textDirection: .rtl,
                  style: TextStyle(
                    color: RegExp(r'^[٠-٩]+$').hasMatch(word.word ?? '') ? appColors.primary : appColors.onSurface,
                    fontFamily: fontFamily,
                    fontSize: fontSize,
                    height: 1.5,
                  ),
                ),
            ],
          ),
        ),
      ),
    };
  }
}
